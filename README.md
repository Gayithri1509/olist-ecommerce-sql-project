# 🛒 Olist E-Commerce Analytics: SQL-Driven Business Intelligence

**End-to-end customer, revenue, and logistics analysis of a real-world Brazilian e-commerce marketplace using advanced MySQL — from raw, messy data to boardroom-ready insight.**

---

## 📖 1. Project Overview

This project simulates the day-to-day work of a Data Analyst embedded in an e-commerce company: taking raw, imperfect transactional data and turning it into decisions leadership can act on. Using the Olist Brazilian E-Commerce dataset, I designed the relational schema, cleaned and validated the data, and wrote 85+ SQL queries spanning foundational reporting to advanced window-function analytics — covering customer behavior, revenue concentration, delivery performance, and seller quality.

---

## ❓ 2. Business Problem Statement

An e-commerce marketplace connects thousands of independent sellers with customers across a large, geographically diverse country. Leadership needs answers to questions no single spreadsheet can hold:

- Are we retaining customers, or constantly chasing new ones?
- Which sellers and product categories actually drive revenue — and which are dead weight?
- Is our delivery network hurting customer satisfaction, and where specifically?
- Who are our most valuable customers, and who is at risk of leaving?

This project answers these questions directly from the transactional database, using SQL as the analytical engine — no external BI tool required to surface the insight.

---

## 🗃️ 3. Dataset Description

- **Source:** [Brazilian E-Commerce Public Dataset by Olist (Kaggle)](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)
- **Scope:** Real, anonymized orders placed on the Olist marketplace across multiple Brazilian states (2016–2018)
- **Granularity:** Order-level, line-item-level, payment-level, and review-level records, linked through a relational schema
- **Note:** Row counts reflect the data currently loaded into `ecommerce_db` — verify via the `SELECT COUNT(*)` checks included at the top of the SQL file before quoting exact totals.

---

## 🧩 4. Database Schema Summary

| Table | Role | Key Relationships |
|---|---|---|
| `customers` | Customer identity & location | `customer_unique_id` = true person; `customer_id` = per-order ID |
| `orders` | Order lifecycle timestamps & status | Links to `customers` |
| `order_items` | Line-item price, freight, product, seller | Links `orders` ↔ `products` ↔ `sellers` |
| `order_payments` | Payment method, installments, value | Links to `orders` |
| `order_reviews` | Customer satisfaction scores & comments | Links to `orders` |
| `products` | Product attributes & category | Links to `product_category_translation` |
| `sellers` | Seller identity & location | Links to `order_items` |
| `geolocation` | Zip-code-level lat/long & city/state | Joined via zip code for spatial analysis |
| `product_category_translation` | Portuguese → English category names | Links to `products` |

**Design decision worth noting:** `customer_id` is regenerated for every order, while `customer_unique_id` persists across a customer's full history. All customer-level metrics (lifetime value, retention, RFM) are built on `customer_unique_id` — a subtle but critical distinction that changes the correctness of every "per customer" aggregation.

---

## 🛠️ 5. SQL Skills Demonstrated

| Category | Techniques |
|---|---|
| **Schema Design** | Database/table creation, `PRIMARY KEY`, `FOREIGN KEY` constraints |
| **Joins** | `INNER JOIN`, `LEFT JOIN`, multi-table joins across 4+ tables |
| **Aggregation** | `GROUP BY`, `HAVING`, `SUM`, `AVG`, `COUNT`, `MIN`, `MAX` |
| **Window Functions** | `ROW_NUMBER()`, `RANK()`, `NTILE()`, `LAG()`, running totals |
| **CTEs** | Multi-layered `WITH` clauses for readable, modular query logic |
| **Subqueries** | Correlated and non-correlated subqueries (e.g., Nth-highest value without `LIMIT`) |
| **Conditional Logic** | `CASE WHEN` for tiering, segmentation, and status flags |
| **Date/Time Functions** | `DATEDIFF`, `DATE_SUB`, `YEAR()`, `MONTH()`, `QUARTER()`, `HOUR()` |
| **Data Cleaning** | `COALESCE`, `NULLIF`, duplicate detection & removal, referential integrity checks |
| **Statistical Analysis** | IQR-based outlier detection via `PERCENT_RANK()` |
| **Behavioral Analytics** | Cohort retention, purchase streaks (gaps-and-islands pattern), RFM segmentation |

---

## 💼 6. Business Questions Solved

- Who are the top-spending customers in each state, and how concentrated is our revenue?
- What percentage of revenue comes from each payment method?
- Which product categories and sellers generate the most revenue?
- Is monthly order volume growing, and at what rate?
- How many customers churn after a single order, and how strong is our monthly retention?
- What percentage of orders arrive late, and does that correlate with lower review scores?
- Which customers are highest-value ("Champions") vs. at risk of churn (RFM)?
- Are there duplicate, orphaned, or statistically abnormal records that would distort reporting if left uncleaned?

---

## 📸 7. Featured Analyses

**1. Top 3 Customers by Total Payment per State**
Ranks customers within each state by lifetime spend using `RANK() OVER (PARTITION BY customer_state ORDER BY total_payment DESC)`, correctly built on `customer_unique_id` to avoid double-counting repeat customers as new ones.

**2. Month-over-Month Order Growth**
Uses `LAG()` to compare each month's order volume against the prior month, quantifying the marketplace's growth trajectory — including the sharp ramp from a handful of orders in late 2016 to over 1,700 monthly orders by early 2017.

