# 📊 SaaS Product Analytics — SQL Case Study

**Author:** Nikhil Upadhyay | Business Analyst | Dublin, Ireland  
**Tools:** MySQL / PostgreSQL · DuckDB (for testing)  
**Skills demonstrated:** JOINs · Aggregations · CTEs · Window Functions · Subqueries · CASE logic · Date functions

---

## 🎯 Project Overview

A real-world SQL analytics project simulating a B2B SaaS company's data warehouse.  
The dataset covers **20 companies, 23 users, 62 payments, and 3 years of subscription data** across 4 plan tiers.

The analysis answers **20 business questions** across 6 analytical domains — the exact questions a Data/Business Analyst at a SaaS company in Dublin would face daily.

---

## 🗂️ Dataset Schema

```
plans            → Subscription tiers (Starter → Enterprise)
companies        → B2B customer accounts (Ireland, UK, Germany, USA, France, NL)
users            → Individual users per company
subscriptions    → Plan assignments, status (active / churned / paused / trial)
payments         → Transaction history with status (paid / failed / refunded)
feature_usage    → Product engagement logs per feature per user
support_tickets  → Customer service requests with priority & resolution time
```

**Entity Relationship:**
```
plans ──< subscriptions >── companies ──< users
                    |                      |
                payments           feature_usage
                                   support_tickets
```

---

## 📁 Files

| File | Description |
|------|-------------|
| `01_schema_and_data.sql` | Full DDL (CREATE TABLE) + INSERT sample data |
| `02_analysis_queries.sql` | 20 analysis queries across 6 business domains |
| `README.md` | This file |

---

## 🔍 Analysis Sections & Key Questions

### 1. 💰 Revenue Analysis
| # | Business Question | SQL Concepts |
|---|---|---|
| Q1 | Total MRR by plan tier | `SUM`, `OVER()` window, `GROUP BY` |
| Q2 | Lifetime value per company | Multi-table `JOIN`, `AVG` |
| Q3 | Monthly revenue trend with MoM change | `LAG()` window function |
| Q4 | Failed payment rate by plan | `CASE WHEN`, percentage calc |

### 2. 📉 Churn Analysis
| # | Business Question | SQL Concepts |
|---|---|---|
| Q5 | Churn rate by plan tier | `CASE WHEN`, ratio calculation |
| Q6 | Avg subscription lifespan before churn | `DATEDIFF`, `AVG` |
| Q7 | Monthly revenue lost to churn | Multi-join, date filtering |

### 3. 🎯 Customer Segmentation
| # | Business Question | SQL Concepts |
|---|---|---|
| Q8 | Customer health score classification | **CTE** + multi-join + `CASE` |
| Q9 | Revenue & accounts by country | `PARTITION BY`, % of total |
| Q10 | Plan upgrade upsell opportunity | `CASE` on plan_id, MRR calc |

### 4. 🚀 Product & Feature Analytics
| # | Business Question | SQL Concepts |
|---|---|---|
| Q11 | Most used features (adoption ranking) | `DENSE_RANK()` window |
| Q12 | Feature adoption by plan tier | Cross-join analysis |
| Q13 | Active vs. dormant user segmentation | `DATEDIFF`, `CASE` tiers |

### 5. 🎧 Support & SLA Analytics
| # | Business Question | SQL Concepts |
|---|---|---|
| Q14 | Avg resolution time vs. SLA target | Conditional `AVG`, `CASE` |
| Q15 | Support volume by company & plan | Multi-dimension aggregation |

### 6. ⚙️ Advanced — Window Functions & CTEs
| # | Business Question | SQL Concepts |
|---|---|---|
| Q16 | Rolling 6-month revenue + cumulative total | **CTE** + `ROWS BETWEEN` window |
| Q17 | Top customer per industry (ranked) | **CTE** + `RANK() PARTITION BY` |
| Q18 | Cohort retention by signup year | Cohort analysis, retention % |
| Q19 | Expansion revenue targets (subquery) | **Correlated subquery**, upsell gap |
| Q20 | Executive KPI summary dashboard | `UNION ALL`, multi-metric |

---

## 📊 Key Findings

| KPI | Value |
|-----|-------|
| Total Active MRR | **$7,345 / month** |
| Enterprise plan share of MRR | **81.6%** |
| Starter plan churn rate | **50%** (highest risk tier) |
| Enterprise churn rate | **0%** (zero churn) |
| Top customer LTV (3 yrs) | **$6,993** (CloudNine, Brightwave, Meridian) |
| Failed payment rate | Concentrated in Starter tier |
| Most used feature | **Dashboard Builder** (across all tiers) |
| Open support tickets | 3 (Pending/Open) |

---

## 💡 Business Insights

1. **Enterprise customers = zero churn.** The SaaS company should prioritise upselling Mid-Market accounts to Enterprise to protect revenue retention.

2. **Starter plan is a churn machine (50% churn rate).** Consider a better onboarding sequence or a time-limited trial to reduce early-stage drop-off.

3. **Dashboard Builder dominates product usage.** This is the core "sticky" feature — it should anchor all marketing and onboarding messaging.

4. **Ireland is the #1 market by active company count.** Localised customer success programmes would have the highest ROI here.

5. **Rolling 6-month revenue shows consistent growth** with seasonal peaks in Q1 and Q3 — aligns with typical B2B renewal cycles.

---

## 🚀 How to Run

### MySQL / PostgreSQL
```bash
# 1. Create a new database
CREATE DATABASE saas_analytics;
USE saas_analytics;  -- MySQL
-- \c saas_analytics  -- PostgreSQL

# 2. Run schema + data
mysql -u root -p saas_analytics < 01_schema_and_data.sql

# 3. Run analysis
mysql -u root -p saas_analytics < 02_analysis_queries.sql
```

### DuckDB (no setup needed)
```bash
pip install duckdb
duckdb -c ".read 01_schema_and_data.sql" saas.db
duckdb -c ".read 02_analysis_queries.sql" saas.db
```

---

## 👤 About Me

**Nikhil Upadhyay** — Business Analyst based in Dublin, Ireland.  
Currently pursuing MSc in Business Analytics at Dublin Business School.  
3+ years experience in Power BI, SQL, ETL, and stakeholder analysis.

📧 nikhil25000@gmail.com  
🔗 [LinkedIn](https://www.linkedin.com/in/nikhil-upadhyay-72353a143/)

---

*This project is part of my data analytics portfolio. More projects coming soon — Power BI dashboard, Python EDA, and deployed web apps.*
