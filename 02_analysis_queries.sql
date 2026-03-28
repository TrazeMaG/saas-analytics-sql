-- ============================================================
-- SaaS Product Analytics — Analysis Queries
-- Author  : Nikhil Upadhyay | Business Analyst
-- Skills  : JOINs, Aggregations, CTEs, Window Functions,
--           Subqueries, CASE, Date functions
-- ============================================================

-- ════════════════════════════════════════════════════════════
-- SECTION 1: REVENUE ANALYSIS
-- ════════════════════════════════════════════════════════════

-- ── Q1. Total Monthly Recurring Revenue (MRR) by Plan ────────
-- Business question: Which plan tier drives the most revenue?

SELECT
    p.plan_name,
    COUNT(s.sub_id)                         AS active_subscriptions,
    SUM(s.mrr)                              AS total_mrr,
    ROUND(SUM(s.mrr) * 100.0 /
          SUM(SUM(s.mrr)) OVER (), 2)       AS mrr_share_pct
FROM subscriptions s
JOIN plans p ON s.plan_id = p.plan_id
WHERE s.status = 'active'
GROUP BY p.plan_name
ORDER BY total_mrr DESC;

-- ── Q2. Total Revenue Collected Per Company (Lifetime Value) ─
-- Business question: Who are our highest-value customers?

SELECT
    c.company_name,
    c.industry,
    p.plan_name,
    COUNT(pay.payment_id)                   AS total_payments,
    SUM(pay.amount)                         AS lifetime_value,
    ROUND(AVG(pay.amount), 2)              AS avg_payment
FROM payments pay
JOIN companies c  ON pay.company_id = c.company_id
JOIN subscriptions s ON pay.sub_id = s.sub_id
JOIN plans p      ON s.plan_id = p.plan_id
WHERE pay.status = 'paid'
GROUP BY c.company_name, c.industry, p.plan_name
ORDER BY lifetime_value DESC;

-- ── Q3. Monthly Revenue Trend (by calendar month) ────────────
-- Business question: Is our revenue growing month-over-month?

SELECT
    DATE_FORMAT(payment_date, '%Y-%m')      AS revenue_month,
    COUNT(payment_id)                       AS transactions,
    SUM(amount)                             AS monthly_revenue,
    ROUND(SUM(amount) - LAG(SUM(amount))
          OVER (ORDER BY DATE_FORMAT(payment_date, '%Y-%m')), 2)
                                            AS mom_change
FROM payments
WHERE status = 'paid'
GROUP BY DATE_FORMAT(payment_date, '%Y-%m')
ORDER BY revenue_month;

-- ── Q4. Failed Payment Rate by Plan ──────────────────────────
-- Business question: Which plan tier has the most payment failures?

SELECT
    p.plan_name,
    COUNT(pay.payment_id)                          AS total_payments,
    SUM(CASE WHEN pay.status = 'failed' THEN 1 ELSE 0 END)
                                                   AS failed_payments,
    ROUND(SUM(CASE WHEN pay.status = 'failed' THEN 1 ELSE 0 END) * 100.0
          / COUNT(pay.payment_id), 2)              AS failure_rate_pct
FROM payments pay
JOIN subscriptions s ON pay.sub_id = s.sub_id
JOIN plans p         ON s.plan_id = p.plan_id
GROUP BY p.plan_name
ORDER BY failure_rate_pct DESC;


-- ════════════════════════════════════════════════════════════
-- SECTION 2: CHURN ANALYSIS
-- ════════════════════════════════════════════════════════════

-- ── Q5. Churn Rate by Plan ───────────────────────────────────
-- Business question: Which plan has the highest churn risk?

SELECT
    p.plan_name,
    COUNT(s.sub_id)                                AS total_subs,
    SUM(CASE WHEN s.status = 'churned' THEN 1 ELSE 0 END)
                                                   AS churned,
    ROUND(SUM(CASE WHEN s.status = 'churned' THEN 1 ELSE 0 END) * 100.0
          / COUNT(s.sub_id), 2)                    AS churn_rate_pct
FROM subscriptions s
JOIN plans p ON s.plan_id = p.plan_id
GROUP BY p.plan_name
ORDER BY churn_rate_pct DESC;

-- ── Q6. Average Subscription Lifespan Before Churn ───────────
-- Business question: How long do customers stay before leaving?

SELECT
    p.plan_name,
    ROUND(AVG(DATEDIFF(s.end_date, s.start_date)), 0)
                                                   AS avg_days_before_churn,
    ROUND(AVG(DATEDIFF(s.end_date, s.start_date)) / 30, 1)
                                                   AS avg_months_before_churn
FROM subscriptions s
JOIN plans p ON s.plan_id = p.plan_id
WHERE s.status = 'churned'
  AND s.end_date IS NOT NULL
