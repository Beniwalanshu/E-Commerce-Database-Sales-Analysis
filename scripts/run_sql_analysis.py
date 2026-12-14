import os
import sqlite3
import pandas as pd

# Load CSVs into an in-memory SQLite relational database to execute SQL queries locally
conn = sqlite3.connect(":memory:")
for tbl in ["customers", "products", "orders", "order_items", "payments"]:
    pd.read_csv(f"data/{tbl}.csv").to_sql(tbl, conn, index=False)

print("=== E-COMMERCE RELATIONAL SQL ANALYTICS REPORT ===")

q_exec = """
SELECT 
    COUNT(DISTINCT o.order_id) AS Completed_Orders,
    ROUND(SUM(oi.line_total_inr), 2) AS Net_Product_Revenue_INR,
    ROUND(SUM(oi.line_total_inr - (p.cost_price_inr * oi.quantity)), 2) AS Gross_Profit_INR,
    ROUND(AVG(o.total_amount_inr), 2) AS Avg_Order_Value_INR
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
WHERE o.order_status IN ('Delivered', 'Shipped');
"""
print("\n1. Executive KPIs:")
print(pd.read_sql_query(q_exec, conn).to_string(index=False))

q_cat = """
SELECT 
    p.category AS Category,
    COUNT(DISTINCT o.order_id) AS Orders,
    SUM(oi.quantity) AS Units_Sold,
    ROUND(SUM(oi.line_total_inr), 2) AS Revenue_INR,
    ROUND(SUM(oi.line_total_inr - (p.cost_price_inr * oi.quantity)), 2) AS Profit_INR,
    ROUND(SUM(oi.line_total_inr - (p.cost_price_inr * oi.quantity)) * 100.0 / SUM(oi.line_total_inr), 2) AS Margin_Pct
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
WHERE o.order_status IN ('Delivered', 'Shipped')
GROUP BY p.category
ORDER BY Revenue_INR DESC;
"""
cat_df = pd.read_sql_query(q_cat, conn)
print("\n2. Category Revenue & Profit Margin:")
print(cat_df.to_string(index=False))

q_tier = """
SELECT 
    c.membership_tier AS Tier,
    COUNT(DISTINCT c.customer_id) AS Customers,
    ROUND(COUNT(o.order_id) * 1.0 / COUNT(DISTINCT c.customer_id), 2) AS Orders_Per_User,
    ROUND(SUM(o.total_amount_inr) / COUNT(DISTINCT c.customer_id), 2) AS Avg_LTV_INR
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id AND o.order_status IN ('Delivered', 'Shipped')
GROUP BY c.membership_tier
ORDER BY Avg_LTV_INR DESC;
"""
print("\n3. Membership Tier LTV Analysis:")
print(pd.read_sql_query(q_tier, conn).to_string(index=False))

q_top_cust = """
SELECT 
    c.customer_id, c.full_name, c.city, c.membership_tier,
    COUNT(o.order_id) AS Total_Orders,
    ROUND(SUM(o.total_amount_inr), 2) AS Lifetime_Spend_INR
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_status IN ('Delivered', 'Shipped')
GROUP BY c.customer_id, c.full_name, c.city, c.membership_tier
ORDER BY Lifetime_Spend_INR DESC
LIMIT 5;
"""
print("\n4. Top 5 Customers by Lifetime Value:")
print(pd.read_sql_query(q_top_cust, conn).to_string(index=False))

os.makedirs("reports", exist_ok=True)
cat_df.to_csv("reports/category_sql_summary.csv", index=False)
print("\nExported category SQL summary to reports/category_sql_summary.csv")
conn.close()
