USE grp6_insurance;

-- DATA QUERY LANGUAGE (DQL) SCRIPT: Complex Queries for Business Analysis & Machine Learning


-- SECTION 1: COMPLEX ANALYTICAL QUERIES

-- QUERY 1: Customer Risk Profile Analysis with Window Functions

-- Purpose: Analyze customer risk based on claims history, policy type, and payment behavior
-- Uses: Multiple JOINs, Window Functions, Aggregation, JSON extraction
-- Business Value: Risk assessment for underwriting and pricing

SELECT 
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    c.date_of_birth,
    TIMESTAMPDIFF(YEAR, c.date_of_birth, CURDATE()) AS age,
    pr.product_name,
    p.policy_number,
    p.premium,
    p.status AS policy_status,
    
    -- Extract XML data
    SUBSTRING_INDEX(SUBSTRING_INDEX(p.policy_data, '<RiskState>', -1), '</RiskState>', 1) AS risk_state,
    CAST(SUBSTRING_INDEX(SUBSTRING_INDEX(p.policy_data, '<RatingFactor>', -1), '</RatingFactor>', 1) AS DECIMAL(10,2)) AS rating_factor,
    
    -- Claims statistics
    COUNT(DISTINCT cl.claim_id) AS total_claims,
    COALESCE(SUM(cl.claim_amount), 0) AS total_claim_amount,
    COALESCE(AVG(cl.claim_amount), 0) AS avg_claim_amount,
    
    -- Payment behavior
    COUNT(DISTINCT pm.payment_id) AS total_payments,
    SUM(CASE WHEN pm.payment_status = 'completed' THEN 1 ELSE 0 END) AS successful_payments,
    SUM(CASE WHEN pm.payment_status = 'failed' THEN 1 ELSE 0 END) AS failed_payments,
    
    -- Window functions for ranking and comparison
    ROW_NUMBER() OVER (PARTITION BY pr.product_name ORDER BY COUNT(cl.claim_id) DESC) AS risk_rank_by_product,
    PERCENT_RANK() OVER (ORDER BY COUNT(cl.claim_id)) AS claims_percentile,
    
    -- Calculate loss ratio (claims / premium)
    CASE 
        WHEN p.premium > 0 THEN ROUND((COALESCE(SUM(cl.claim_amount), 0) / p.premium) * 100, 2)
        ELSE 0 
    END AS loss_ratio_percent,
    
    -- Risk category
    CASE 
        WHEN COUNT(cl.claim_id) = 0 THEN 'Low Risk'
        WHEN COUNT(cl.claim_id) = 1 THEN 'Medium Risk'
        WHEN COUNT(cl.claim_id) >= 2 THEN 'High Risk'
        ELSE 'Unknown'
    END AS risk_category

FROM customer c
JOIN policy p ON c.customer_id = p.customer_id
JOIN quote q ON p.quote_id = q.quote_id
JOIN product pr ON q.product_id = pr.product_id
LEFT JOIN claim cl ON p.policy_id = cl.policy_id
LEFT JOIN payment pm ON p.policy_id = pm.policy_id

WHERE p.status IN ('active', 'pending_payment')

GROUP BY 
    c.customer_id, c.first_name, c.last_name, c.date_of_birth,
    pr.product_name, p.policy_number, p.premium, p.status, p.policy_data

HAVING total_claims >= 0

ORDER BY loss_ratio_percent DESC, total_claim_amount DESC;



-- QUERY 2: Policy Performance & Revenue Analysis with Subqueries

-- Purpose: Analyze policy performance, revenue trends, and identify profitable segments
-- Uses: Subqueries, CTEs, Aggregation, Date functions, CASE statements
-- Business Value: Revenue optimization and product performance