GROUP BY p.plan_name
ORDER BY avg_days_before_churn DESC;

-- ── Q7. Revenue Lost to Churn ────────────────────────────────
-- Business question: What is the monthly revenue impact of churn?

SELECT
    c.company_name,
    p.plan_name,
    s.start_date,
    s.end_date,
    s.mrr                                          AS monthly_revenue_lost,
    DATEDIFF(s.end_date, s.start_date)             AS days_active
FROM subscriptions s
JOIN companies c ON s.company_id = c.company_id
JOIN plans p     ON s.plan_id    = p.plan_id
WHERE s.status = 'churned'
ORDER BY s.mrr DESC;


-- ════════════════════════════════════════════════════════════
-- SECTION 3: CUSTOMER SEGMENTATION
-- ════════════════════════════════════════════════════════════

-- ── Q8. Customers Segmented by Health Score (CTE) ────────────
-- Business question: Which customers are at risk vs. thriving?
-- Uses CTE + CASE to classify each account

WITH customer_metrics AS (
    SELECT
        c.company_id,
        c.company_name,
        c.industry,
        p.plan_name,
        s.status                                   AS sub_status,
        COALESCE(SUM(pay.amount), 0)               AS total_paid,
        COUNT(DISTINCT fu.usage_id)                AS feature_sessions,
        COUNT(DISTINCT st.ticket_id)               AS support_tickets,
        u.last_login
    FROM companies c
    JOIN subscriptions s  ON c.company_id = s.company_id
    JOIN plans p          ON s.plan_id    = p.plan_id
    LEFT JOIN payments pay ON c.company_id = pay.company_id
                          AND pay.status   = 'paid'
    LEFT JOIN feature_usage fu ON c.company_id = fu.company_id
    LEFT JOIN support_tickets st ON c.company_id = st.company_id
    LEFT JOIN users u    ON c.company_id = u.company_id
                          AND u.role = 'Admin'
    GROUP BY c.company_id, c.company_name, c.industry,
             p.plan_name, s.status, u.last_login
)
SELECT
    company_name,
    industry,
    plan_name,
    total_paid,
    feature_sessions,
    support_tickets,
    last_login,
    CASE
        WHEN sub_status   = 'churned'                         THEN 'Churned'
        WHEN last_login   < DATE_SUB(CURDATE(), INTERVAL 60 DAY)
                                                              THEN 'At Risk'
        WHEN feature_sessions >= 10 AND total_paid > 500     THEN 'Champion'
        WHEN feature_sessions >= 5                           THEN 'Healthy'
        ELSE                                                       'Needs Attention'
    END                                            AS health_score
FROM customer_metrics
ORDER BY total_paid DESC;

-- ── Q9. Revenue & Accounts by Country ────────────────────────
-- Business question: Which markets generate the most value?

SELECT
    c.country,
    COUNT(DISTINCT c.company_id)                   AS total_companies,
    COUNT(DISTINCT s.sub_id)                       AS subscriptions,
    SUM(CASE WHEN s.status='active' THEN s.mrr ELSE 0 END)
                                                   AS active_mrr,
    ROUND(SUM(CASE WHEN s.status='active' THEN s.mrr ELSE 0 END) * 100.0
          / SUM(SUM(CASE WHEN s.status='active' THEN s.mrr ELSE 0 END)) OVER (), 2)
                                                   AS pct_of_total_mrr
FROM companies c
JOIN subscriptions s ON c.company_id = s.company_id
GROUP BY c.country
ORDER BY active_mrr DESC;

-- ── Q10. Plan Upgrade Path Analysis ──────────────────────────
-- Business question: How many customers are on each tier,
--                   and what's the upsell opportunity?

SELECT
    p.plan_name,
    p.price_monthly,
    COUNT(s.sub_id)                                AS current_customers,
    SUM(s.mrr)                                     AS current_mrr,
    -- potential MRR if everyone upgrades to next tier
    CASE p.plan_id
        WHEN 1 THEN (99.00 - 29.00) * COUNT(s.sub_id)
        WHEN 2 THEN (299.00 - 99.00) * COUNT(s.sub_id)
        WHEN 3 THEN (999.00 - 299.00) * COUNT(s.sub_id)
        WHEN 4 THEN 0
    END                                            AS upsell_opportunity_mrr
FROM subscriptions s
JOIN plans p ON s.plan_id = p.plan_id
WHERE s.status = 'active'
GROUP BY p.plan_name, p.price_monthly, p.plan_id
ORDER BY p.plan_id;


-- ════════════════════════════════════════════════════════════
-- SECTION 4: PRODUCT & FEATURE ANALYTICS
-- ════════════════════════════════════════════════════════════

-- ── Q11. Most Used Features (Product Adoption) ───────────────
-- Business question: Which features drive the most engagement?

