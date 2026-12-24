CREATE DATABASE FreshCart_DB;

USE FreshCart_DB;

CREATE TABLE products (
    product_id VARCHAR(10) PRIMARY KEY,
    product_name VARCHAR(100) UNIQUE,
    category VARCHAR(50),
    cost_price DECIMAL(10,2)
);

CREATE TABLE orders (
    order_id VARCHAR(20) PRIMARY KEY,
    order_date DATE,
    customer_id VARCHAR(20),
    customer_name VARCHAR(100),
    city VARCHAR(50),
    category VARCHAR(50),
    product_name VARCHAR(100),
    quantity INT,
    unit_price DECIMAL(10,2),
    discount_pct DECIMAL(5,2),
    payment_mode VARCHAR(30),
    delivery_status VARCHAR(20)
);

CREATE TABLE freshcart_analysis AS
SELECT
    o.*,
    p.cost_price,

    CASE
        WHEN o.delivery_status = 'Delivered'
        THEN o.quantity * o.unit_price *
             (1 - o.discount_pct / 100)
        ELSE 0
    END AS revenue,

    CASE
        WHEN o.delivery_status = 'Delivered'
        THEN
            (o.quantity * o.unit_price *
            (1 - o.discount_pct / 100))
            - (o.quantity * p.cost_price)
        ELSE 0
    END AS profit

FROM orders o
LEFT JOIN products p
ON o.product_name = p.product_name;

-- Query 1 – Total orders by delivery status
SELECT
    delivery_status,
    COUNT(*) AS total_orders
FROM orders
GROUP BY delivery_status;

-- Query 2 – Monthly delivered revenue and profit
SELECT
    DATE_FORMAT(order_date, '%Y-%m') AS month,
    SUM(revenue) AS total_revenue,
    SUM(profit) AS total_profit
FROM freshcart_analysis
GROUP BY DATE_FORMAT(order_date, '%Y-%m')
ORDER BY month;

-- Query 3 – Revenue and profit by category
SELECT
    category,
    SUM(revenue) AS total_revenue,
    SUM(profit) AS total_profit
FROM freshcart_analysis
GROUP BY category
ORDER BY total_revenue DESC;

-- Query 4 – Cancellation rate by city
SELECT
    city,
    COUNT(*) AS total_orders,

    SUM(
        CASE
            WHEN delivery_status = 'Cancelled'
            THEN 1 ELSE 0
        END
    ) AS cancelled_orders,

    ROUND(
        SUM(
            CASE
                WHEN delivery_status = 'Cancelled'
                THEN 1 ELSE 0
            END
        ) * 100.0 / COUNT(*),
        2
    ) AS cancellation_rate

FROM orders
GROUP BY city
ORDER BY cancellation_rate DESC;

-- Query 5 – Top 10 products by delivered revenue
SELECT
    product_name,
    SUM(revenue) AS delivered_revenue
FROM freshcart_analysis
GROUP BY product_name
ORDER BY delivered_revenue DESC
LIMIT 10;

-- Query 6 – Payment mode distribution
SELECT
    payment_mode,
    COUNT(*) AS total_orders,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM orders),
        2
    ) AS percentage
FROM orders
GROUP BY payment_mode
ORDER BY total_orders DESC;


CREATE TABLE freshcart_analysis2 AS
SELECT
    o.*,
    p.cost_price,

    CASE WHEN o.delivery_status = 'Delivered'
         THEN o.quantity * o.unit_price *
              (1 - o.discount_pct / 100)
         ELSE 0 END AS revenue,

    CASE WHEN o.delivery_status = 'Delivered'
         THEN o.quantity * o.unit_price *
              (1 - o.discount_pct / 100)
              - o.quantity * p.cost_price
         ELSE 0 END AS profit,

    CASE WHEN o.delivery_status = 'Delivered'
              AND o.unit_price > 0
         THEN
            (
                (o.quantity * o.unit_price *
                (1 - o.discount_pct / 100)
                - o.quantity * p.cost_price)
                /
                (o.quantity * o.unit_price *
                (1 - o.discount_pct / 100))
            ) * 100
         ELSE 0 END AS margin_pct,

    DATE_FORMAT(o.order_date, '%Y-%m') AS month

FROM orders o
LEFT JOIN products p
    ON o.product_name = p.product_name;


