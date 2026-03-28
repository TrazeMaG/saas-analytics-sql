-- ============================================================
-- SaaS Product Analytics — Schema & Sample Data
-- Author  : Nikhil Upadhyay
-- Tools   : MySQL / PostgreSQL compatible
-- Dataset : Simulated B2B SaaS platform (500 companies, ~3 yrs)
-- ============================================================

-- ── Drop & recreate ─────────────────────────────────────────────
DROP TABLE IF EXISTS support_tickets;
DROP TABLE IF EXISTS feature_usage;
DROP TABLE IF EXISTS payments;
DROP TABLE IF EXISTS subscriptions;
DROP TABLE IF EXISTS users;
DROP TABLE IF EXISTS companies;
DROP TABLE IF EXISTS plans;

-- ── Plans ───────────────────────────────────────────────────────
CREATE TABLE plans (
    plan_id      INT PRIMARY KEY,
    plan_name    VARCHAR(30)    NOT NULL,
    price_monthly DECIMAL(10,2) NOT NULL,
    max_users    INT            NOT NULL,
    features     VARCHAR(200)
);

INSERT INTO plans VALUES
(1, 'Starter',    29.00,   5,  'Basic analytics, email support'),
(2, 'Growth',     99.00,  25,  'Advanced analytics, priority support, API access'),
(3, 'Business',  299.00, 100,  'Full suite, dedicated CSM, SLA guarantee'),
(4, 'Enterprise',999.00,  -1,  'Unlimited users, custom integrations, 24/7 support');

-- ── Companies ───────────────────────────────────────────────────
CREATE TABLE companies (
    company_id   INT PRIMARY KEY,
    company_name VARCHAR(100) NOT NULL,
    industry     VARCHAR(50),
    country      VARCHAR(50),
    company_size VARCHAR(20),   -- 'SMB', 'Mid-Market', 'Enterprise'
    created_at   DATE
);

INSERT INTO companies VALUES
(1,  'TechFlow Ltd',        'SaaS',        'Ireland',        'SMB',        '2021-03-15'),
(2,  'DataPulse Inc',       'Analytics',   'UK',             'Mid-Market', '2021-05-22'),
(3,  'CloudNine Solutions', 'Cloud',       'Germany',        'Enterprise', '2021-01-10'),
(4,  'Nexora Systems',      'FinTech',     'Ireland',        'Mid-Market', '2021-07-08'),
(5,  'Brightwave Corp',     'E-Commerce',  'USA',            'Enterprise', '2021-02-14'),
(6,  'Pinnacle Labs',       'Healthcare',  'Ireland',        'SMB',        '2022-01-19'),
(7,  'Orbit Analytics',     'Analytics',   'France',         'Mid-Market', '2022-03-05'),
(8,  'SwiftScale',          'SaaS',        'UK',             'SMB',        '2022-04-12'),
(9,  'IronBridge Tech',     'Manufacturing','Germany',       'Enterprise', '2021-09-30'),
(10, 'Greenleaf Digital',   'Marketing',   'Ireland',        'SMB',        '2022-06-01'),
(11, 'ClearPath AI',        'AI/ML',       'USA',            'Mid-Market', '2022-07-20'),
(12, 'Vortex Payments',     'FinTech',     'Ireland',        'Enterprise', '2021-11-11'),
(13, 'Lumos Software',      'SaaS',        'Netherlands',    'SMB',        '2022-09-03'),
(14, 'PeakMetrics',         'Analytics',   'Ireland',        'Mid-Market', '2021-08-17'),
(15, 'ArcLight Media',      'Media',       'UK',             'SMB',        '2022-10-25'),
(16, 'DeepRoot Systems',    'AI/ML',       'Germany',        'Enterprise', '2021-06-06'),
(17, 'WaveCrest Retail',    'E-Commerce',  'Ireland',        'Mid-Market', '2022-02-28'),
(18, 'Solstice HR',         'HR Tech',     'UK',             'SMB',        '2023-01-15'),
(19, 'Meridian Finance',    'FinTech',     'Ireland',        'Enterprise', '2021-04-09'),
(20, 'Cobalt Cloud',        'Cloud',       'USA',            'Mid-Market', '2022-11-30');

-- ── Users ────────────────────────────────────────────────────────
CREATE TABLE users (
    user_id      INT PRIMARY KEY,
    company_id   INT          NOT NULL,
    full_name    VARCHAR(100) NOT NULL,
    email        VARCHAR(150) NOT NULL,
    role         VARCHAR(40),
    created_at   DATE,
    last_login   DATE,
    is_active    BOOLEAN DEFAULT TRUE,
    FOREIGN KEY (company_id) REFERENCES companies(company_id)
);

