USE grp6_insurance;

-- Disable checks for bulk insert performance and to temporarily bypass foreign key order for setup
SET FOREIGN_KEY_CHECKS = 0;
SET SQL_SAFE_UPDATES = 0;

-- 1. INSERT OPERATIONS (Total Records: 280+)

-- 1.1 Products (4 Records)
INSERT INTO product (product_name, description) VALUES
('HomeShield', 'Comprehensive property insurance for homeowners in Canada.'), -- ID 1
('AutoGuard', 'Standard and premium plans for car insurance.'), -- ID 2
('TravelSure', 'Single-trip and annual multi-trip travel insurance.'), -- ID 3
('SmallBizProtect', 'Commercial general liability and property insurance for small businesses.'); -- ID 4

-- 1.2 Coverage (8 Records)
INSERT INTO coverage (product_id, coverage_name, coverage_description, default_limit, default_deductible) VALUES
(1, 'Building & Contents', 'Covers physical structure and personal belongings.', 500000.00, 1000.00), -- ID 1
(1, 'Additional Living Expense', 'Covers costs if home is uninhabitable.', 50000.00, 500.00),      -- ID 2
(2, 'Collision', 'Covers damage from a collision.', 10000.00, 500.00),                             -- ID 3
(2, 'Comprehensive', 'Covers non-collision incidents (theft, fire).', 10000.00, 500.00),         -- ID 4
(2, 'Third-Party Liability', 'Mandatory liability coverage.', 1000000.00, 0.00),                 -- ID 5
(3, 'Emergency Medical', 'Covers hospital and medical costs abroad.', 5000000.00, 0.00),          -- ID 6
(3, 'Trip Cancellation', 'Covers prepaid travel costs if trip is cancelled.', 10000.00, 50.00),  -- ID 7
(4, 'General Liability', 'Covers legal defense and damages for bodily injury/property damage.', 2000000.00, 500.00); -- ID 8

-- 1.3 Customers (25 Records)
INSERT INTO customer (first_name, last_name, date_of_birth, email, phone) VALUES
('Liam', 'Smith', '1985-04-12', 'liam.smith@example.com', '416-555-0101'), -- ID 1
('Olivia', 'Jones', '1990-11-20', 'olivia.jones@example.com', '647-555-0102'), -- ID 2
('Noah', 'Brown', '1975-01-05', 'noah.brown@example.com', '905-555-0103'), -- ID 3
('Emma', 'Davis', '2000-08-15', 'emma.davis@example.com', '613-555-0104'), -- ID 4
('Oliver', 'Wilson', '1968-02-28', 'oliver.wilson@example.com', '514-555-0105'), -- ID 5
('Ava', 'Miller', '1995-06-03', 'ava.miller@example.com', '403-555-0106'), -- ID 6
('Elijah', 'Taylor', '1982-12-10', 'elijah.taylor@example.com', '780-555-0107'), -- ID 7
('Charlotte', 'Moore', '1979-03-25', 'charlotte.moore@example.com', '604-555-0108'), -- ID 8
('William', 'White', '1992-07-07', 'william.white@example.com', '204-555-0109'), -- ID 9
('Amelia', 'Harris', '1988-09-30', 'amelia.harris@example.com', '506-555-0110'), -- ID 10
('James', 'Clark', '1970-10-18', 'james.clark@example.com', '902-555-0111'), -- ID 11
('Sophia', 'Lewis', '1998-05-01', 'sophia.lewis@example.com', '306-555-0112'), -- ID 12
('Benjamin', 'Hall', '1980-04-04', 'benjamin.hall@example.com', '709-555-0113'), -- ID 13
('Isabella', 'Walker', '1973-01-22', 'isabella.walker@example.com', '587-555-0114'), -- ID 14
('Lucas', 'Young', '1996-11-11', 'lucas.young@example.com', '226-555-0115'), -- ID 15
('Mia', 'King', '1989-02-14', 'mia.king@example.com', '519-555-0116'), -- ID 16
('Henry', 'Wright', '1977-07-29', 'henry.wright@example.com', '416-555-0117'), -- ID 17
('Evelyn', 'Baker', '1994-12-08', 'evelyn.baker@example.com', '647-555-0118'), -- ID 18
('Alexander', 'Adams', '1983-05-19', 'alexander.adams@example.com', '905-555-0119'), -- ID 19
('Abigail', 'Scott', '1972-03-09', 'abigail.scott@example.com', '613-555-0120'), -- ID 20
('Daniel', 'Nelson', '1991-10-27', 'daniel.nelson@example.com', '514-555-0121'), -- ID 21
('Emily', 'Carter', '1976-06-16', 'emily.carter@example.com', '403-555-0122'), -- ID 22
('Michael', 'Mitchell', '1999-09-02', 'michael.mitchell@example.com', '780-555-0123'), -- ID 23
('Elizabeth', 'Perez', '1984-01-30', 'elizabeth.perez@example.com', '604-555-0124'), -- ID 24
('Joseph', 'Roberts', '1965-08-21', 'joseph.roberts@example.com', '204-555-0125'); -- ID 25

