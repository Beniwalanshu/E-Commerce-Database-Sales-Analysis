-- E-Commerce Database & Sales Analysis (MySQL 8.0+ / MySQL Workbench)
-- Normalized 5-Table Relational Schema & 10 Analytical Business Queries

CREATE DATABASE IF NOT EXISTS ecommerce_sales_db;
USE ecommerce_sales_db;

DROP TABLE IF EXISTS payments;
DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS customers;

CREATE TABLE customers (
    customer_id VARCHAR(15) PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(120) UNIQUE NOT NULL,
    city VARCHAR(50),
    state VARCHAR(50),
    membership_tier ENUM('Standard', 'Prime', 'VIP') DEFAULT 'Standard',
    signup_date DATE NOT NULL
);

CREATE TABLE products (
    product_id VARCHAR(15) PRIMARY KEY,
    product_name VARCHAR(120) NOT NULL,
    category VARCHAR(50) NOT NULL,
    sub_category VARCHAR(50),
    cost_price_inr DECIMAL(10,2) NOT NULL,
    selling_price_inr DECIMAL(10,2) NOT NULL
);

CREATE TABLE orders (
    order_id VARCHAR(15) PRIMARY KEY,
    customer_id VARCHAR(15) NOT NULL,
    order_date DATE NOT NULL,
    order_status ENUM('Delivered', 'Shipped', 'Cancelled', 'Returned') NOT NULL,
    shipping_fee_inr DECIMAL(8,2) DEFAULT 0.00,
    total_amount_inr DECIMAL(12,2) NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

CREATE TABLE order_items (
    order_item_id VARCHAR(15) PRIMARY KEY,
    order_id VARCHAR(15) NOT NULL,
    product_id VARCHAR(15) NOT NULL,
    quantity INT NOT NULL CHECK (quantity > 0),
    unit_price_inr DECIMAL(10,2) NOT NULL,
    discount_pct DECIMAL(5,2) DEFAULT 0.00,
    line_total_inr DECIMAL(12,2) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

CREATE TABLE payments (
    payment_id VARCHAR(15) PRIMARY KEY,
    order_id VARCHAR(15) NOT NULL,
    payment_date DATE NOT NULL,
    payment_method VARCHAR(30) NOT NULL,
    amount_paid_inr DECIMAL(12,2) NOT NULL,
    payment_status ENUM('Paid', 'Failed', 'Refunded') NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
);

-- Q1. Executive Revenue, Net Profit & Order Fulfillment Summary (Delivered & Shipped)
SELECT 
    COUNT(DISTINCT o.order_id) AS Completed_Orders,
    ROUND(SUM(oi.line_total_inr), 2) AS Net_Product_Revenue_INR,
    ROUND(SUM(oi.line_total_inr - (p.cost_price_inr * oi.quantity)), 2) AS Gross_Profit_INR,
    ROUND(AVG(o.total_amount_inr), 2) AS Avg_Order_Value_INR
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
WHERE o.order_status IN ('Delivered', 'Shipped');

-- Q2. Category-Wise Revenue, Units Sold & Profit Margin
SELECT 
    p.category,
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

-- Q3. Monthly GMV Trend & MoM Growth (Using Window Function LAG)
WITH monthly_sales AS (
    SELECT 
        DATE_FORMAT(order_date, '%Y-%m') AS Sales_Month,
        COUNT(order_id) AS Orders,
        ROUND(SUM(total_amount_inr), 2) AS Monthly_GMV
    FROM orders
    WHERE order_status IN ('Delivered', 'Shipped')
    GROUP BY DATE_FORMAT(order_date, '%Y-%m')
)
SELECT 
    Sales_Month, Orders, Monthly_GMV,
    LAG(Monthly_GMV) OVER (ORDER BY Sales_Month) AS Prev_Month_GMV,
    ROUND((Monthly_GMV - LAG(Monthly_GMV) OVER (ORDER BY Sales_Month)) * 100.0 / LAG(Monthly_GMV) OVER (ORDER BY Sales_Month), 2) AS MoM_Growth_Pct
FROM monthly_sales;

-- Q4. Top 10 Customers by Lifetime Value (LTV)
SELECT 
    c.customer_id, c.full_name, c.city, c.membership_tier,
    COUNT(o.order_id) AS Total_Orders,
    ROUND(SUM(o.total_amount_inr), 2) AS Lifetime_Spend_INR
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_status IN ('Delivered', 'Shipped')
GROUP BY c.customer_id, c.full_name, c.city, c.membership_tier
ORDER BY Lifetime_Spend_INR DESC
LIMIT 10;

-- Q5. City-Wise Demand & Average Order Value
SELECT 
    c.city,
    COUNT(DISTINCT c.customer_id) AS Active_Customers,
    COUNT(o.order_id) AS Total_Orders,
    ROUND(SUM(o.total_amount_inr), 2) AS City_Revenue_INR,
    ROUND(AVG(o.total_amount_inr), 2) AS AOV_INR
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_status IN ('Delivered', 'Shipped')
GROUP BY c.city
ORDER BY City_Revenue_INR DESC;

-- Q6. Payment Method Adoption & Failure/Refund Rate
SELECT 
    payment_method,
    COUNT(*) AS Total_Transactions,
    SUM(CASE WHEN payment_status = 'Paid' THEN 1 ELSE 0 END) AS Successful_Txns,
    ROUND(SUM(CASE WHEN payment_status = 'Paid' THEN amount_paid_inr ELSE 0 END), 2) AS Collected_INR,
    ROUND(SUM(CASE WHEN payment_status IN ('Failed', 'Refunded') THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS Non_Success_Pct
FROM payments
GROUP BY payment_method
ORDER BY Total_Transactions DESC;

-- Q7. Membership Tier Retention & Spend Comparison
SELECT 
    c.membership_tier,
    COUNT(DISTINCT c.customer_id) AS Customers,
    ROUND(COUNT(o.order_id) * 1.0 / COUNT(DISTINCT c.customer_id), 2) AS Avg_Orders_Per_User,
    ROUND(SUM(o.total_amount_inr) / COUNT(DISTINCT c.customer_id), 2) AS Avg_LTV_INR
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id AND o.order_status IN ('Delivered', 'Shipped')
GROUP BY c.membership_tier
ORDER BY Avg_LTV_INR DESC;