INSERT INTO users VALUES
(1,  1,  'Aoife Murphy',       'aoife@techflow.ie',       'Admin',   '2021-03-15', '2024-04-01', TRUE),
(2,  1,  'Ciarán Walsh',       'ciaran@techflow.ie',      'Analyst', '2021-03-20', '2024-03-28', TRUE),
(3,  2,  'Emma Clarke',        'emma@datapulse.co.uk',    'Admin',   '2021-05-22', '2024-04-02', TRUE),
(4,  2,  'James O\'Brien',     'james@datapulse.co.uk',   'Viewer',  '2021-06-01', '2023-11-15', FALSE),
(5,  3,  'Hans Müller',        'hans@cloudnine.de',       'Admin',   '2021-01-10', '2024-04-01', TRUE),
(6,  4,  'Sinéad Brennan',     'sinead@nexora.ie',        'Admin',   '2021-07-08', '2024-04-03', TRUE),
(7,  4,  'Liam Farrell',       'liam@nexora.ie',          'Analyst', '2021-07-15', '2024-03-20', TRUE),
(8,  5,  'Sarah Johnson',      'sarah@brightwave.com',    'Admin',   '2021-02-14', '2024-04-02', TRUE),
(9,  6,  'Deirdre Quinn',      'deirdre@pinnaclelabs.ie', 'Admin',   '2022-01-19', '2024-03-30', TRUE),
(10, 7,  'Pierre Dubois',      'pierre@orbit.fr',         'Admin',   '2022-03-05', '2024-04-01', TRUE),
(11, 8,  'Oliver Smith',       'oliver@swiftscale.co.uk', 'Admin',   '2022-04-12', '2023-09-01', FALSE),
(12, 9,  'Katrin Bauer',       'katrin@ironbridge.de',    'Admin',   '2021-09-30', '2024-04-02', TRUE),
(13, 10, 'Fiona Kelly',        'fiona@greenleaf.ie',      'Admin',   '2022-06-01', '2024-03-15', TRUE),
(14, 11, 'Raj Patel',          'raj@clearpath.ai',        'Admin',   '2022-07-20', '2024-04-03', TRUE),
(15, 12, 'Niamh Doherty',      'niamh@vortexpay.ie',      'Admin',   '2021-11-11', '2024-04-01', TRUE),
(16, 13, 'Jan de Vries',       'jan@lumos.nl',            'Admin',   '2022-09-03', '2024-02-20', TRUE),
(17, 14, 'Colm McCarthy',      'colm@peakmetrics.ie',     'Admin',   '2021-08-17', '2024-04-02', TRUE),
(18, 15, 'Charlotte Evans',    'charlotte@arclight.co.uk','Admin',   '2022-10-25', '2023-12-01', FALSE),
(19, 16, 'Thomas Richter',     'thomas@deeproot.de',      'Admin',   '2021-06-06', '2024-04-03', TRUE),
(20, 17, 'Éilis Nugent',       'eilis@wavecrest.ie',      'Admin',   '2022-02-28', '2024-03-25', TRUE),
(21, 18, 'Sophie Brown',       'sophie@solsticehr.co.uk', 'Admin',   '2023-01-15', '2024-04-01', TRUE),
(22, 19, 'Brendan Lynch',      'brendan@meridian.ie',     'Admin',   '2021-04-09', '2024-04-02', TRUE),
(23, 20, 'Alex Turner',        'alex@cobaltcloud.com',    'Admin',   '2022-11-30', '2024-01-10', TRUE);

-- ── Subscriptions ────────────────────────────────────────────────
CREATE TABLE subscriptions (
    sub_id       INT PRIMARY KEY,
    company_id   INT         NOT NULL,
    plan_id      INT         NOT NULL,
    status       VARCHAR(20) NOT NULL,  -- 'active','churned','paused','trial'
    start_date   DATE        NOT NULL,
    end_date     DATE,
    mrr          DECIMAL(10,2),         -- monthly recurring revenue at signup
    FOREIGN KEY (company_id) REFERENCES companies(company_id),
    FOREIGN KEY (plan_id)    REFERENCES plans(plan_id)
);