WITH PolicyRevenue AS (
    SELECT 
        p.policy_id,
        p.policy_number,
        pr.product_name,
        p.premium,
        p.start_date,
        p.end_date,
        DATEDIFF(p.end_date, p.start_date) AS policy_duration_days,
        
        -- Extract province from XML
        SUBSTRING_INDEX(SUBSTRING_INDEX(p.policy_data, '<RiskState>', -1), '</RiskState>', 1) AS province,
        
        -- Calculate total payments received
        (SELECT COALESCE(SUM(pm.amount), 0) 
         FROM payment pm 
         WHERE pm.policy_id = p.policy_id 
         AND pm.payment_status = 'completed') AS total_revenue,
        
        -- Calculate total claims paid
        (SELECT COALESCE(SUM(cp.amount), 0) 
         FROM claim c
         JOIN claim_payment cp ON c.claim_id = cp.claim_id
         WHERE c.policy_id = p.policy_id) AS total_claims_paid,
        
        -- Count claims
        (SELECT COUNT(*) 
         FROM claim c 
         WHERE c.policy_id = p.policy_id) AS claim_count
        
    FROM policy p
    JOIN quote q ON p.quote_id = q.quote_id
    JOIN product pr ON q.product_id = pr.product_id
    WHERE p.status IN ('active', 'cancelled', 'expired')
)

SELECT 
    product_name,
    province,
    COUNT(policy_id) AS total_policies,
    
    -- Revenue metrics
    SUM(total_revenue) AS total_revenue_collected,
    AVG(total_revenue) AS avg_revenue_per_policy,
    SUM(premium) AS total_premium_expected,
    
    -- Claims metrics
    SUM(total_claims_paid) AS total_claims_expense,
    AVG(total_claims_paid) AS avg_claims_per_policy,
    SUM(claim_count) AS total_claim_count,
    
    -- Profitability metrics
    SUM(total_revenue) - SUM(total_claims_paid) AS net_profit,
    ROUND((SUM(total_claims_paid) / NULLIF(SUM(total_revenue), 0)) * 100, 2) AS loss_ratio_percent,
    
    -- Performance indicators
    CASE 
        WHEN SUM(total_revenue) - SUM(total_claims_paid) > 0 THEN 'Profitable'
        WHEN SUM(total_revenue) - SUM(total_claims_paid) = 0 THEN 'Break-even'
        ELSE 'Loss-making'
    END AS profitability_status,
    
    -- Average policy duration
    AVG(policy_duration_days) AS avg_policy_duration_days,
    
    -- Collection rate
    ROUND((SUM(total_revenue) / NULLIF(SUM(premium), 0)) * 100, 2) AS collection_rate_percent

FROM PolicyRevenue

GROUP BY product_name, province

HAVING total_policies > 0

ORDER BY net_profit DESC, total_revenue_collected DESC;



-- QUERY 3: Claims Pattern Analysis with JSON Extraction

-- Purpose: Analyze claim patterns, processing times, and audit trail
-- Uses: JSON functions, Date arithmetic, Multiple JOINs, Aggregation
-- Business Value: Claims process optimization and fraud detection

SELECT 
    cl.claim_id,
    cl.claim_number,
    p.policy_number,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    pr.product_name,
    cl.incident_date,
    cl.report_date,
    cl.claim_amount,
    cl.status AS claim_status,
    
    -- Calculate processing time
    DATEDIFF(cl.report_date, cl.incident_date) AS days_to_report,
    
    -- Claim payment information
    COALESCE(cp.amount, 0) AS amount_paid,
    cp.approved_by,
    cp.paid_at,
    
    CASE 
        WHEN cp.paid_at IS NOT NULL 
        THEN DATEDIFF(cp.paid_at, cl.report_date)
        ELSE NULL
    END AS days_to_payment,
    
    -- Document count
    (SELECT COUNT(*) 
     FROM claim_document cd 
     WHERE cd.claim_id = cl.claim_id) AS document_count,
    
    -- Extract audit log details with JSON functions
    (SELECT JSON_EXTRACT(al.details, '$.incident_type')
     FROM audit_log al
     WHERE al.entity_type = 'claim' 
     AND al.entity_id = cl.claim_id
     LIMIT 1) AS incident_type_from_audit,
    
    -- Extract customer location from address
    a.city,
    a.province,
    
    -- Claim to premium ratio
    ROUND((cl.claim_amount / NULLIF(p.premium, 0)) * 100, 2) AS claim_to_premium_ratio,
    
    -- Fraud risk indicators
    CASE 
        WHEN DATEDIFF(cl.report_date, cl.incident_date) > 30 THEN 'Late Report'
        WHEN cl.claim_amount > p.premium * 2 THEN 'High Claim Amount'
        WHEN (SELECT COUNT(*) FROM claim WHERE policy_id = p.policy_id) > 2 THEN 'Multiple Claims'
        ELSE 'Normal'
    END AS risk_flag,
    
    -- Status analysis
    CASE 
        WHEN cl.status = 'paid' AND cp.paid_at IS NOT NULL THEN 'Completed'
        WHEN cl.status = 'approved' AND cp.amount IS NULL THEN 'Pending Payment'
        WHEN cl.status = 'rejected' THEN 'Denied'
        WHEN cl.status IN ('submitted', 'in_review') THEN 'In Process'
        ELSE 'Unknown'
    END AS processing_status

