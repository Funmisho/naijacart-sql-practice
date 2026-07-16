-- =====================================================================
-- NaijaCart SQL Practice — Solutions
-- PostgreSQL. Corresponds to questions.md
-- =====================================================================

-- ---------------------------------------------------------------------
-- LEVEL 1 — Warm-up
-- ---------------------------------------------------------------------

-- Q1: All customers from Lagos, most recent signup first
SELECT customer_id, full_name, city, signup_date
FROM customers
WHERE city = 'Lagos'
ORDER BY signup_date DESC;

-- Q2: Phones & Tablets priced above 100,000
SELECT product_id, product_name, price
FROM products
WHERE category = 'Phones & Tablets' AND price > 100000
ORDER BY price DESC;

-- Q3: Count of cancelled orders
SELECT COUNT(*) AS no_of_cancelled_orders
FROM orders
WHERE status = 'Cancelled';

-- Q4: Top 10 most expensive products
SELECT product_id, product_name, category, price
FROM products
ORDER BY price DESC
LIMIT 10;

-- Q5: Reviews rated 1 or 2
SELECT *
FROM reviews
WHERE rating IN (1, 2);

-- ---------------------------------------------------------------------
-- LEVEL 2 — Aggregation
-- ---------------------------------------------------------------------

-- Q6: Total revenue from successful payments
SELECT SUM(amount) AS successful_payment_revenue
FROM payments
WHERE status = 'Successful';

-- Q7: Orders per customer (including customers with zero orders)
SELECT
    c.customer_id,
    c.full_name,
    COUNT(o.order_id) AS order_count
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.full_name
ORDER BY order_count DESC;

-- Q8: Average rating per product, min 5 reviews
SELECT
    p.product_id,
    p.product_name,
    ROUND(AVG(r.rating), 2) AS avg_rating
FROM products p
INNER JOIN reviews r ON p.product_id = r.product_id
GROUP BY p.product_id, p.product_name
HAVING COUNT(r.review_id) >= 5
ORDER BY avg_rating DESC;

-- Q9: State with most customers
SELECT state, COUNT(*) AS customer_count
FROM customers
GROUP BY state
ORDER BY customer_count DESC
LIMIT 1;

-- Q10: Average order value per payment provider
WITH order_total AS (
    SELECT order_id, SUM(quantity * unit_price) AS order_value
    FROM order_items
    GROUP BY order_id
)
SELECT
    p.provider,
    ROUND(AVG(ot.order_value), 2) AS avg_order_val
FROM payments p
INNER JOIN order_total ot ON p.order_id = ot.order_id
GROUP BY p.provider
ORDER BY avg_order_val DESC;

-- ---------------------------------------------------------------------
-- LEVEL 3 — Joins
-- ---------------------------------------------------------------------

-- Q11: Each order with customer name and city
SELECT
    o.order_id,
    c.full_name AS customer_name,
    c.city
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id;

-- Q12: Customers who never placed an order (two approaches)
SELECT c.full_name
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
WHERE o.customer_id IS NULL;

SELECT c.full_name
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.full_name
HAVING COUNT(o.order_id) = 0;

-- Q13: Total quantity sold per product, including zero-sold products
WITH product_summary AS (
    SELECT product_id, SUM(quantity) AS total_qty_sold
    FROM order_items
    GROUP BY product_id
)
SELECT
    p.product_name,
    COALESCE(ps.total_qty_sold, 0) AS total_qty_sold
FROM products p
LEFT JOIN product_summary ps ON p.product_id = ps.product_id
ORDER BY total_qty_sold DESC;

-- Q14: Top 5 products by total revenue
WITH product_summary AS (
    SELECT product_id, ROUND(SUM(quantity * unit_price), 2) AS total_revenue
    FROM order_items
    GROUP BY product_id
)
SELECT p.product_name, ps.total_revenue
FROM products p
INNER JOIN product_summary ps ON p.product_id = ps.product_id
ORDER BY ps.total_revenue DESC
LIMIT 5;

-- Q15: Each order with item count, total value, and payment status
SELECT
    o.order_id,
    COUNT(oi.order_item_id) AS item_count,
    ROUND(SUM(oi.quantity * oi.unit_price), 2) AS total_order_val,
    p.status AS payment_status
FROM orders o
INNER JOIN order_items oi ON o.order_id = oi.order_id
INNER JOIN payments p ON o.order_id = p.order_id
GROUP BY o.order_id, p.status
ORDER BY o.order_id;

-- ---------------------------------------------------------------------
-- LEVEL 4 — Subqueries & CTEs
-- ---------------------------------------------------------------------

-- Q16: Customers whose total spend is above the average total spend per customer
WITH spend_summary AS (
    SELECT
        c.customer_id,
        c.full_name,
        SUM(p.amount) AS total_spent
    FROM customers c
    LEFT JOIN orders o ON c.customer_id = o.customer_id
    LEFT JOIN payments p ON o.order_id = p.order_id AND p.status = 'Successful'
    GROUP BY c.customer_id, c.full_name
)
SELECT *
FROM spend_summary
WHERE total_spent > (SELECT AVG(total_spent) FROM spend_summary)
ORDER BY total_spent DESC;