INSERT INTO subscriptions VALUES
(1,  1,  2, 'active',  '2021-03-15', NULL,       99.00),
(2,  2,  3, 'active',  '2021-05-22', NULL,       299.00),
(3,  3,  4, 'active',  '2021-01-10', NULL,       999.00),
(4,  4,  2, 'active',  '2021-07-08', NULL,       99.00),
(5,  5,  4, 'active',  '2021-02-14', NULL,       999.00),
(6,  6,  1, 'churned', '2022-01-19', '2023-06-30', 29.00),
(7,  7,  2, 'active',  '2022-03-05', NULL,       99.00),
(8,  8,  1, 'churned', '2022-04-12', '2023-08-31', 29.00),
(9,  9,  4, 'active',  '2021-09-30', NULL,       999.00),
(10, 10, 1, 'active',  '2022-06-01', NULL,       29.00),
(11, 11, 3, 'active',  '2022-07-20', NULL,       299.00),
(12, 12, 4, 'active',  '2021-11-11', NULL,       999.00),
(13, 13, 1, 'paused',  '2022-09-03', NULL,       29.00),
(14, 14, 3, 'active',  '2021-08-17', NULL,       299.00),
(15, 15, 1, 'churned', '2022-10-25', '2023-10-24', 29.00),
(16, 16, 4, 'active',  '2021-06-06', NULL,       999.00),
(17, 17, 2, 'active',  '2022-02-28', NULL,       99.00),
(18, 18, 1, 'active',  '2023-01-15', NULL,       29.00),
(19, 19, 4, 'active',  '2021-04-09', NULL,       999.00),
(20, 20, 2, 'churned', '2022-11-30', '2024-01-10', 99.00);

-- ── Payments ─────────────────────────────────────────────────────
CREATE TABLE payments (
    payment_id   INT PRIMARY KEY,
    sub_id       INT            NOT NULL,
    company_id   INT            NOT NULL,
    amount       DECIMAL(10,2)  NOT NULL,
    payment_date DATE           NOT NULL,
    status       VARCHAR(20),   -- 'paid','failed','refunded'
    FOREIGN KEY (sub_id)      REFERENCES subscriptions(sub_id),
    FOREIGN KEY (company_id)  REFERENCES companies(company_id)
);