FROM claim cl
JOIN policy p ON cl.policy_id = p.policy_id
JOIN customer c ON p.customer_id = c.customer_id
JOIN quote q ON p.quote_id = q.quote_id
JOIN product pr ON q.product_id = pr.product_id
LEFT JOIN claim_payment cp ON cl.claim_id = cp.claim_id
LEFT JOIN address a ON c.customer_id = a.customer_id AND a.is_primary = TRUE

WHERE cl.status IN ('submitted', 'in_review', 'approved', 'rejected', 'paid')

ORDER BY cl.incident_date DESC, cl.claim_amount DESC;



-- QUERY 4: Customer Behavior & Engagement Analysis with Full-Text Concepts

-- Purpose: Analyze customer engagement patterns and product preferences
-- Uses: Grouping, Aggregation, Window functions, String matching (simulating full-text)
-- Business Value: Customer retention and cross-selling opportunities

SELECT 
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    c.email,
    c.phone,
    TIMESTAMPDIFF(YEAR, c.date_of_birth, CURDATE()) AS age,
    
    -- Age group
    CASE 
        WHEN TIMESTAMPDIFF(YEAR, c.date_of_birth, CURDATE()) < 30 THEN '18-29'
        WHEN TIMESTAMPDIFF(YEAR, c.date_of_birth, CURDATE()) < 40 THEN '30-39'
        WHEN TIMESTAMPDIFF(YEAR, c.date_of_birth, CURDATE()) < 50 THEN '40-49'
        WHEN TIMESTAMPDIFF(YEAR, c.date_of_birth, CURDATE()) < 60 THEN '50-59'
        ELSE '60+'
    END AS age_group,
    
    a.province,
    
    -- Product ownership
    GROUP_CONCAT(DISTINCT pr.product_name ORDER BY pr.product_name) AS products_owned,
    COUNT(DISTINCT p.policy_id) AS total_policies,
    COUNT(DISTINCT q.quote_id) AS total_quotes,
    
    -- Quote conversion rate
    ROUND((COUNT(DISTINCT p.policy_id) / NULLIF(COUNT(DISTINCT q.quote_id), 0)) * 100, 2) AS quote_conversion_rate,
    
    -- Financial metrics
    SUM(p.premium) AS total_premium_value,
    AVG(p.premium) AS avg_policy_premium,
    
    -- Engagement metrics
    (SELECT COUNT(*) 
     FROM audit_log al 
     WHERE al.user_id = ua.user_id) AS portal_activities,
    
    ua.last_login,
    DATEDIFF(CURDATE(), ua.last_login) AS days_since_last_login,
    
    -- JSON extraction from audit log for user behavior
    (SELECT JSON_EXTRACT(al.details, '$.device')
     FROM audit_log al
     WHERE al.user_id = ua.user_id
     AND al.action LIKE '%Login%'
     ORDER BY al.timestamp DESC
     LIMIT 1) AS preferred_device,
    
    -- Customer lifetime value estimate
    SUM(p.premium) + COALESCE((SELECT SUM(pm.amount) 
                               FROM payment pm 
                               JOIN policy pol ON pm.policy_id = pol.policy_id
                               WHERE pol.customer_id = c.customer_id
                               AND pm.payment_status = 'completed'), 0) AS customer_lifetime_value,
    
    -- Customer status
    CASE 
        WHEN COUNT(DISTINCT CASE WHEN p.status = 'active' THEN p.policy_id END) > 0 THEN 'Active'
        WHEN COUNT(DISTINCT CASE WHEN p.status = 'cancelled' THEN p.policy_id END) > 0 THEN 'Churned'
        WHEN COUNT(DISTINCT q.quote_id) > 0 AND COUNT(DISTINCT p.policy_id) = 0 THEN 'Prospect'
        ELSE 'Inactive'
    END AS customer_status,
    
    -- Churn risk (simulating text search on descriptions)
    CASE 
        WHEN DATEDIFF(CURDATE(), ua.last_login) > 180 THEN 'High Risk'
        WHEN DATEDIFF(CURDATE(), ua.last_login) > 90 THEN 'Medium Risk'
        WHEN COUNT(DISTINCT CASE WHEN p.status = 'cancelled' THEN p.policy_id END) > 0 THEN 'High Risk'
        ELSE 'Low Risk'
    END AS churn_risk,
    
    -- Cross-sell opportunity
    CASE 
        WHEN COUNT(DISTINCT pr.product_id) = 1 THEN 'High Opportunity'
        WHEN COUNT(DISTINCT pr.product_id) = 2 THEN 'Medium Opportunity'
        ELSE 'Low Opportunity'
    END AS cross_sell_opportunity