**3. RFM Customer Segmentation**
Scores every customer on Recency, Frequency, and Monetary value using `NTILE(4)`, producing a data-driven segmentation framework used in real CRM and retention strategy — rather than an arbitrary "high/medium/low" label.

**4. Top 10 Sellers by Revenue & Average Review Score**
Combines `order_items` and `order_reviews` to rank sellers by revenue while surfacing their customer satisfaction score side-by-side — revealing that the highest-revenue seller is not automatically the highest-rated.

**5. Late Delivery vs. Review Score**
Joins delivery timestamps against estimated delivery dates and customer reviews to directly quantify the satisfaction cost of late shipping — turning a logistics metric into a customer-experience metric.

---

## 📊 8. Key Findings

- **Late deliveries carry a measurable satisfaction cost.** In this analysis, on-time orders averaged a **4.22/5** review score, while late orders dropped to **2.60/5** — a difference of over 1.6 stars, directly tying logistics performance to customer sentiment.
- **Revenue and review quality don't always move together.** The top-revenue seller ($229,472.63 across 1,132 orders) held only a **3.40** average review score, while another high-volume seller (1,806 orders, $200,472.92 revenue) achieved a **perfect 5.00** — showing that scale alone doesn't guarantee service quality.
- **Order volume grew explosively in the platform's early life**, climbing from single-digit monthly orders in late 2016 to over 1,700/month within six months — a growth curve worth flagging for any capacity-planning conversation.
- **Most customers in the RFM model show a frequency of just one order**, reinforcing a broader pattern: this marketplace's growth has been driven more by new customer acquisition than repeat purchasing — a strategic opportunity for retention-focused initiatives.
- **Regional spend varies meaningfully** — top customers by state range widely in lifetime value (e.g., over $1,250 for a single top customer in Acre state), supporting the case for region-specific marketing or logistics investment.

---

## 🔍 9. Technical Highlights

- Correctly distinguished **order-level vs. customer-level identity** (`customer_id` vs `customer_unique_id`) — a modeling nuance that silently breaks naive customer analytics if missed.
- Built a **defensive data-cleaning layer** before analysis: NULL handling, duplicate removal, orphaned foreign key detection, and statistical outlier detection — rather than assuming the raw data was analysis-ready.
- Implemented **IQR-based outlier detection using `PERCENT_RANK()`**, working around MySQL's lack of a native percentile function.
- Applied the **gaps-and-islands pattern** to calculate consecutive-day purchase streaks — a technique frequently tested in SQL interviews.
- Solved the classic **"Nth highest value without `LIMIT`"** problem using a correlated subquery.

---

## 📂 10. Folder Structure

```
olist-ecommerce-sql-project/
│
├── ecommerce.sql          # Full query file (schema, cleaning, EDA, advanced analytics)
├── README.md              # Project documentation (this file)
└── screenshots/
    ├── top3_customers_by_state.png
    ├── month_over_month_growth.png
    ├── rfm_customer_segmentation.png
    ├── top10_sellers_by_revenue.png
    └── late_delivery_vs_review_score.png
```

---

## 🧰 11. Tools Used

- **MySQL 8.0** — query engine, window functions, CTEs
- **MySQL Workbench** — query development, execution, and result visualization
- **Kaggle** — dataset source (Olist Brazilian E-Commerce Public Dataset)
- **Git & GitHub** — version control and portfolio hosting

---

## 🎓 12. Learning Outcomes

Through this project, I strengthened my ability to:
- Translate ambiguous business questions into precise SQL logic
- Recognize and correct subtle data-modeling pitfalls (e.g., per-order vs. per-customer identifiers)
- Apply window functions beyond textbook examples to real behavioral analytics (retention, streaks, RFM)
- Treat data cleaning as a first-class analytical step, not an afterthought
- Communicate SQL findings as business insights, not just query output

---

## 🚀 13. Future Improvements

- Connect this schema to Power BI or Tableau for an interactive, stakeholder-facing dashboard
- Build a lightweight churn-prediction model using the RFM segments as input features
- Automate the data-quality checks (duplicates, orphans, outliers) as a repeatable validation script
- Expand geolocation analysis into a mapped visualization of delivery performance by region

---

## 👤 14. Author

**Akuthota Gayathri**
Aspiring Data Analyst | SQL · Data Cleaning · Business Analytics
📧 gayathriakuthota110@gmail.com | 🔗 [LinkedIn](https://www.linkedin.com/in/gayathri-akuthota-06773a2a5) | 💻 [GitHub](https://github.com/Gayithri1509)

---

## ⭐ 15. Repository Highlights

- 85+ hand-written SQL queries spanning 5 progressive skill levels: schema design → cleaning → core EDA → advanced window functions → geospatial/logistics analysis
- Real bug-fixing documented in-line (e.g., correcting a broken join, fixing customer-identity logic) — reflecting genuine iterative development, not a one-shot copy
- Query outputs validated and screenshotted directly from MySQL Workbench

---

## ✅ 16. Professional Conclusion

This project reflects how I approach data as an analyst: skeptical of raw inputs, rigorous about correctness, and focused on turning query results into decisions a business can actually act on. It's not a finished product — it's a working example of how I think through a dataset, and I'm continuing to build on it.

---

*Dataset: [Olist Brazilian E-Commerce Public Dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce), Kaggle.*