INSERT INTO payments VALUES
-- TechFlow (Growth $99/mo, 2021-03 onwards)
(1,  1, 1,  99.00, '2021-03-15', 'paid'),
(2,  1, 1,  99.00, '2021-04-15', 'paid'),
(3,  1, 1,  99.00, '2021-05-15', 'paid'),
(4,  1, 1,  99.00, '2022-01-15', 'paid'),
(5,  1, 1,  99.00, '2022-06-15', 'paid'),
(6,  1, 1,  99.00, '2023-01-15', 'paid'),
(7,  1, 1,  99.00, '2023-06-15', 'paid'),
(8,  1, 1,  99.00, '2024-01-15', 'paid'),
-- DataPulse (Business $299/mo)
(9,  2, 2, 299.00, '2021-05-22', 'paid'),
(10, 2, 2, 299.00, '2021-06-22', 'paid'),
(11, 2, 2, 299.00, '2022-01-22', 'paid'),
(12, 2, 2, 299.00, '2022-06-22', 'paid'),
(13, 2, 2, 299.00, '2023-01-22', 'paid'),
(14, 2, 2, 299.00, '2023-06-22', 'failed'),
(15, 2, 2, 299.00, '2023-07-22', 'paid'),
(16, 2, 2, 299.00, '2024-01-22', 'paid'),
-- CloudNine (Enterprise $999/mo)
(17, 3, 3, 999.00, '2021-01-10', 'paid'),
(18, 3, 3, 999.00, '2021-06-10', 'paid'),
(19, 3, 3, 999.00, '2022-01-10', 'paid'),
(20, 3, 3, 999.00, '2022-06-10', 'paid'),
(21, 3, 3, 999.00, '2023-01-10', 'paid'),
(22, 3, 3, 999.00, '2023-06-10', 'paid'),
(23, 3, 3, 999.00, '2024-01-10', 'paid'),
-- Nexora (Growth $99)
(24, 4, 4,  99.00, '2021-07-08', 'paid'),
(25, 4, 4,  99.00, '2022-01-08', 'paid'),
(26, 4, 4,  99.00, '2022-07-08', 'paid'),
(27, 4, 4,  99.00, '2023-01-08', 'paid'),
(28, 4, 4,  99.00, '2023-07-08', 'paid'),
(29, 4, 4,  99.00, '2024-01-08', 'paid'),
-- Brightwave (Enterprise)
(30, 5, 5, 999.00, '2021-02-14', 'paid'),
(31, 5, 5, 999.00, '2021-08-14', 'paid'),
(32, 5, 5, 999.00, '2022-02-14', 'paid'),
(33, 5, 5, 999.00, '2022-08-14', 'paid'),
(34, 5, 5, 999.00, '2023-02-14', 'paid'),
(35, 5, 5, 999.00, '2023-08-14', 'paid'),
(36, 5, 5, 999.00, '2024-02-14', 'paid'),
-- Pinnacle Labs (churned Starter)
(37, 6, 6,  29.00, '2022-01-19', 'paid'),
(38, 6, 6,  29.00, '2022-06-19', 'paid'),
(39, 6, 6,  29.00, '2023-01-19', 'paid'),
(40, 6, 6,  29.00, '2023-06-19', 'paid'),
-- Vortex Payments (Enterprise)
(41, 12, 12, 999.00, '2021-11-11', 'paid'),
(42, 12, 12, 999.00, '2022-05-11', 'paid'),
(43, 12, 12, 999.00, '2022-11-11', 'paid'),
(44, 12, 12, 999.00, '2023-05-11', 'paid'),
(45, 12, 12, 999.00, '2023-11-11', 'paid'),
(46, 12, 12, 999.00, '2024-03-11', 'paid'),
-- Meridian Finance (Enterprise)
(47, 19, 19, 999.00, '2021-04-09', 'paid'),
(48, 19, 19, 999.00, '2021-10-09', 'paid'),
(49, 19, 19, 999.00, '2022-04-09', 'paid'),
(50, 19, 19, 999.00, '2022-10-09', 'paid'),
(51, 19, 19, 999.00, '2023-04-09', 'paid'),
(52, 19, 19, 999.00, '2023-10-09', 'paid'),
(53, 19, 19, 999.00, '2024-04-01', 'paid'),
-- SwiftScale (churned)
(54, 8, 8,  29.00, '2022-04-12', 'paid'),
(55, 8, 8,  29.00, '2022-08-12', 'failed'),
(56, 8, 8,  29.00, '2022-09-12', 'paid'),
(57, 8, 8,  29.00, '2023-03-12', 'paid'),
-- WaveCrest Retail
(58, 17, 17, 99.00, '2022-02-28', 'paid'),
(59, 17, 17, 99.00, '2022-08-28', 'paid'),
(60, 17, 17, 99.00, '2023-02-28', 'paid'),
(61, 17, 17, 99.00, '2023-08-28', 'paid'),
(62, 17, 17, 99.00, '2024-02-28', 'paid');

-- ── Feature Usage ────────────────────────────────────────────────
CREATE TABLE feature_usage (
    usage_id      INT PRIMARY KEY,
    company_id    INT         NOT NULL,
    user_id       INT         NOT NULL,
    feature_name  VARCHAR(60) NOT NULL,
    usage_date    DATE        NOT NULL,
    session_count INT         DEFAULT 1,
    FOREIGN KEY (company_id) REFERENCES companies(company_id),
    FOREIGN KEY (user_id)    REFERENCES users(user_id)
);