-- 1.4 Address (25 Records)
INSERT INTO address (customer_id, address_line_1, address_line_2, city, province, postal_code, country, is_primary) VALUES
(1, '123 Main St', NULL, 'Toronto', 'ON', 'M1A 0A1', 'Canada', TRUE),
(2, '45 Oak Ave', 'Unit 102', 'Toronto', 'ON', 'M4B 1X2', 'Canada', TRUE),
(3, '789 Pine Cres', NULL, 'Mississauga', 'ON', 'L5R 3K7', 'Canada', TRUE),
(4, '10 Elm Rd', NULL, 'Ottawa', 'ON', 'K1S 5B3', 'Canada', TRUE),
(5, '20 Maple Blvd', NULL, 'Montreal', 'QC', 'H1A 0B1', 'Canada', TRUE),
(6, '33 Cedar Dr', 'Apt 2B', 'Calgary', 'AB', 'T2P 0A1', 'Canada', TRUE),
(7, '44 Willow Way', NULL, 'Edmonton', 'AB', 'T5J 0A1', 'Canada', TRUE),
(8, '55 Birch Ln', NULL, 'Vancouver', 'BC', 'V6B 1C4', 'Canada', TRUE),
(9, '66 Spruce Grv', 'House B', 'Winnipeg', 'MB', 'R3C 0A1', 'Canada', TRUE),
(10, '77 Poplar Hts', NULL, 'Fredericton', 'NB', 'E3B 0A1', 'Canada', TRUE),
(11, '88 Ash Pkwy', NULL, 'Halifax', 'NS', 'B3H 0A1', 'Canada', TRUE),
(12, '99 Larch Mews', NULL, 'Regina', 'SK', 'S4P 0A1', 'Canada', TRUE),
(13, '101 Hemlock Rd', NULL, 'St. John''s', 'NL', 'A1C 0A1', 'Canada', TRUE),
(14, '112 Alder Crt', NULL, 'Calgary', 'AB', 'T3G 4H8', 'Canada', TRUE),
(15, '123 Fir St', NULL, 'London', 'ON', 'N6A 1A1', 'Canada', TRUE),
(16, '134 Juniper Pl', 'Unit 3', 'Kitchener', 'ON', 'N2G 1A1', 'Canada', TRUE),
(17, '145 Redwood Dr', NULL, 'Toronto', 'ON', 'M5V 2H1', 'Canada', TRUE),
(18, '156 Sequoia Rd', 'Floor 5', 'Toronto', 'ON', 'M5V 2H2', 'Canada', TRUE),
(19, '167 Cypress Wy', NULL, 'Mississauga', 'ON', 'L4Z 1S9', 'Canada', TRUE),
(20, '178 Yew Crt', NULL, 'Ottawa', 'ON', 'K1A 0A1', 'Canada', TRUE),
(21, '189 Dogwood Blv', NULL, 'Laval', 'QC', 'H7A 0A1', 'Canada', TRUE),
(22, '190 Hawthorn Trl', NULL, 'Calgary', 'AB', 'T2R 0A1', 'Canada', TRUE),
(23, '201 Pussywillow Aly', NULL, 'Edmonton', 'AB', 'T6G 2E1', 'Canada', TRUE),
(24, '212 Tamarack St', NULL, 'Richmond', 'BC', 'V6Y 2A1', 'Canada', TRUE),
(25, '223 Sumac Ave', 'Suite 10', 'Winnipeg', 'MB', 'R3B 0A1', 'Canada', TRUE);

-- 1.5 User Accounts (25 Records)
INSERT INTO user_account (customer_id, email, password_hash, last_login) VALUES
(1, 'portal.liam@example.com', 'hash_12345', '2025-11-01 10:00:00'),
(2, 'portal.olivia@example.com', 'hash_23456', '2025-11-20 15:30:00'),
(3, 'portal.noah@example.com', 'hash_34567', '2025-11-15 09:00:00'),
(4, 'portal.emma@example.com', 'hash_45678', NULL),
(5, 'portal.oliver@example.com', 'hash_56789', '2025-11-28 12:45:00'),
(6, 'portal.ava@example.com', 'hash_67890', '2025-10-10 11:11:11'),
(7, 'portal.elijah@example.com', 'hash_78901', '2025-11-29 14:00:00'),
(8, 'portal.charlotte@example.com', 'hash_89012', NULL),
(9, 'portal.william@example.com', 'hash_90123', '2025-11-05 17:00:00'),
(10, 'portal.amelia@example.com', 'hash_01234', '2025-11-27 13:00:00'),
(11, 'portal.james@example.com', 'hash_11235', '2025-11-30 08:30:00'),
(12, 'portal.sophia@example.com', 'hash_22346', '2025-11-26 10:45:00'),
(13, 'portal.benjamin@example.com', 'hash_33457', '2025-11-18 16:00:00'),
(14, 'portal.isabella@example.com', 'hash_44568', NULL),
(15, 'portal.lucas@example.com', 'hash_55679', '2025-11-02 11:20:00'),
(16, 'portal.mia@example.com', 'hash_66780', '2025-11-21 15:00:00'),
(17, 'portal.henry@example.com', 'hash_77891', '2025-11-24 13:40:00'),
(18, 'portal.evelyn@example.com', 'hash_88902', '2025-11-25 09:15:00'),
(19, 'portal.alexander@example.com', 'hash_99013', '2025-11-19 12:00:00'),
(20, 'portal.abigail@example.com', 'hash_00124', NULL),
(21, 'portal.daniel@example.com', 'hash_11236', '2025-11-08 14:20:00'),
(22, 'portal.emily@example.com', 'hash_22347', '2025-11-12 10:30:00'),
(23, 'portal.michael@example.com', 'hash_33458', '2025-11-13 16:50:00'),
(24, 'portal.elizabeth@example.com', 'hash_44569', '2025-11-14 09:40:00'),
(25, 'portal.joseph@example.com', 'hash_55670', '2025-11-16 11:00:00');