SELECT
    feature_name,
    COUNT(DISTINCT company_id)                     AS companies_using,
    COUNT(DISTINCT user_id)                        AS unique_users,
    SUM(session_count)                             AS total_sessions,
    ROUND(AVG(session_count), 1)                  AS avg_sessions_per_user,
    DENSE_RANK() OVER (ORDER BY SUM(session_count) DESC)
                                                   AS popularity_rank
FROM feature_usage
GROUP BY feature_name
ORDER BY total_sessions DESC;

-- ── Q12. Feature Adoption by Plan Tier ───────────────────────
-- Business question: Are premium features being used by the right tier?

SELECT
    p.plan_name,
    fu.feature_name,
    COUNT(DISTINCT fu.company_id)                  AS companies_using,
    SUM(fu.session_count)                          AS total_sessions
FROM feature_usage fu
JOIN subscriptions s ON fu.company_id = s.company_id
JOIN plans p         ON s.plan_id = p.plan_id
WHERE s.status = 'active'
GROUP BY p.plan_name, fu.feature_name
ORDER BY p.plan_id, total_sessions DESC;

-- ── Q13. User Engagement — Active vs. Dormant ────────────────
-- Business question: Which users haven't logged in for 30+ days?

SELECT
    u.full_name,
    u.email,
    u.role,
    c.company_name,
    p.plan_name,
    u.last_login,
    DATEDIFF(CURDATE(), u.last_login)             AS days_since_login,
    CASE
        WHEN DATEDIFF(CURDATE(), u.last_login) <= 7   THEN 'Active (< 7 days)'
        WHEN DATEDIFF(CURDATE(), u.last_login) <= 30  THEN 'Recent (7-30 days)'
        WHEN DATEDIFF(CURDATE(), u.last_login) <= 90  THEN 'Dormant (30-90 days)'
        ELSE                                               'Inactive (90+ days)'
    END                                            AS engagement_tier
FROM users u
JOIN companies c     ON u.company_id = c.company_id
JOIN subscriptions s ON c.company_id = s.company_id
JOIN plans p         ON s.plan_id    = p.plan_id
WHERE u.is_active = TRUE
ORDER BY days_since_login DESC;


-- ════════════════════════════════════════════════════════════
-- SECTION 5: SUPPORT & SERVICE ANALYTICS
-- ════════════════════════════════════════════════════════════

-- ── Q14. Average Resolution Time by Priority ─────────────────
-- Business question: Are we meeting SLA targets?

SELECT
    priority,
    COUNT(ticket_id)                               AS total_tickets,
    SUM(CASE WHEN status = 'Resolved' THEN 1 ELSE 0 END)
                                                   AS resolved,
    ROUND(AVG(CASE WHEN status = 'Resolved'
              THEN DATEDIFF(resolved_at, created_at) END), 1)
                                                   AS avg_resolution_days,
    -- SLA targets: Critical=1d, High=2d, Medium=5d, Low=14d
    CASE priority
        WHEN 'Critical' THEN '1 day'
        WHEN 'High'     THEN '2 days'
        WHEN 'Medium'   THEN '5 days'
        WHEN 'Low'      THEN '14 days'
    END                                            AS sla_target
FROM support_tickets
GROUP BY priority
ORDER BY FIELD(priority, 'Critical','High','Medium','Low');

-- ── Q15. Support Ticket Volume by Company & Plan ─────────────
-- Business question: Do premium customers submit more tickets?

SELECT
    p.plan_name,
    c.company_name,
    COUNT(st.ticket_id)                            AS ticket_count,
    SUM(CASE WHEN st.category='Technical' THEN 1 ELSE 0 END)
                                                   AS technical,
    SUM(CASE WHEN st.category='Billing'   THEN 1 ELSE 0 END)
                                                   AS billing,
    SUM(CASE WHEN st.category='Feature Request' THEN 1 ELSE 0 END)
                                                   AS feature_requests,
    ROUND(COUNT(st.ticket_id) * 1.0 /
          NULLIF(DATEDIFF(CURDATE(), c.created_at) / 30, 0), 2)
                                                   AS tickets_per_month
FROM support_tickets st
JOIN companies c     ON st.company_id = c.company_id
JOIN subscriptions s ON c.company_id  = s.company_id
JOIN plans p         ON s.plan_id     = p.plan_id
GROUP BY p.plan_name, c.company_name
ORDER BY p.plan_id, ticket_count DESC;


-- ════════════════════════════════════════════════════════════
-- SECTION 6: ADVANCED — WINDOW FUNCTIONS & CTEs
-- ════════════════════════════════════════════════════════════

-- ── Q16. Rolling 6-Month Revenue with Running Total ──────────
-- Business question: What is our revenue trajectory?