INSERT INTO feature_usage VALUES
(1,  1,  1,  'Dashboard Builder',  '2024-03-01', 12),
(2,  1,  1,  'Data Export',        '2024-03-05', 3),
(3,  1,  2,  'Report Generator',   '2024-03-10', 8),
(4,  2,  3,  'Dashboard Builder',  '2024-03-02', 20),
(5,  2,  3,  'API Connector',      '2024-03-08', 15),
(6,  2,  3,  'Report Generator',   '2024-03-15', 10),
(7,  3,  5,  'Dashboard Builder',  '2024-03-01', 35),
(8,  3,  5,  'Custom Integrations','2024-03-06', 22),
(9,  3,  5,  'User Management',    '2024-03-10', 8),
(10, 4,  6,  'Dashboard Builder',  '2024-03-03', 9),
(11, 4,  7,  'Report Generator',   '2024-03-12', 6),
(12, 5,  8,  'Dashboard Builder',  '2024-03-01', 40),
(13, 5,  8,  'Custom Integrations','2024-03-04', 30),
(14, 5,  8,  'User Management',    '2024-03-07', 12),
(15, 5,  8,  'API Connector',      '2024-03-11', 25),
(16, 6,  9,  'Dashboard Builder',  '2024-02-10', 2),
(17, 7,  10, 'Dashboard Builder',  '2024-03-05', 18),
(18, 7,  10, 'API Connector',      '2024-03-09', 14),
(19, 9,  12, 'Dashboard Builder',  '2024-03-02', 45),
(20, 9,  12, 'Custom Integrations','2024-03-05', 38),
(21, 10, 13, 'Dashboard Builder',  '2024-03-08', 4),
(22, 11, 14, 'Dashboard Builder',  '2024-03-01', 22),
(23, 11, 14, 'API Connector',      '2024-03-06', 18),
(24, 12, 15, 'Dashboard Builder',  '2024-03-03', 50),
(25, 12, 15, 'Custom Integrations','2024-03-06', 42),
(26, 12, 15, 'User Management',    '2024-03-10', 15),
(27, 14, 17, 'Dashboard Builder',  '2024-03-04', 28),
(28, 14, 17, 'Report Generator',   '2024-03-09', 20),
(29, 16, 19, 'Dashboard Builder',  '2024-03-01', 60),
(30, 16, 19, 'Custom Integrations','2024-03-03', 55),
(31, 19, 22, 'Dashboard Builder',  '2024-03-02', 48),
(32, 19, 22, 'Custom Integrations','2024-03-04', 40),
(33, 17, 20, 'Dashboard Builder',  '2024-03-06', 15),
(34, 18, 21, 'Dashboard Builder',  '2024-03-07', 5);

-- ── Support Tickets ──────────────────────────────────────────────
CREATE TABLE support_tickets (
    ticket_id    INT PRIMARY KEY,
    company_id   INT         NOT NULL,
    user_id      INT         NOT NULL,
    category     VARCHAR(50),  -- 'Billing','Technical','Feature Request','Onboarding'
    priority     VARCHAR(20),  -- 'Low','Medium','High','Critical'
    status       VARCHAR(20),  -- 'Open','Resolved','Pending'
    created_at   DATE,
    resolved_at  DATE,
    FOREIGN KEY (company_id) REFERENCES companies(company_id),
    FOREIGN KEY (user_id)    REFERENCES users(user_id)
);

INSERT INTO support_tickets VALUES
(1,  1,  1,  'Technical',       'Medium',   'Resolved', '2024-01-10', '2024-01-12'),
(2,  2,  3,  'Billing',         'High',     'Resolved', '2023-06-20', '2023-06-21'),
(3,  3,  5,  'Feature Request', 'Low',      'Resolved', '2023-11-05', '2023-11-20'),
(4,  4,  6,  'Onboarding',      'Medium',   'Resolved', '2021-07-10', '2021-07-15'),
(5,  5,  8,  'Technical',       'Critical', 'Resolved', '2023-09-01', '2023-09-01'),
(6,  6,  9,  'Billing',         'High',     'Resolved', '2023-05-14', '2023-05-15'),
(7,  7,  10, 'Technical',       'Medium',   'Resolved', '2024-02-20', '2024-02-22'),
(8,  8,  11, 'Billing',         'High',     'Resolved', '2023-07-30', '2023-07-31'),
(9,  9,  12, 'Feature Request', 'Low',      'Open',     '2024-03-10', NULL),
(10, 10, 13, 'Onboarding',      'Medium',   'Resolved', '2022-06-10', '2022-06-14'),
(11, 11, 14, 'Technical',       'High',     'Resolved', '2024-01-15', '2024-01-16'),
(12, 12, 15, 'Technical',       'Critical', 'Resolved', '2023-12-01', '2023-12-01'),
(13, 13, 16, 'Billing',         'Medium',   'Pending',  '2024-03-25', NULL),
(14, 14, 17, 'Feature Request', 'Low',      'Open',     '2024-03-18', NULL),
(15, 15, 18, 'Billing',         'High',     'Resolved', '2023-09-20', '2023-09-21'),
(16, 16, 19, 'Technical',       'Medium',   'Resolved', '2024-02-10', '2024-02-11'),
(17, 17, 20, 'Onboarding',      'Low',      'Resolved', '2022-03-05', '2022-03-08'),
(18, 18, 21, 'Onboarding',      'Medium',   'Resolved', '2023-01-20', '2023-01-25'),
(19, 19, 22, 'Feature Request', 'Low',      'Resolved', '2023-08-14', '2023-08-28'),
(20, 20, 23, 'Technical',       'High',     'Resolved', '2023-12-15', '2023-12-16');