-- 1.6 Quotes (25 Records)
INSERT INTO quote (customer_id, product_id, premium, status, created_at, expires_at) VALUES
(1, 1, 1200.00, 'approved', '2025-01-01', '2025-01-31'), -- ID 1 (Policy created from this)
(2, 2, 850.00, 'approved', '2025-02-10', '2025-03-10'),  -- ID 2 (Policy created from this)
(3, 1, 1500.00, 'submitted', '2025-03-05', '2025-04-05'), -- ID 3
(4, 3, 400.00, 'rejected', '2025-04-20', '2025-05-20'),   -- ID 4
(5, 2, 950.00, 'approved', '2025-05-15', '2025-06-15'),  -- ID 5 (Policy created from this)
(6, 1, 1100.00, 'approved', '2025-06-01', '2025-07-01'),  -- ID 6 (Policy created from this)
(7, 3, 350.00, 'approved', '2025-07-10', '2025-08-10'),   -- ID 7 (Policy created from this)
(8, 2, 1100.00, 'draft', '2025-08-05', '2025-09-05'),     -- ID 8
(9, 1, 1350.00, 'approved', '2025-09-01', '2025-10-01'),  -- ID 9 (Policy created from this)
(10, 2, 750.00, 'approved', '2025-10-15', '2025-11-15'), -- ID 10 (Policy created from this)
(11, 4, 2500.00, 'approved', '2025-11-01', '2025-12-01'), -- ID 11 (Policy created from this)
(12, 1, 1050.00, 'approved', '2025-01-15', '2025-02-15'), -- ID 12 (Policy created from this)
(13, 2, 1250.00, 'approved', '2025-02-20', '2025-03-20'), -- ID 13 (Policy created from this)
(14, 1, 1400.00, 'expired', '2025-03-10', '2025-04-10'),  -- ID 14
(15, 3, 500.00, 'approved', '2025-04-01', '2025-05-01'),  -- ID 15 (Policy created from this)
(16, 2, 800.00, 'approved', '2025-05-20', '2025-06-20'),  -- ID 16 (Policy created from this)
(17, 1, 1600.00, 'approved', '2025-06-15', '2025-07-15'), -- ID 17 (Policy created from this)
(18, 4, 2200.00, 'approved', '2025-07-01', '2025-08-01'), -- ID 18 (Policy created from this)
(19, 2, 900.00, 'approved', '2025-08-10', '2025-09-10'),  -- ID 19 (Policy created from this)
(20, 3, 450.00, 'draft', '2025-09-15', '2025-10-15'),     -- ID 20
(21, 1, 1250.00, 'approved', '2025-10-01', '2025-11-01'), -- ID 21 (Policy created from this)
(22, 2, 1050.00, 'rejected', '2025-10-20', '2025-11-20'), -- ID 22
(23, 1, 1300.00, 'approved', '2025-11-05', '2025-12-05'), -- ID 23 (Policy created from this)
(24, 3, 600.00, 'submitted', '2025-11-10', '2025-12-10'), -- ID 24
(25, 2, 950.00, 'expired', '2025-11-15', '2025-12-15');   -- ID 25

-- 1.7 Quote Answers (30 Records)
INSERT INTO quote_answer (quote_id, question, answer) VALUES
(1, 'Is the property located in a flood zone?', 'No'),
(1, 'Year of home construction?', '2010'),
(1, 'Number of bedrooms?', '3'),
(2, 'Driver age?', '34'),
(2, 'Any accidents in the last 5 years?', 'No'),
(3, 'Property square footage?', '2500'),
(3, 'Does the property have a security system?', 'Yes'),
(5, 'Vehicle make and model?', 'Honda Accord'),
(5, 'Year of vehicle?', '2018'),
(6, 'Year of home construction?', '2005'),
(6, 'Distance to fire hydrant?', '100 meters'),
(7, 'Travel destination?', 'Europe'),
(7, 'Duration of trip?', '2 weeks'),
(9, 'Property square footage?', '3200'),
(9, 'Roof age?', '5 years'),
(10, 'Driver license class?', 'G'),
(10, 'Annual mileage?', '15000'),
(11, 'Business type?', 'Retail'),
(11, 'Number of employees?', '8'),
(12, 'Property construction type?', 'Brick'),
(12, 'Heating system type?', 'Natural gas'),
(13, 'Vehicle usage?', 'Commute'),
(13, 'Parking location?', 'Garage'),
(15, 'Age of travelers?', '45, 47'),
(15, 'Pre-existing medical conditions?', 'None'),
(16, 'Driving record?', 'Clean'),
(17, 'Property alarm system?', 'Yes - Monitored'),
(18, 'Business revenue?', '500000'),
(19, 'Vehicle VIN?', '1HGBH41JXMN109186'),
(21, 'Basement finished?', 'Yes');