WITH monthly_rev AS (
    SELECT
        DATE_FORMAT(payment_date, '%Y-%m')          AS rev_month,
        SUM(amount)                                 AS monthly_revenue
    FROM payments
    WHERE status = 'paid'
    GROUP BY DATE_FORMAT(payment_date, '%Y-%m')
)
SELECT
    rev_month,
    monthly_revenue,
    ROUND(AVG(monthly_revenue)
          OVER (ORDER BY rev_month
                ROWS BETWEEN 5 PRECEDING AND CURRENT ROW), 2)
                                                    AS rolling_6mo_avg,
    SUM(monthly_revenue)
        OVER (ORDER BY rev_month)                   AS cumulative_revenue
FROM monthly_rev
ORDER BY rev_month;

-- ── Q17. Customer Ranking by Lifetime Value Within Industry ──
-- Business question: Who's the top customer in each vertical?

WITH ranked AS (
    SELECT
        c.company_name,
        c.industry,
        p.plan_name,
        SUM(pay.amount)                             AS lifetime_value,
        RANK() OVER (PARTITION BY c.industry
                     ORDER BY SUM(pay.amount) DESC) AS rank_in_industry
    FROM payments pay
    JOIN companies c     ON pay.company_id = c.company_id
    JOIN subscriptions s ON pay.sub_id     = s.sub_id
    JOIN plans p         ON s.plan_id      = p.plan_id
    WHERE pay.status = 'paid'
    GROUP BY c.company_name, c.industry, p.plan_name
)
SELECT *
FROM ranked
WHERE rank_in_industry <= 2
ORDER BY industry, rank_in_industry;

-- ── Q18. Cohort Retention — Subscriptions by Start Year ──────
-- Business question: Do customers who joined earlier stay longer?

SELECT
    YEAR(s.start_date)                             AS cohort_year,
    COUNT(s.sub_id)                                AS total_subscriptions,
    SUM(CASE WHEN s.status = 'active'  THEN 1 ELSE 0 END)
                                                   AS still_active,
    SUM(CASE WHEN s.status = 'churned' THEN 1 ELSE 0 END)
                                                   AS churned,
    ROUND(SUM(CASE WHEN s.status = 'active' THEN 1 ELSE 0 END) * 100.0
          / COUNT(s.sub_id), 1)                    AS retention_rate_pct,
    SUM(s.mrr)                                     AS cohort_mrr
FROM subscriptions s
GROUP BY YEAR(s.start_date)
ORDER BY cohort_year;

-- ── Q19. Expansion Revenue Opportunity (Subquery) ─────────────
-- Business question: Which active SMB/Mid-Market customers
--                   could be upsold to Enterprise?

SELECT
    c.company_name,
    c.company_size,
    c.industry,
    p.plan_name                                    AS current_plan,
    p.price_monthly                                AS current_mrr,
    999.00 - p.price_monthly                       AS upsell_gap_to_enterprise,
    fu_summary.total_sessions
FROM companies c
JOIN subscriptions s ON c.company_id = s.company_id
JOIN plans p         ON s.plan_id    = p.plan_id
JOIN (
    SELECT company_id, SUM(session_count) AS total_sessions
    FROM feature_usage
    GROUP BY company_id
) fu_summary ON c.company_id = fu_summary.company_id
WHERE s.status          = 'active'
  AND p.plan_id         < 4                        -- not yet Enterprise
  AND fu_summary.total_sessions > 20               -- high product engagement
  AND c.company_size   IN ('Mid-Market','Enterprise')
ORDER BY fu_summary.total_sessions DESC;

-- ── Q20. Executive KPI Summary Dashboard ─────────────────────
-- Business question: Give me the one-page numbers for the board.

SELECT
    'Total Active MRR ($)'         AS kpi,
    CAST(SUM(CASE WHEN s.status='active' THEN s.mrr ELSE 0 END) AS CHAR)
                                    AS value
FROM subscriptions s
UNION ALL
SELECT
    'Total Paying Companies',
    CAST(COUNT(DISTINCT c.company_id) AS CHAR)
FROM companies c
JOIN subscriptions s ON c.company_id = s.company_id
WHERE s.status = 'active'
UNION ALL
SELECT
    'Overall Churn Rate (%)',
    CAST(ROUND(
        SUM(CASE WHEN status='churned' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1
    ) AS CHAR)
FROM subscriptions
UNION ALL
SELECT
    'Avg Lifetime Value ($)',
    CAST(ROUND(AVG(company_total), 2) AS CHAR)
FROM (
    SELECT company_id, SUM(amount) AS company_total
    FROM payments WHERE status = 'paid'
    GROUP BY company_id
) t
UNION ALL
SELECT
    'Open Support Tickets',
    CAST(SUM(CASE WHEN status IN ('Open','Pending') THEN 1 ELSE 0 END) AS CHAR)
FROM support_tickets;