-- Q17: Rank products within category by total revenue
WITH revenue_summary AS (
    SELECT
        p.product_id,
        p.product_name,
        p.category,
        COALESCE(SUM(oi.quantity * oi.unit_price), 0) AS revenue
    FROM products p
    LEFT JOIN order_items oi ON p.product_id = oi.product_id
    GROUP BY p.product_id, p.product_name, p.category
)
SELECT
    product_id,
    product_name,
    category,
    revenue,
    RANK() OVER (PARTITION BY category ORDER BY revenue DESC) AS category_rank
FROM revenue_summary;

-- Q18: Most recent order per customer
SELECT
    c.customer_id,
    c.full_name,
    MAX(o.order_date) AS recent_order_date
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.full_name
ORDER BY c.customer_id;

-- Q19: Products never reviewed
SELECT p.product_id, p.product_name
FROM products p
LEFT JOIN reviews r ON p.product_id = r.product_id
WHERE r.product_id IS NULL;

-- Q20: Customers who ordered from at least 3 different categories
WITH cust_category_count AS (
    SELECT
        o.customer_id,
        COUNT(DISTINCT p.category) AS category_count
    FROM orders o
    LEFT JOIN order_items oi ON o.order_id = oi.order_id
    INNER JOIN products p ON oi.product_id = p.product_id
    GROUP BY o.customer_id
)
SELECT
    c.customer_id,
    c.full_name,
    ccc.category_count
FROM cust_category_count ccc
INNER JOIN customers c ON ccc.customer_id = c.customer_id
WHERE ccc.category_count >= 3
ORDER BY ccc.category_count DESC;

-- ---------------------------------------------------------------------
-- LEVEL 5 — Window functions
-- ---------------------------------------------------------------------

-- Q21: Running total of spend per customer, ordered by payment date
SELECT
    c.customer_id,
    c.full_name,
    p.amount AS spend,
    SUM(p.amount) OVER (PARTITION BY c.customer_id ORDER BY p.payment_date ASC) AS running_total,
    p.payment_date
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id
INNER JOIN payments p ON o.order_id = p.order_id AND p.status = 'Successful';

-- Q22: Rank customers by total spend within their state (RANK vs DENSE_RANK)
WITH spend_summary AS (
    SELECT
        c.customer_id,
        c.full_name,
        c.state,
        COALESCE(SUM(p.amount), 0) AS total_spend
    FROM customers c
    LEFT JOIN orders o ON c.customer_id = o.customer_id
    LEFT JOIN payments p ON o.order_id = p.order_id AND p.status = 'Successful'
    GROUP BY c.customer_id, c.full_name, c.state
)
SELECT
    customer_id,
    full_name,
    state,
    total_spend,
    RANK() OVER (PARTITION BY state ORDER BY total_spend DESC) AS rnk,
    DENSE_RANK() OVER (PARTITION BY state ORDER BY total_spend DESC) AS dense_rnk
FROM spend_summary;

-- Q23: Days since customer's previous order
WITH ranked_event AS (
    SELECT
        c.customer_id,
        c.full_name,
        o.order_date,
        LAG(o.order_date) OVER (PARTITION BY c.customer_id ORDER BY o.order_date) AS prev_order_date
    FROM customers c
    INNER JOIN orders o ON c.customer_id = o.customer_id
)
SELECT
    customer_id,
    full_name,
    order_date,
    (order_date::date - prev_order_date::date) AS days_since_prev_order
FROM ranked_event;

-- Q24: Product revenue as % of category total revenue
WITH product_revenue AS (
    SELECT
        p.product_id,
        p.product_name,
        p.category,
        COALESCE(SUM(oi.quantity * oi.unit_price), 0) AS revenue
    FROM products p
    INNER JOIN order_items oi ON p.product_id = oi.product_id
    GROUP BY p.product_id, p.category
)
SELECT
    product_id,
    product_name,
    category,
    revenue AS product_revenue,
    SUM(revenue) OVER (PARTITION BY category) AS category_revenue,
    ROUND(revenue / SUM(revenue) OVER (PARTITION BY category) * 100.0, 2) AS pct_of_category_revenue
FROM product_revenue;

-- Q25: Month-over-month revenue change
WITH monthly_summary AS (
    SELECT
        DATE_TRUNC('month', o.order_date) AS month,
        SUM(p.amount) AS total_revenue
    FROM orders o
    INNER JOIN payments p ON o.order_id = p.order_id AND p.status = 'Successful'
    GROUP BY DATE_TRUNC('month', o.order_date)
),
revenue_with_lag AS (
    SELECT
        month AS revenue_month,
        total_revenue AS current_month_revenue,
        LAG(total_revenue) OVER (ORDER BY month) AS prev_month_revenue
    FROM monthly_summary
)
SELECT
    revenue_month,
    current_month_revenue,
    prev_month_revenue,
    (current_month_revenue - prev_month_revenue) AS change_in_revenue,
    ROUND(
        ((current_month_revenue - prev_month_revenue) / NULLIF(prev_month_revenue, 0)) * 100,
        2
    ) AS mom_revenue_change