-- 1.8 Policies (15 Records) - WITH XML DATA
INSERT INTO policy (customer_id, quote_id, policy_number, start_date, end_date, premium, status, policy_data) VALUES
(1, 1, 100001, '2025-02-01', '2026-02-01', 1200.00, 'active', 
'<PolicyDetails><RiskState>ON</RiskState><RatingFactor>1.0</RatingFactor><Deductible>1000</Deductible><PropertyType>SFH</PropertyType></PolicyDetails>'),
(2, 2, 100002, '2025-03-15', '2026-03-15', 850.00, 'pending_payment', 
'<PolicyDetails><RiskState>ON</RiskState><RatingFactor>0.95</RatingFactor><Deductible>500</Deductible><VehicleYear>2018</VehicleYear></PolicyDetails>'),
(5, 5, 100003, '2025-06-20', '2026-06-20', 950.00, 'active', 
'<PolicyDetails><RiskState>ON</RiskState><RatingFactor>1.05</RatingFactor><Deductible>500</Deductible><VehicleYear>2020</VehicleYear></PolicyDetails>'),
(6, 6, 100004, '2025-07-05', '2026-07-05', 1100.00, 'active', 
'<PolicyDetails><RiskState>AB</RiskState><RatingFactor>0.90</RatingFactor><Deductible>1000</Deductible><PropertyType>Condo</PropertyType></PolicyDetails>'),
(7, 7, 100005, '2025-08-15', '2026-08-15', 350.00, 'active', 
'<PolicyDetails><RiskState>AB</RiskState><RatingFactor>1.0</RatingFactor><Deductible>0</Deductible><TripType>SingleTrip</TripType></PolicyDetails>'),
(9, 9, 100006, '2025-10-10', '2026-10-10', 1350.00, 'active', 
'<PolicyDetails><RiskState>MB</RiskState><RatingFactor>1.10</RatingFactor><Deductible>1500</Deductible><PropertyType>SFH</PropertyType></PolicyDetails>'),
(10, 10, 100007, '2025-11-20', '2026-11-20', 750.00, 'pending_payment', 
'<PolicyDetails><RiskState>NB</RiskState><RatingFactor>0.85</RatingFactor><Deductible>500</Deductible><VehicleYear>2019</VehicleYear></PolicyDetails>'),
(11, 11, 100008, '2025-12-01', '2026-12-01', 2500.00, 'active', 
'<PolicyDetails><RiskState>NS</RiskState><RatingFactor>1.15</RatingFactor><Deductible>500</Deductible><BusinessType>Retail</BusinessType></PolicyDetails>'),
(12, 12, 100009, '2025-02-20', '2026-02-20', 1050.00, 'active', 
'<PolicyDetails><RiskState>SK</RiskState><RatingFactor>0.92</RatingFactor><Deductible>1000</Deductible><PropertyType>SFH</PropertyType></PolicyDetails>'),
(13, 13, 100010, '2025-03-25', '2026-03-25', 1250.00, 'active', 
'<PolicyDetails><RiskState>NL</RiskState><RatingFactor>1.08</RatingFactor><Deductible>750</Deductible><VehicleYear>2021</VehicleYear></PolicyDetails>'),
(15, 15, 100011, '2025-05-05', '2026-05-05', 500.00, 'active', 
'<PolicyDetails><RiskState>ON</RiskState><RatingFactor>1.0</RatingFactor><Deductible>50</Deductible><TripType>Annual</TripType></PolicyDetails>'),
(16, 16, 100012, '2025-06-25', '2026-06-25', 800.00, 'active', 
'<PolicyDetails><RiskState>ON</RiskState><RatingFactor>0.98</RatingFactor><Deductible>500</Deductible><VehicleYear>2017</VehicleYear></PolicyDetails>'),
(17, 17, 100013, '2025-07-20', '2026-07-20', 1600.00, 'active', 
'<PolicyDetails><RiskState>ON</RiskState><RatingFactor>1.12</RatingFactor><Deductible>2000</Deductible><PropertyType>SFH</PropertyType></PolicyDetails>'),
(18, 18, 100014, '2025-08-05', '2026-08-05', 2200.00, 'cancelled', 
'<PolicyDetails><RiskState>ON</RiskState><RatingFactor>1.05</RatingFactor><Deductible>500</Deductible><BusinessType>Office</BusinessType></PolicyDetails>'),
(19, 19, 100015, '2025-09-15', '2026-09-15', 900.00, 'active', 
'<PolicyDetails><RiskState>ON</RiskState><RatingFactor>0.93</RatingFactor><Deductible>500</Deductible><VehicleYear>2022</VehicleYear></PolicyDetails>');

