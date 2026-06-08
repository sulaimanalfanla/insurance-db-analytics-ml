-- 1. DDL SCRIPT

-- 1.1 CREATE DATABASE

DROP DATABASE IF exists grp6_insurance;
CREATE DATABASE IF NOT EXISTS grp6_insurance;
USE grp6_insurance;

-- 1.2 CREATE DATABASE TABLES

-- 1.2.1 CREATE CUSTOMER TABLE

CREATE TABLE IF NOT EXISTS customer (
    customer_id      INT PRIMARY KEY AUTO_INCREMENT,
    first_name       VARCHAR(100) NOT NULL,
    last_name        VARCHAR(100) NOT NULL,
    date_of_birth    DATE NOT NULL,
    email            VARCHAR(255) NOT NULL UNIQUE,
    phone            VARCHAR(50),
    created_at       DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at       DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT chk_email_format CHECK (email LIKE '%_@_%._%')
) ENGINE=InnoDB;

-- 1.2.2 CREATE ADDRESS TABLE

CREATE TABLE IF NOT EXISTS address (
    address_id      INT PRIMARY KEY AUTO_INCREMENT,
    customer_id     INT NOT NULL,
    address_line_1  VARCHAR(255),
    address_line_2  VARCHAR(255),
    city            VARCHAR(100),
    province        VARCHAR(100),
    postal_code     VARCHAR(20),
    country         VARCHAR(100),
    is_primary      BOOLEAN DEFAULT FALSE,
    FOREIGN KEY (customer_id) REFERENCES customer(customer_id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- 1.2.3 CREATE PRODUCT TABLE

CREATE TABLE IF NOT EXISTS product (
    product_id      INT PRIMARY KEY AUTO_INCREMENT,
    product_name    VARCHAR(200) NOT NULL,
    description     TEXT
) ENGINE=InnoDB;

-- 1.2.4 CREATE COVERAGE TABLES

CREATE TABLE IF NOT EXISTS coverage (
    coverage_id            INT PRIMARY KEY AUTO_INCREMENT,
    product_id             INT NOT NULL,
    coverage_name          VARCHAR(200) NOT NULL,
    coverage_description   TEXT,
    default_limit          DECIMAL(12,2),
    default_deductible     DECIMAL(12,2),
    FOREIGN KEY (product_id) REFERENCES product(product_id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- 1.2.5 CREATE QUOTES & UNDERWRITING TABLES

CREATE TABLE IF NOT EXISTS quote (
    quote_id       INT PRIMARY KEY AUTO_INCREMENT,
    customer_id    INT NOT NULL,
    product_id     INT NOT NULL,
    premium        DECIMAL(12,2),
    status         ENUM('draft','submitted','approved','rejected','expired'),
    created_at     DATETIME DEFAULT CURRENT_TIMESTAMP,
    expires_at     DATETIME,
    FOREIGN KEY (customer_id) REFERENCES customer(customer_id),
    FOREIGN KEY (product_id)  REFERENCES product(product_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS quote_answer (
    quote_answer_id INT PRIMARY KEY AUTO_INCREMENT,
    quote_id        INT NOT NULL,
    question        TEXT NOT NULL,
    answer          TEXT,
    FOREIGN KEY (quote_id) REFERENCES quote(quote_id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- 1.2.6 CREATE POLICY AND COVERAGE TABLES

CREATE TABLE IF NOT EXISTS policy (
    policy_id      INT PRIMARY KEY AUTO_INCREMENT,
    customer_id    INT NOT NULL,
    quote_id       INT UNIQUE,
    policy_number  INT UNIQUE NOT NULL,
    start_date     DATE NOT NULL,
    end_date       DATE NOT NULL,
    premium        DECIMAL(12,2),
    status         ENUM('active','cancelled','expired','pending_payment'),
    policy_data    TEXT NULL, -- Stores policy details as XML
    FOREIGN KEY (customer_id) REFERENCES customer(customer_id),
    FOREIGN KEY (quote_id) REFERENCES quote(quote_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS policy_coverage (
    policy_coverage_id INT PRIMARY KEY AUTO_INCREMENT,
    policy_id          INT NOT NULL,
    coverage_id        INT NOT NULL,
    coverage_limit     DECIMAL(12,2),
    deductible         DECIMAL(12,2),
    FOREIGN KEY (policy_id) REFERENCES policy(policy_id) ON DELETE CASCADE,
    FOREIGN KEY (coverage_id) REFERENCES coverage(coverage_id)
) ENGINE=InnoDB;

-- 1.2.7 CREATE PAYMENTS / BILLINGS TABLES

CREATE TABLE IF NOT EXISTS payment (
    payment_id      BIGINT PRIMARY KEY AUTO_INCREMENT,
    policy_id       INT NOT NULL,
    amount          DECIMAL(12,2) NOT NULL,
    payment_method  ENUM('credit_card','bank','paypal'),
    payment_status  ENUM('completed','failed','pending'),
    transaction_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (policy_id) REFERENCES policy(policy_id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS billing_schedule (
    schedule_id     INT PRIMARY KEY AUTO_INCREMENT,
    policy_id       INT NOT NULL,
    due_date        DATE NOT NULL,
    amount_due      DECIMAL(12,2),
    status          ENUM('due','paid','overdue'),
    FOREIGN KEY (policy_id) REFERENCES policy(policy_id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- 1.2.8 CREATE CLAIMS TABLES

CREATE TABLE IF NOT EXISTS claim (
    claim_id        INT PRIMARY KEY AUTO_INCREMENT,
    policy_id       INT NOT NULL,
    claim_number    INT UNIQUE NOT NULL,
    incident_date   DATE NOT NULL,
    report_date     DATE DEFAULT (CURRENT_DATE),
    description     TEXT,
    claim_amount    DECIMAL(12,2), -- Added this to correlate with the triggers
    status          ENUM('submitted','in_review','approved','rejected','paid'),
    FOREIGN KEY (policy_id) REFERENCES policy(policy_id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS claim_document (
    document_id     INT PRIMARY KEY AUTO_INCREMENT,
    claim_id        INT NOT NULL,
    file_name       VARCHAR(255),
    file_url        TEXT,
    uploaded_at     DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (claim_id) REFERENCES claim(claim_id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS claim_payment (
    claim_payment_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    claim_id         INT NOT NULL,
    amount           DECIMAL(12,2) NOT NULL,
    approved_by      VARCHAR(100),
    paid_at          DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (claim_id) REFERENCES claim(claim_id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- 1.2.9 CREATE USER ACCOUNTS (ONLINE PORTAL) TABLES

CREATE TABLE IF NOT EXISTS user_account (
    user_id         INT PRIMARY KEY AUTO_INCREMENT,
    customer_id     INT UNIQUE,
    email           VARCHAR(255) NOT NULL UNIQUE,
    password_hash   VARCHAR(255) NOT NULL,
    last_login      DATETIME,
    created_at      DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (customer_id) REFERENCES customer(customer_id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- 1.2.10 CREATE AUDIT LOG TABLES

CREATE TABLE IF NOT EXISTS audit_log (
    log_id          BIGINT PRIMARY KEY AUTO_INCREMENT,
    user_id         INT,
    action          VARCHAR(100) NOT NULL,
    entity_type     VARCHAR(100),
    entity_id       INT, -- Changed this from CHAR to INT
    timestamp       DATETIME DEFAULT CURRENT_TIMESTAMP,
    details         JSON,
    FOREIGN KEY (user_id) REFERENCES user_account(user_id) ON DELETE SET NULL
) ENGINE=InnoDB;


-- 1.3. VIEWS (2 RECORDS) - Views for Reporting

-- 1.3.1 View 1: Active_Policies_Summary: Provides a concise summary of all active policies, joining customer, policy, and product info.

CREATE VIEW Active_Policies_Summary AS
SELECT
    p.policy_number,
    c.first_name,
    c.last_name,
    c.email AS customer_email,
    pr.product_name,
    p.start_date,
    p.end_date,
    p.premium
FROM policy p
JOIN customer c ON p.customer_id = c.customer_id
JOIN quote q ON p.quote_id = q.quote_id -- Join through quote to get product_id
JOIN product pr ON q.product_id = pr.product_id
WHERE p.status = 'active';

-- 1.3.2 View 2: Customer_Billing_Due: Lists all customers who have upcoming payments ('due') in the billing schedule.

CREATE VIEW Customer_Billing_Due AS
SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    p.policy_number,
    bs.due_date,
    bs.amount_due
FROM customer c
JOIN policy p ON c.customer_id = p.customer_id
JOIN billing_schedule bs ON p.policy_id = bs.policy_id
WHERE bs.status = 'due';

-- 1.4. STORED PROCEDURES (2 Procedures for Complex Operations)

-- 1.4.1 Procedure 1: SP_Approve_Claim: Approve a Claim

DELIMITER //
CREATE PROCEDURE SP_Approve_Claim (
    IN p_claim_id INT,
    IN p_approved_by VARCHAR(100),
    IN p_approved_amount DECIMAL(12,2)
)
BEGIN
    DECLARE v_current_status ENUM('submitted','in_review','approved','rejected','paid');
    
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Error approving claim';
    END;

    START TRANSACTION;
    
    -- Get and lock the claim
    SELECT status INTO v_current_status
    FROM claim
    WHERE claim_id = p_claim_id
    FOR UPDATE;
    
    -- Validate claim exists
    IF v_current_status IS NULL THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Claim not found';
    END IF;
    
    -- Can only approve claims that are submitted or in review
    IF v_current_status NOT IN ('submitted', 'in_review') THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Claim must be in submitted or in_review status';
    END IF;
    
    -- Update claim to approved status
    UPDATE claim
    SET status = 'approved'
    WHERE claim_id = p_claim_id;
    
    -- Log the approval in audit_log
    INSERT INTO audit_log (user_id, action, entity_type, entity_id, details)
    VALUES (
        NULL, 
        'CLAIM_APPROVED', 
        'claim', 
        p_claim_id,
        JSON_OBJECT(
            'approved_by', p_approved_by,
            'approved_amount', p_approved_amount,
            'previous_status', v_current_status
        )
    );
    
    COMMIT;
    
    -- Return success message
    SELECT 
        CONCAT('Claim #', claim_number, ' approved successfully') AS message,
        p_claim_id AS claim_id,
        'approved' AS new_status
    FROM claim
    WHERE claim_id = p_claim_id;
END //
DELIMITER ;

-- 1.4.2 PROCEDURE 2: SP_Pay_Claim: Process Payment for Approved Claim

DELIMITER //
CREATE PROCEDURE SP_Pay_Claim (
    IN p_claim_id INT,
    IN p_amount DECIMAL(12,2),
    IN p_approved_by VARCHAR(100)
)
BEGIN
    DECLARE v_current_status ENUM('submitted','in_review','approved','rejected','paid');
    DECLARE v_claim_number INT;
    
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Error processing claim payment';
    END;

    START TRANSACTION;
    
    -- Get and lock the claim
    SELECT status, claim_number INTO v_current_status, v_claim_number
    FROM claim
    WHERE claim_id = p_claim_id
    FOR UPDATE;
    
    -- Validate claim exists
    IF v_current_status IS NULL THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Claim not found';
    END IF;
    
    -- Can only pay approved claims
    IF v_current_status != 'approved' THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Claim must be in approved status to process payment';
    END IF;
    
    -- Check if payment already exists
    IF EXISTS (SELECT 1 FROM claim_payment WHERE claim_id = p_claim_id) THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Payment already exists for this claim';
    END IF;
    
    -- Validate amount is positive
    IF p_amount <= 0 THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Payment amount must be greater than zero';
    END IF;
    
    -- Insert payment record
    INSERT INTO claim_payment (claim_id, amount, approved_by, paid_at)
    VALUES (p_claim_id, p_amount, p_approved_by, NOW());
    
    -- Update claim status to paid
    UPDATE claim
    SET status = 'paid'
    WHERE claim_id = p_claim_id;
    
    -- Log the payment in audit_log
    INSERT INTO audit_log (user_id, action, entity_type, entity_id, details)
    VALUES (
        NULL, 
        'CLAIM_PAID', 
        'claim', 
        p_claim_id,
        JSON_OBJECT(
            'paid_by', p_approved_by,
            'amount', p_amount,
            'claim_number', v_claim_number
        )
    );
    
    COMMIT;
    
    -- Return success message with payment details
    SELECT 
        CONCAT('Payment of $', FORMAT(p_amount, 2), ' processed for claim #', v_claim_number) AS message,
        p_claim_id AS claim_id,
        p_amount AS amount_paid,
        'paid' AS new_status,
        NOW() AS paid_at
    FROM claim
    WHERE claim_id = p_claim_id
    LIMIT 1;
END //
DELIMITER ;

-- 1.5 TRIGGERS (2 Triggers for Automatic Updates & Logging)

-- 1.5.1 Trigger 1: TR_Payment_Status_Check: Automatically marks the oldest 'due' billing record as 'paid' when a completed payment is inserted.

DELIMITER //
CREATE TRIGGER TR_Payment_Status_Check
AFTER INSERT ON payment
FOR EACH ROW
BEGIN
    DECLARE v_min_due_date DATE;
    
    -- Only process if payment is completed
    IF NEW.payment_status = 'completed' THEN
        -- First, find the minimum due_date for this policy
        SELECT MIN(due_date) INTO v_min_due_date
        FROM billing_schedule
        WHERE policy_id = NEW.policy_id 
          AND status = 'due'
          AND amount_due = NEW.amount;
        
        -- Then update using that date (avoids subquery in UPDATE)
        IF v_min_due_date IS NOT NULL THEN
            UPDATE billing_schedule
            SET status = 'paid'
            WHERE policy_id = NEW.policy_id
              AND status = 'due'
              AND amount_due = NEW.amount
              AND due_date = v_min_due_date
            LIMIT 1;
        END IF;
    END IF;
END //
DELIMITER ;

-- 1.5.2 Trigger 2: TR_Log_New_Customer: Automatically logs customer creation events to the audit_log table for tracking purposes.

DELIMITER //
CREATE TRIGGER TR_Log_New_Customer
AFTER INSERT ON customer
FOR EACH ROW
BEGIN
    INSERT INTO audit_log (user_id, action, entity_type, entity_id, details)
    VALUES (
        NULL,  -- System action, no specific user
        'CUSTOMER_CREATED',
        'customer',
        NEW.customer_id,
        JSON_OBJECT(
            'customer_name', CONCAT(NEW.first_name, ' ', NEW.last_name),
            'email', NEW.email,
            'date_of_birth', NEW.date_of_birth,
            'created_at', NEW.created_at
        )
    );
END //
DELIMITER ;

-- 1.6 INDEXES (2 Indexes for performance optimization)

-- 1.6.1 Index 1: Optimize searching for claims by status (frequent reporting filter)

CREATE INDEX idx_claim_status ON claim (status);

-- 1.6.2 Index 2: Optimize searching the audit log by entity_type (frequent administrative search)

CREATE INDEX idx_audit_entity_type ON audit_log (entity_type, entity_id);