FROM customer c
LEFT JOIN address a ON c.customer_id = a.customer_id AND a.is_primary = TRUE
LEFT JOIN user_account ua ON c.customer_id = ua.customer_id
LEFT JOIN policy p ON c.customer_id = p.customer_id
LEFT JOIN quote q ON c.customer_id = q.customer_id AND q.quote_id = p.quote_id
LEFT JOIN product pr ON q.product_id = pr.product_id

GROUP BY 
    c.customer_id, c.first_name, c.last_name, c.email, c.phone, 
    c.date_of_birth, a.province, ua.user_id, ua.last_login

ORDER BY customer_lifetime_value DESC, total_policies DESC;



-- SECTION 2: MACHINE LEARNING DATASETS


-- ML DATASET 1: CLAIMS PREDICTION (Classification/Regression)

-- Purpose: Predict claim probability and claim amount
-- ML Applications: Classification (will claim occur?), Regression (claim amount)
-- Target Variables: has_claim (binary), claim_amount (continuous)

SELECT 
    p.policy_id,
    p.policy_number,
    
    -- Customer demographics
    TIMESTAMPDIFF(YEAR, c.date_of_birth, CURDATE()) AS customer_age,
    CASE 
        WHEN TIMESTAMPDIFF(YEAR, c.date_of_birth, CURDATE()) < 30 THEN 1
        WHEN TIMESTAMPDIFF(YEAR, c.date_of_birth, CURDATE()) < 50 THEN 2
        ELSE 3
    END AS age_category,
    
    -- Geographic features
    SUBSTRING_INDEX(SUBSTRING_INDEX(p.policy_data, '<RiskState>', -1), '</RiskState>', 1) AS province,
    a.city,
    
    -- Policy features
    pr.product_id,
    pr.product_name,
    p.premium,
    DATEDIFF(p.end_date, p.start_date) AS policy_duration_days,
    
    -- Extract XML features
    CAST(SUBSTRING_INDEX(SUBSTRING_INDEX(p.policy_data, '<RatingFactor>', -1), '</RatingFactor>', 1) AS DECIMAL(10,2)) AS rating_factor,
    CAST(SUBSTRING_INDEX(SUBSTRING_INDEX(p.policy_data, '<Deductible>', -1), '</Deductible>', 1) AS DECIMAL(10,2)) AS deductible,
    
    -- Payment behavior features
    COUNT(DISTINCT pm.payment_id) AS payment_count,
    SUM(CASE WHEN pm.payment_status = 'completed' THEN 1 ELSE 0 END) AS completed_payments,
    SUM(CASE WHEN pm.payment_status = 'failed' THEN 1 ELSE 0 END) AS failed_payments,
    AVG(pm.amount) AS avg_payment_amount,
    
    -- Coverage features
    COUNT(DISTINCT pc.coverage_id) AS coverage_count,
    AVG(pc.coverage_limit) AS avg_coverage_limit,
    AVG(pc.deductible) AS avg_deductible,
    
    -- Historical claim features
    COUNT(DISTINCT cl.claim_id) AS previous_claims_count,
    
    -- Target variables for ML
    CASE WHEN COUNT(DISTINCT cl.claim_id) > 0 THEN 1 ELSE 0 END AS has_claim,
    COALESCE(SUM(cl.claim_amount), 0) AS total_claim_amount,
    COALESCE(AVG(cl.claim_amount), 0) AS avg_claim_amount,
    COALESCE(MAX(cl.claim_amount), 0) AS max_claim_amount,
    
    -- Derived features
    p.premium / NULLIF(DATEDIFF(p.end_date, p.start_date), 0) AS premium_per_day,
    CASE 
        WHEN p.status = 'active' THEN 1
        WHEN p.status = 'cancelled' THEN 2
        WHEN p.status = 'expired' THEN 3
        ELSE 4
    END AS policy_status_encoded