-- 1.9 Policy Coverage (45 Records - 3 coverages per policy on average)
INSERT INTO policy_coverage (policy_id, coverage_id, coverage_limit, deductible) VALUES
-- Policy 1 (HomeShield)
(1, 1, 500000.00, 1000.00),
(1, 2, 50000.00, 500.00),
-- Policy 2 (AutoGuard)
(2, 3, 10000.00, 500.00),
(2, 4, 10000.00, 500.00),
(2, 5, 1000000.00, 0.00),
-- Policy 3 (AutoGuard)
(3, 3, 15000.00, 500.00),
(3, 4, 15000.00, 500.00),
(3, 5, 2000000.00, 0.00),
-- Policy 4 (HomeShield)
(4, 1, 400000.00, 1000.00),
(4, 2, 40000.00, 500.00),
-- Policy 5 (TravelSure)
(5, 6, 5000000.00, 0.00),
(5, 7, 10000.00, 50.00),
-- Policy 6 (HomeShield)
(6, 1, 600000.00, 1500.00),
(6, 2, 60000.00, 500.00),
-- Policy 7 (AutoGuard)
(7, 3, 10000.00, 500.00),
(7, 4, 10000.00, 500.00),
(7, 5, 1000000.00, 0.00),
-- Policy 8 (SmallBizProtect)
(8, 8, 2000000.00, 500.00),
-- Policy 9 (HomeShield)
(9, 1, 450000.00, 1000.00),
(9, 2, 45000.00, 500.00),
-- Policy 10 (AutoGuard)
(10, 3, 12000.00, 750.00),
(10, 4, 12000.00, 750.00),
(10, 5, 1000000.00, 0.00),
-- Policy 11 (TravelSure)
(11, 6, 10000000.00, 0.00),
(11, 7, 15000.00, 100.00),
-- Policy 12 (AutoGuard)
(12, 3, 10000.00, 500.00),
(12, 4, 10000.00, 500.00),
(12, 5, 1000000.00, 0.00),
-- Policy 13 (HomeShield)
(13, 1, 750000.00, 2000.00),
(13, 2, 75000.00, 1000.00),
-- Policy 14 (SmallBizProtect)
(14, 8, 3000000.00, 1000.00),
-- Policy 15 (AutoGuard)
(15, 3, 20000.00, 500.00),
(15, 4, 20000.00, 500.00),
(15, 5, 2000000.00, 0.00);

-- 1.10 Payments (30 Records)
INSERT INTO payment (policy_id, amount, payment_method, payment_status, transaction_date) VALUES
(1, 1200.00, 'credit_card', 'completed', '2025-02-01 10:00:00'),
(2, 425.00, 'bank', 'pending', '2025-03-15 11:00:00'),
(3, 950.00, 'credit_card', 'completed', '2025-06-20 12:00:00'),
(4, 1100.00, 'paypal', 'completed', '2025-07-05 13:00:00'),
(5, 350.00, 'credit_card', 'completed', '2025-08-15 14:00:00'),
(6, 675.00, 'bank', 'completed', '2025-10-10 15:00:00'),
(7, 375.00, 'credit_card', 'failed', '2025-11-20 16:00:00'),
(8, 2500.00, 'bank', 'completed', '2025-12-01 17:00:00'),
(9, 1050.00, 'paypal', 'completed', '2025-02-20 18:00:00'),
(10, 625.00, 'credit_card', 'completed', '2025-03-25 19:00:00'),
(11, 500.00, 'bank', 'completed', '2025-05-05 20:00:00'),
(12, 800.00, 'credit_card', 'completed', '2025-06-25 21:00:00'),
(13, 1600.00, 'paypal', 'completed', '2025-07-20 22:00:00'),
(14, 2200.00, 'bank', 'completed', '2025-08-05 23:00:00'),
(15, 900.00, 'credit_card', 'completed', '2025-09-15 10:30:00'),
-- Additional payments (second installments)
(1, 600.00, 'credit_card', 'completed', '2025-08-01 11:00:00'),
(3, 475.00, 'bank', 'completed', '2025-12-20 12:00:00'),
(4, 550.00, 'paypal', 'completed', '2026-01-05 13:00:00'),
(6, 675.00, 'credit_card', 'completed', '2026-04-10 14:00:00'),
(8, 1250.00, 'bank', 'completed', '2026-06-01 15:00:00'),
(9, 525.00, 'paypal', 'completed', '2025-08-20 16:00:00'),
(10, 625.00, 'credit_card', 'completed', '2025-09-25 17:00:00'),
(11, 250.00, 'bank', 'completed', '2025-11-05 18:00:00'),
(12, 400.00, 'credit_card', 'completed', '2025-12-25 19:00:00'),
(13, 800.00, 'paypal', 'completed', '2026-01-20 20:00:00'),
(15, 450.00, 'credit_card', 'completed', '2026-03-15 21:00:00'),
-- Additional partial payments
(2, 425.00, 'bank', 'completed', '2025-09-15 09:00:00'),
(7, 375.00, 'credit_card', 'completed', '2026-05-20 10:00:00'),
(5, 175.00, 'paypal', 'completed', '2026-02-15 11:00:00'),
(14, 1100.00, 'bank', 'completed', '2026-02-05 12:00:00');

