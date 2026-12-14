# E-Commerce Database & Sales Analysis (MySQL)

End-to-end **MySQL Relational Database & SQL Analytics** project built on a normalized **5-table e-commerce schema** (`customers`, `products`, `orders`, `order_items`, `payments`) analyzing **1,800 orders**, **450 customers**, and **30 SKUs** across **10 Indian metro cities**.

---

## Executive SQL Analytics Summary

| Metric | Value | Business Insight |
| :--- | :--- | :--- |
| **Completed Orders (Delivered/Shipped)** | **1,576 / 1,800 Orders** | **87.6%** successful fulfillment rate |
| **Net Product Revenue** | **₹18,190,368 (₹181.90 L)** | Driven by high-value Electronics & Home Appliances |
| **Gross Profit & Margin** | **₹4,346,708 (23.90%)** | Computed via multi-table `JOIN` across orders, items & catalog |
| **Average Order Value (AOV)** | **₹11,548** | Free shipping threshold at ₹999 boosts basket size |
| **Top Revenue Category** | **Electronics (₹132.85L)** | Smartphones, Laptops & Audio lead category revenue |
| **VIP vs. Standard Customer LTV** | **₹41,611 vs. ₹41,351** | VIP members generate **1.0x** higher lifetime spend |

---

## Visual Insights & Query Outputs

### 1. Product Category Revenue vs. Gross Profit
![Category Revenue and Profit](images/category_revenue_and_profit.png)

### 2. Monthly Gross Merchandise Value (GMV) Trajectory
![Monthly GMV Trajectory](images/monthly_gmv_trajectory.png)

### 3. Top Metro Cities & Membership Tier Lifetime Value (LTV)
![City Revenue and Tier LTV](images/city_revenue_and_tier_ltv.png)

### 4. Order Fulfillment Status & Payment Gateway Split
![Order Status and Payments](images/order_status_and_payments.png)

---

## SQL Highlights (`sql/ecommerce_schema_and_queries.sql`)

* **3NF Normalized Relational Schema:** Enforces `PRIMARY KEY`, `FOREIGN KEY`, `ENUM`, and `CHECK` constraints across 5 interconnected tables.
* **Window Functions & CTEs:** Uses `WITH` CTEs and `LAG() OVER (ORDER BY Sales_Month)` to calculate Month-over-Month (MoM) GMV growth percentages.
* **Cohort & Payment Risk Queries:** Tracks membership tier LTV, city-level AOV, and failed/refunded payment percentages by gateway.

---

## Project Structure

```text
E-Commerce-Database-Sales-Analysis/
├── data/
│   ├── customers.csv                         # 450 customer profiles & membership tiers
│   ├── products.csv                          # 30 product SKUs with cost & selling prices
│   ├── orders.csv                            # 1,800 order headers & fulfillment statuses
│   ├── order_items.csv                       # Line-item quantities, discounts & totals
│   └── payments.csv                          # Payment gateway transactions & statuses
├── images/
│   ├── category_revenue_and_profit.png       # Category revenue vs gross profit chart
│   ├── monthly_gmv_trajectory.png            # Monthly GMV growth line chart
│   ├── city_revenue_and_tier_ltv.png         # Top cities & membership tier LTV chart
│   └── order_status_and_payments.png         # Fulfillment status & payment share chart
├── reports/
│   └── category_sql_summary.csv              # Exported SQL aggregation output
├── scripts/
│   └── run_sql_analysis.py                   # Python SQL runner to verify queries locally
├── sql/
│   └── ecommerce_schema_and_queries.sql      # MySQL 8.0 DDL & 7 analytical SQL queries
└── README.md                                 # Executive summary & visual report
```

---

## How to Run Locally

1. **Run SQL Queries via Python (Zero MySQL Server Setup Required):**
   ```bash
   python scripts/run_sql_analysis.py
   ```
2. **Execute in MySQL Workbench:**
   Run `sql/ecommerce_schema_and_queries.sql` to create `ecommerce_sales_db` and import the 5 CSV files from `data/`.