FROM policy p
JOIN customer c ON p.customer_id = c.customer_id
JOIN quote q ON p.quote_id = q.quote_id
JOIN product pr ON q.product_id = pr.product_id
LEFT JOIN address a ON c.customer_id = a.customer_id AND a.is_primary = TRUE
LEFT JOIN payment pm ON p.policy_id = pm.policy_id
LEFT JOIN policy_coverage pc ON p.policy_id = pc.policy_id
LEFT JOIN claim cl ON p.policy_id = cl.policy_id

GROUP BY 
    p.policy_id, p.policy_number, c.date_of_birth, pr.product_id, 
    pr.product_name, p.premium, p.start_date, p.end_date, 
    p.policy_data, p.status, a.city

ORDER BY p.policy_id;



-- ML DATASET 2: CUSTOMER CHURN PREDICTION (Classification)

-- Purpose: Predict which customers are likely to cancel policies
-- ML Application: Binary Classification
-- Target Variable: is_churned (0 = active, 1 = cancelled/inactive)

SELECT 
    c.customer_id,
    
    -- Demographic features
    TIMESTAMPDIFF(YEAR, c.date_of_birth, CURDATE()) AS age,
    CASE 
        WHEN TIMESTAMPDIFF(YEAR, c.date_of_birth, CURDATE()) < 30 THEN 'Young'
        WHEN TIMESTAMPDIFF(YEAR, c.date_of_birth, CURDATE()) < 50 THEN 'Middle'
        ELSE 'Senior'
    END AS age_segment,
    a.province,
    
    -- Account features
    DATEDIFF(CURDATE(), c.created_at) AS customer_tenure_days,
    COALESCE(DATEDIFF(CURDATE(), ua.last_login), 999) AS days_since_last_login,
    
    -- Policy portfolio features
    COUNT(DISTINCT p.policy_id) AS total_policies,
    COUNT(DISTINCT CASE WHEN p.status = 'active' THEN p.policy_id END) AS active_policies,
    COUNT(DISTINCT CASE WHEN p.status = 'cancelled' THEN p.policy_id END) AS cancelled_policies,
    COUNT(DISTINCT pr.product_id) AS product_diversity,
    
    -- Financial features
    SUM(p.premium) AS total_premium_value,
    AVG(p.premium) AS avg_premium,
    
    -- Engagement features
    (SELECT COUNT(*) FROM audit_log al WHERE al.user_id = ua.user_id) AS total_login_count,
    (SELECT COUNT(*) 
     FROM audit_log al 
     WHERE al.user_id = ua.user_id 
     AND al.timestamp >= DATE_SUB(CURDATE(), INTERVAL 90 DAY)) AS recent_login_count,
    
    -- Claims experience
    COUNT(DISTINCT cl.claim_id) AS total_claims,
    COUNT(DISTINCT CASE WHEN cl.status = 'rejected' THEN cl.claim_id END) AS rejected_claims,
    COALESCE(SUM(cl.claim_amount), 0) AS total_claimed,
    
    -- Payment behavior
    SUM(CASE WHEN pm.payment_status = 'failed' THEN 1 ELSE 0 END) AS failed_payment_count,
    SUM(CASE WHEN pm.payment_status = 'completed' THEN 1 ELSE 0 END) AS successful_payment_count,
    
    -- Quote conversion
    COUNT(DISTINCT q.quote_id) AS total_quotes,
    ROUND((COUNT(DISTINCT p.policy_id) / NULLIF(COUNT(DISTINCT q.quote_id), 0)) * 100, 2) AS conversion_rate,
    
    -- Target variable (Churn indicator)
    CASE 
        WHEN COUNT(DISTINCT CASE WHEN p.status = 'active' THEN p.policy_id END) = 0 
        AND COUNT(DISTINCT p.policy_id) > 0 THEN 1
        WHEN COALESCE(DATEDIFF(CURDATE(), ua.last_login), 999) > 180 THEN 1
        ELSE 0
    END AS is_churned,
    
    -- Churn probability indicators
    CASE 
        WHEN COALESCE(DATEDIFF(CURDATE(), ua.last_login), 999) > 180 THEN 'High'
        WHEN COUNT(DISTINCT CASE WHEN p.status = 'cancelled' THEN p.policy_id END) > 0 THEN 'High'
        WHEN SUM(CASE WHEN pm.payment_status = 'failed' THEN 1 ELSE 0 END) > 2 THEN 'Medium'
        ELSE 'Low'
    END AS churn_risk_category