-- 1.11 Billing Schedule (45 Records - 3 billing periods per policy)
INSERT INTO billing_schedule (policy_id, due_date, amount_due, status) VALUES
-- Policy 1
(1, '2025-02-01', 1200.00, 'paid'),
(1, '2025-08-01', 600.00, 'paid'),
(1, '2026-02-01', 600.00, 'due'),
-- Policy 2
(2, '2025-03-15', 425.00, 'paid'),
(2, '2025-09-15', 425.00, 'paid'),
(2, '2026-03-15', 425.00, 'due'),
-- Policy 3
(3, '2025-06-20', 950.00, 'paid'),
(3, '2025-12-20', 475.00, 'paid'),
(3, '2026-06-20', 475.00, 'due'),
-- Policy 4
(4, '2025-07-05', 1100.00, 'paid'),
(4, '2026-01-05', 550.00, 'paid'),
(4, '2026-07-05', 550.00, 'due'),
-- Policy 5
(5, '2025-08-15', 350.00, 'paid'),
(5, '2026-02-15', 175.00, 'paid'),
(5, '2026-08-15', 175.00, 'due'),
-- Policy 6
(6, '2025-10-10', 675.00, 'paid'),
(6, '2026-04-10', 675.00, 'paid'),
(6, '2026-10-10', 675.00, 'due'),
-- Policy 7
(7, '2025-11-20', 375.00, 'paid'),
(7, '2026-05-20', 375.00, 'paid'),
(7, '2026-11-20', 375.00, 'due'),
-- Policy 8
(8, '2025-12-01', 2500.00, 'paid'),
(8, '2026-06-01', 1250.00, 'paid'),
(8, '2026-12-01', 1250.00, 'due'),
-- Policy 9
(9, '2025-02-20', 1050.00, 'paid'),
(9, '2025-08-20', 525.00, 'paid'),
(9, '2026-02-20', 525.00, 'due'),
-- Policy 10
(10, '2025-03-25', 625.00, 'paid'),
(10, '2025-09-25', 625.00, 'paid'),
(10, '2026-03-25', 625.00, 'due'),
-- Policy 11
(11, '2025-05-05', 500.00, 'paid'),
(11, '2025-11-05', 250.00, 'paid'),
(11, '2026-05-05', 250.00, 'due'),
-- Policy 12
(12, '2025-06-25', 800.00, 'paid'),
(12, '2025-12-25', 400.00, 'paid'),
(12, '2026-06-25', 400.00, 'due'),
-- Policy 13
(13, '2025-07-20', 1600.00, 'paid'),
(13, '2026-01-20', 800.00, 'paid'),
(13, '2026-07-20', 800.00, 'due'),
-- Policy 14
(14, '2025-08-05', 2200.00, 'paid'),
(14, '2026-02-05', 1100.00, 'paid'),
(14, '2026-08-05', 1100.00, 'overdue'),
-- Policy 15
(15, '2025-09-15', 900.00, 'paid'),
(15, '2026-03-15', 450.00, 'paid'),
(15, '2026-09-15', 450.00, 'due');
 
-- 1.12 Claims (15 Records) - WITH claim_amount INCLUDED
INSERT INTO claim (policy_id, claim_number, incident_date, description, claim_amount, status) VALUES
(1, 20250001, '2025-03-10', 'Minor kitchen fire due to electrical fault.', 3500.00, 'paid'), -- ID 1
(2, 20250002, '2025-04-05', 'Rear-end collision, at-fault.', 6000.00, 'approved'), -- ID 2
(3, 20250003, '2025-07-20', 'Car stolen from underground parking lot.', 8500.00, 'in_review'), -- ID 3
(4, 20250004, '2025-09-01', 'Hail damage to roof.', 4200.00, 'rejected'), -- ID 4
(6, 20250005, '2025-11-15', 'Water pipe burst in basement.', 5500.00, 'submitted'), -- ID 5
(8, 20250006, '2026-01-05', 'Customer slip and fall on commercial property.', 15000.00, 'in_review'), -- ID 6
(9, 20250007, '2025-12-01', 'Wind damage to fence and shed.', 2200.00, 'approved'), -- ID 7
(10, 20250008, '2025-05-01', 'Hit and run, minor damage to front fender.', 1300.00, 'paid'), -- ID 8
(12, 20250009, '2025-10-10', 'Major car accident, total loss.', 18000.00, 'submitted'), -- ID 9
(13, 20250010, '2025-08-25', 'Tree fell on house during storm.', 10000.00, 'paid'), -- ID 10
(1, 20250011, '2025-06-15', 'Theft of jewelry from home.', 7500.00, 'in_review'), -- ID 11
(3, 20250012, '2025-09-20', 'Windshield cracked by flying debris.', 650.00, 'approved'), -- ID 12
(4, 20250013, '2025-10-05', 'Basement flooding due to sewer backup.', 12000.00, 'submitted'), -- ID 13
(9, 20250014, '2025-11-10', 'Smoke damage from neighbor fire.', 8000.00, 'in_review'), -- ID 14
(13, 20250015, '2025-12-20', 'Ice dam causing roof leak.', 4500.00, 'approved'); -- ID 15

-- 1.13 Claim Documents (15 Records - 1 per claim)
INSERT INTO claim_document (claim_id, file_name, file_url) VALUES
(1, 'Fire_Report.pdf', 'https://storage.example.com/fire-report-1.pdf'),
(2, 'Police_Report_0405.pdf', 'https://storage.example.com/police-report-2.pdf'),
(3, 'Theft_Filing.jpg', 'https://storage.example.com/theft-filing-3.jpg'),
(4, 'Roof_Inspection.pdf', 'https://storage.example.com/roof-inspection-4.pdf'),
(5, 'Plumber_Invoice.pdf', 'https://storage.example.com/plumber-invoice-5.pdf'),
(6, 'Incident_Report.docx', 'https://storage.example.com/incident-report-6.docx'),
(7, 'Contractor_Estimate.pdf', 'https://storage.example.com/estimate-7.pdf'),
(8, 'Body_Shop_Quote.pdf', 'https://storage.example.com/quote-8.pdf'),
(9, 'Total_Loss_Appraisal.pdf', 'https://storage.example.com/appraisal-9.pdf'),
(10, 'Arborist_Report.pdf', 'https://storage.example.com/arborist-report-10.pdf'),
(11, 'Police_Report_Jewelry.pdf', 'https://storage.example.com/police-report-11.pdf'),
(12, 'Windshield_Photos.jpg', 'https://storage.example.com/windshield-12.jpg'),
(13, 'Water_Mitigation_Invoice.pdf', 'https://storage.example.com/water-invoice-13.pdf'),
(14, 'Fire_Department_Report.pdf', 'https://storage.example.com/fire-dept-14.pdf'),
(15, 'Roofing_Estimate.pdf', 'https://storage.example.com/roofing-15.pdf');