FROM revenue_with_lag;

-- ---------------------------------------------------------------------
-- LEVEL 6 — Real-world messiness
-- ---------------------------------------------------------------------

-- Q26: Orders marked Delivered with a Failed/Pending payment (data-quality flag)
SELECT
    o.order_id,
    p.payment_id,
    o.status AS order_status,
    p.status AS payment_status
FROM orders o
INNER JOIN payments p ON o.order_id = p.order_id
WHERE p.status IN ('Failed', 'Pending') AND o.status = 'Delivered';

-- Q27: Cancellation rate by referral source
WITH ref_order_summary AS (
    SELECT
        c.referral_source,
        COUNT(o.order_id) AS total_orders,
        SUM(CASE WHEN o.status = 'Cancelled' THEN 1 ELSE 0 END) AS cancelled_orders
    FROM customers c
    INNER JOIN orders o ON c.customer_id = o.customer_id
    GROUP BY c.referral_source
)
SELECT
    referral_source,
    total_orders,
    cancelled_orders,
    ROUND((cancelled_orders * 100.0 / total_orders), 2) AS cancellation_rate
FROM ref_order_summary;

-- Q28: Cohort analysis — % of each signup-month cohort placing a 2nd order within 60 days
-- (measured from each customer's FIRST ORDER date, not signup date)
WITH cohort AS (
    SELECT
        c.customer_id,
        c.full_name,
        DATE_TRUNC('month', c.signup_date) AS signup_month,
        c.signup_date,
        ROW_NUMBER() OVER (PARTITION BY c.customer_id ORDER BY o.order_date) AS order_num,
        o.order_date,
        LEAD(o.order_date, 1) OVER (PARTITION BY c.customer_id ORDER BY o.order_date) AS next_order_date
    FROM customers c
    LEFT JOIN orders o ON c.customer_id = o.customer_id
),
first_orders AS (
    SELECT
        customer_id,
        full_name,
        signup_month,
        signup_date,
        order_date,
        next_order_date,
        (next_order_date::date - order_date::date) AS days_btw_1st_and_2nd_order
    FROM cohort
    WHERE order_num = 1
),
cohort_summary AS (
    SELECT
        signup_month,
        COUNT(*) AS customers_signed_up,
        SUM(CASE WHEN days_btw_1st_and_2nd_order <= 60 THEN 1 ELSE 0 END) AS repeat_within_60_days
    FROM first_orders
    GROUP BY signup_month
)
SELECT
    signup_month,
    customers_signed_up,
    repeat_within_60_days,
    ROUND(
        (repeat_within_60_days * 100.0 / NULLIF(customers_signed_up, 0)),
        2
    ) AS pct_repeat_within_60_days
FROM cohort_summary
ORDER BY signup_month;

-- Q29: Low-stock, high-velocity products (restock priority list)
WITH last_90_days_unit_sales_summary AS (
    SELECT
        oi.product_id,
        SUM(oi.quantity) AS total_sold_in_90_days
    FROM orders o
    INNER JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.order_date >= (SELECT MAX(order_date) FROM orders) - INTERVAL '90 days'
    GROUP BY oi.product_id
),
ntile_summary AS (
    SELECT
        product_id,
        total_sold_in_90_days,
        NTILE(4) OVER (ORDER BY total_sold_in_90_days DESC) AS quartile
    FROM last_90_days_unit_sales_summary
)
SELECT
    p.product_id,
    p.product_name,
    ns.total_sold_in_90_days,
    ns.quartile,
    p.stock_quantity
FROM ntile_summary ns
INNER JOIN products p ON ns.product_id = p.product_id
WHERE ns.quartile = 1 AND p.stock_quantity < 20;

-- Q30: Customer lifetime value (CLV) segments — Bronze/Silver/Gold via NTILE
WITH customer_payment_summary AS (
    SELECT
        c.customer_id,
        c.full_name,
        COALESCE(SUM(p.amount), 0) AS total_payment
    FROM customers c
    LEFT JOIN orders o ON c.customer_id = o.customer_id
    LEFT JOIN payments p ON o.order_id = p.order_id AND p.status = 'Successful'
    GROUP BY c.customer_id, c.full_name
),
customer_segment AS (
    SELECT
        customer_id,
        full_name,
        total_payment,
        NTILE(3) OVER (ORDER BY total_payment DESC) AS segment
    FROM customer_payment_summary
)
SELECT
    customer_id,
    full_name,
    total_payment,
    CASE
        WHEN segment = 1 THEN 'Gold'
        WHEN segment = 2 THEN 'Silver'
        ELSE 'Bronze'
    END AS clv_segment
FROM customer_segment;