FROM customer c
LEFT JOIN address a ON c.customer_id = a.customer_id AND a.is_primary = TRUE
LEFT JOIN user_account ua ON c.customer_id = ua.customer_id
LEFT JOIN policy p ON c.customer_id = p.customer_id
LEFT JOIN quote q ON c.customer_id = q.customer_id
LEFT JOIN product pr ON q.product_id = pr.product_id
LEFT JOIN claim cl ON p.policy_id = cl.policy_id
LEFT JOIN payment pm ON p.policy_id = pm.policy_id

GROUP BY 
    c.customer_id, c.date_of_birth, c.created_at, 
    a.province, ua.user_id, ua.last_login

ORDER BY is_churned DESC, churn_risk_category, total_premium_value DESC;



-- ML DATASET 3: PREMIUM PRICING OPTIMIZATION (Regression/Clustering)

-- Purpose: Optimize premium pricing based on risk factors and market segmentation
-- ML Applications: Regression (price prediction), Clustering (customer segmentation)
-- Target Variable: premium (continuous)

SELECT 
    p.policy_id,
    p.policy_number,
    p.premium AS actual_premium,
    
    -- Product features
    pr.product_id,
    pr.product_name,
    
    -- Customer risk features
    TIMESTAMPDIFF(YEAR, c.date_of_birth, p.start_date) AS age_at_policy_start,
    
    -- Geographic risk features
    SUBSTRING_INDEX(SUBSTRING_INDEX(p.policy_data, '<RiskState>', -1), '</RiskState>', 1) AS risk_province,
    a.city AS risk_city,
    
    -- Policy features from XML
    CAST(SUBSTRING_INDEX(SUBSTRING_INDEX(p.policy_data, '<RatingFactor>', -1), '</RatingFactor>', 1) AS DECIMAL(10,2)) AS base_rating_factor,
    CAST(SUBSTRING_INDEX(SUBSTRING_INDEX(p.policy_data, '<Deductible>', -1), '</Deductible>', 1) AS DECIMAL(10,2)) AS chosen_deductible,
    
    -- Coverage features
    COUNT(DISTINCT pc.coverage_id) AS number_of_coverages,
    SUM(pc.coverage_limit) AS total_coverage_limit,
    AVG(pc.coverage_limit) AS avg_coverage_limit,
    MAX(pc.coverage_limit) AS max_coverage_limit,
    AVG(pc.deductible) AS avg_coverage_deductible,
    
    -- Historical claims (risk indicators)
    COALESCE((SELECT COUNT(*) 
              FROM claim cl2 
              JOIN policy p2 ON cl2.policy_id = p2.policy_id
              WHERE p2.customer_id = c.customer_id
              AND cl2.incident_date < p.start_date), 0) AS prior_claims_count,
    
    COALESCE((SELECT SUM(cl2.claim_amount) 
              FROM claim cl2 
              JOIN policy p2 ON cl2.policy_id = p2.policy_id
              WHERE p2.customer_id = c.customer_id
              AND cl2.incident_date < p.start_date), 0) AS prior_claims_amount,
    
    -- Current policy claims
    COUNT(DISTINCT cl.claim_id) AS current_claims_count,
    COALESCE(SUM(cl.claim_amount), 0) AS current_claims_amount,
    
    -- Loss ratio (actual vs predicted)
    CASE 
        WHEN p.premium > 0 THEN 
        ROUND((COALESCE(SUM(cl.claim_amount), 0) / p.premium) * 100, 2)
        ELSE 0 
    END AS actual_loss_ratio,
    
    -- Policy duration
    DATEDIFF(p.end_date, p.start_date) AS policy_term_days,
    
    -- Payment reliability
    (SELECT COUNT(*) 
     FROM payment pm 
     WHERE pm.policy_id = p.policy_id 
     AND pm.payment_status = 'completed') AS completed_payments,
    
    (SELECT COUNT(*) 
     FROM payment pm 
     WHERE pm.policy_id = p.policy_id 
     AND pm.payment_status = 'failed') AS failed_payments,
    
    -- Quote details
    q.premium AS quoted_premium,
    ROUND(((p.premium - q.premium) / NULLIF(q.premium, 0)) * 100, 2) AS premium_adjustment_percent,
    
    -- Competitive features
    (SELECT COUNT(*) 
     FROM quote q2 
     WHERE q2.customer_id = c.customer_id 
     AND q2.product_id = pr.product_id) AS quote_count_for_product,
    
    -- Segmentation features for clustering
    CASE 
        WHEN p.premium < 500 THEN 'Budget'
        WHEN p.premium < 1500 THEN 'Standard'
        ELSE 'Premium'
    END AS premium_segment,
    
    CASE 
        WHEN COUNT(DISTINCT pc.coverage_id) <= 2 THEN 'Basic'
        WHEN COUNT(DISTINCT pc.coverage_id) <= 4 THEN 'Enhanced'
        ELSE 'Comprehensive'
    END AS coverage_segment,
    
    -- Expected premium (simplified pricing model)
    (500 + 
     (TIMESTAMPDIFF(YEAR, c.date_of_birth, p.start_date) * 10) + 
     (COUNT(DISTINCT pc.coverage_id) * 100) +
     (COALESCE((SELECT COUNT(*) FROM claim cl2 JOIN policy p2 ON cl2.policy_id = p2.policy_id
               WHERE p2.customer_id = c.customer_id), 0) * 200)
    ) AS estimated_premium,
    
    p.status AS policy_status