-- 1.14 Claim Payments (5 Records - only for PAID claims)
INSERT INTO claim_payment (claim_id, amount, approved_by, paid_at) VALUES
(1, 3500.00, 'Adjuster A', '2025-03-25 10:00:00'),
(8, 1300.00, 'Adjuster B', '2025-05-15 13:00:00'),
(10, 10000.00, 'Adjuster C', '2025-09-10 14:00:00');

-- 1.15 Audit Log (20 Records - including JSON entries to be updated later)
INSERT INTO audit_log (user_id, action, entity_type, entity_id, details) VALUES
(1, 'Login', 'user_account', 1, '{"ip_address": "192.168.1.100", "status": "success"}'), -- ID 1 (JSON to be updated)
(2, 'View Policy', 'policy', 2, '{"policy_number": "100002", "timestamp": "2025-11-20 15:35:00"}'),
(3, 'Quote Created', 'quote', 3, '{"product": "HomeShield"}'),
(5, 'Update Address', 'customer', 5, '{"old_city": "Montreal", "new_city": "Quebec"}'), -- ID 4 (JSON to be updated)
(6, 'Claim Submitted', 'claim', 4, '{"incident_type": "Hail", "date": "2025-09-01"}'),
(11, 'Policy Bound', 'policy', 8, '{"premium": 2500.00}'),
(15, 'Make Payment', 'payment', 11, '{"amount": 250.00, "method": "Credit Card"}'),
(1, 'Logout', 'user_account', 1, '{"ip_address": "192.168.1.100"}'),
(13, 'View Billing', 'billing_schedule', 10, '{"due_date": "2026-03-10"}'),
(17, 'Claim Status Check', 'claim', 1, '{"claim_number": 20250001}'),
(2, 'Update Email', 'customer', 2, '{"old_email": "olivia.jones@example.com", "new_email": "olivia.jones@newdomain.com"}'),
(7, 'Password Changed', 'user_account', 7, '{"timestamp": "2025-11-29 15:00:00"}'),
(9, 'Policy Cancelled', 'policy', 14, '{"reason": "Customer request", "effective_date": "2025-08-05"}'),
(12, 'Quote Approved', 'quote', 12, '{"approved_premium": 1050.00}'),
(16, 'Document Uploaded', 'claim_document', 12, '{"file_name": "Windshield_Photos.jpg"}'),
(18, 'Coverage Updated', 'policy_coverage', 5, '{"old_limit": 10000.00, "new_limit": 15000.00}'),
(19, 'Payment Failed', 'payment', 7, '{"reason": "Insufficient funds"}'),
(21, 'Billing Overdue', 'billing_schedule', 42, '{"overdue_amount": 1100.00}'),
(23, 'New Quote Requested', 'quote', 24, '{"product": "TravelSure"}'),
(25, 'Account Created', 'user_account', 25, '{"signup_method": "Online Portal"}');


-- 2. UPDATE OPERATIONS (Demonstrating Various Update Types)

-- 2.1 Standard UPDATE: Change policy status from pending_payment to active
UPDATE policy
SET status = 'active', premium = 850.00
WHERE policy_id = 2;

-- 2.2 UPDATE with Calculation: Apply a 5% discount to all AutoGuard policies
UPDATE policy p
JOIN quote q ON p.quote_id = q.quote_id
SET p.premium = p.premium * 0.95
WHERE q.product_id = 2 AND p.status = 'active';

-- 2.3 UPDATE with JOIN: Update claim document filename to reflect new version
UPDATE claim_document
SET file_name = 'Plumber_Invoice_v2.pdf', 
    uploaded_at = NOW()
WHERE document_id = 5;

-- 2.4 UPDATE to JSON Field (Using JSON_SET): Add location and device info to audit log
UPDATE audit_log
SET 
    details = JSON_SET(
        details, 
        '$.location', 'Toronto, ON', 
        '$.device', 'Mobile',
        '$.browser', 'Chrome'
    ),
    action = 'Login - Enhanced Details'
WHERE log_id = 1;

-- 2.5 UPDATE to JSON Field (Using JSON_INSERT): Add new field to audit log if it doesn't exist
UPDATE audit_log
SET 
    details = JSON_INSERT(
        details,
        '$.notification_sent', true,
        '$.notification_type', 'email'
    )
WHERE log_id = 4;

-- 2.6 UPDATE to JSON Field (Using JSON_REMOVE): Remove a field from JSON
UPDATE audit_log
SET 
    details = JSON_REMOVE(details, '$.timestamp')
WHERE log_id = 2;

-- 2.7 UPDATE to XML/TEXT Field: Update RatingFactor in policy_data
UPDATE policy
SET 
    policy_data = REPLACE(
        policy_data, 
        '<RatingFactor>1.0</RatingFactor>', 
        '<RatingFactor>1.1</RatingFactor>'
    )
WHERE policy_id = 1;

-- 2.8 UPDATE to XML/TEXT Field: Update Deductible amount
UPDATE policy
SET 
    policy_data = REPLACE(
        policy_data, 
        '<Deductible>500</Deductible>', 
        '<Deductible>750</Deductible>'
    )
WHERE policy_id = 3;

-- 2.9 UPDATE to XML/TEXT Field: Change RiskState from ON to QC
UPDATE policy
SET 
    policy_data = REPLACE(
        policy_data, 
        '<RiskState>ON</RiskState>', 
        '<RiskState>QC</RiskState>'
    )
WHERE policy_id = 5;

-- 2.10 UPDATE with Subquery: Update all overdue billing schedules
UPDATE billing_schedule
SET status = 'overdue'
WHERE due_date < CURDATE() 
  AND status = 'due';

-- 2.11 UPDATE Multiple Columns: Update customer contact information
UPDATE customer
SET 
    email = 'emma.davis.new@example.com',
    phone = '613-555-9999',
    updated_at = NOW()
WHERE customer_id = 4;

-- 2.12 UPDATE with CASE: Adjust premiums based on claim history
UPDATE policy p
SET p.premium = CASE 
    WHEN (SELECT COUNT(*) FROM claim c WHERE c.policy_id = p.policy_id) > 2 THEN p.premium * 1.15
    WHEN (SELECT COUNT(*) FROM claim c WHERE c.policy_id = p.policy_id) = 1 THEN p.premium * 1.05
    ELSE p.premium
END
WHERE p.status = 'active';


-- 3. DELETE OPERATIONS (Demonstrating Various Delete Types)

-- 3.1 Simple DELETE: Remove a rejected quote and its answers
DELETE FROM quote_answer
WHERE quote_id = 4;

DELETE FROM quote
WHERE quote_id = 4;

-- 3.2 DELETE with Subquery: Remove expired quotes older than 6 months
DELETE FROM quote
WHERE status = 'expired' 
  AND expires_at < DATE_SUB(CURDATE(), INTERVAL 6 MONTH);

-- 3.3 DELETE with JOIN: Remove claim documents for rejected claims
DELETE cd 
FROM claim_document cd
JOIN claim c ON cd.claim_id = c.claim_id
WHERE c.status = 'rejected';

-- 3.4 DELETE with Foreign Key CASCADE: Deleting customer cascades to related records
-- This will delete customer 14 and cascade to user_account, address, quotes, policies, etc.
DELETE FROM customer
WHERE customer_id = 14;

-- 3.5 DELETE from multiple related tables: Clean up cancelled policy data
DELETE pc 
FROM policy_coverage pc
JOIN policy p ON pc.policy_id = p.policy_id
WHERE p.status = 'cancelled';

DELETE bs 
FROM billing_schedule bs
JOIN policy p ON bs.policy_id = p.policy_id
WHERE p.status = 'cancelled' AND bs.status = 'due';

-- 3.6 DELETE old audit logs (keeping last 90 days)
DELETE FROM audit_log
WHERE timestamp < DATE_SUB(CURDATE(), INTERVAL 90 DAY)
  AND action NOT IN ('CLAIM_PAID', 'Policy Bound');

-- Re-enable foreign key checks
SET FOREIGN_KEY_CHECKS = 1;
SET SQL_SAFE_UPDATES = 1;


-- 4. VERIFICATION QUERIES (To verify operations)

-- Count total records in each table
SELECT 'product' AS table_name, COUNT(*) AS record_count FROM product
UNION ALL
SELECT 'coverage', COUNT(*) FROM coverage
UNION ALL
SELECT 'customer', COUNT(*) FROM customer
UNION ALL
SELECT 'address', COUNT(*) FROM address
UNION ALL
SELECT 'user_account', COUNT(*) FROM user_account
UNION ALL
SELECT 'quote', COUNT(*) FROM quote
UNION ALL
SELECT 'quote_answer', COUNT(*) FROM quote_answer
UNION ALL
SELECT 'policy', COUNT(*) FROM policy
UNION ALL
SELECT 'policy_coverage', COUNT(*) FROM policy_coverage
UNION ALL
SELECT 'payment', COUNT(*) FROM payment
UNION ALL
SELECT 'billing_schedule', COUNT(*) FROM billing_schedule
UNION ALL
SELECT 'claim', COUNT(*) FROM claim
UNION ALL
SELECT 'claim_document', COUNT(*) FROM claim_document
UNION ALL
SELECT 'claim_payment', COUNT(*) FROM claim_payment
UNION ALL
SELECT 'audit_log', COUNT(*) FROM audit_log;

-- Verify JSON updates
SELECT log_id, action, JSON_EXTRACT(details, '$.location') AS location, 
       JSON_EXTRACT(details, '$.device') AS device
FROM audit_log 
WHERE log_id = 1;

-- Verify XML updates
SELECT policy_id, policy_number, 
       SUBSTRING_INDEX(SUBSTRING_INDEX(policy_data, '<RatingFactor>', -1), '</RatingFactor>', 1) AS rating_factor
FROM policy 
WHERE policy_id IN (1, 3, 5);