FROM policy p
JOIN customer c ON p.customer_id = c.customer_id
JOIN quote q ON p.quote_id = q.quote_id
JOIN product pr ON q.product_id = pr.product_id
LEFT JOIN address a ON c.customer_id = a.customer_id AND a.is_primary = TRUE
LEFT JOIN policy_coverage pc ON p.policy_id = pc.policy_id
LEFT JOIN claim cl ON p.policy_id = cl.policy_id

GROUP BY 
    p.policy_id, p.policy_number, p.premium, p.start_date, p.end_date,
    p.status, p.policy_data, pr.product_id, pr.product_name,
    c.customer_id, c.date_of_birth, q.premium, a.city

ORDER BY p.policy_id;



-- Summary Statistics for Data Quality Check

SELECT 
    'Total Customers' AS metric, COUNT(*) AS value FROM customer
UNION ALL
SELECT 'Total Policies', COUNT(*) FROM policy
UNION ALL
SELECT 'Active Policies', COUNT(*) FROM policy WHERE status = 'active'
UNION ALL
SELECT 'Total Claims', COUNT(*) FROM claim
UNION ALL
SELECT 'Paid Claims', COUNT(*) FROM claim WHERE status = 'paid'
UNION ALL
SELECT 'Total Payments', COUNT(*) FROM payment
UNION ALL
SELECT 'Total Revenue', CAST(SUM(amount) AS CHAR) FROM payment WHERE payment_status = 'completed'
UNION ALL
SELECT 'Total Claims Paid', CAST(SUM(amount) AS CHAR) FROM claim_payment;
