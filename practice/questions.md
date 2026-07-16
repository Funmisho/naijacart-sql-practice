# NaijaCart SQL Practice — Question Set

Schema recap: `customers`, `products`, `orders`, `order_items`, `payments`, `reviews`.
An order can have multiple order_items (many products per order). Every order has exactly
one payment. Reviews are tied to a specific product + customer, not every order has one.

Work through these roughly in order — they build on each other. Try each one yourself
before checking the hint. No solutions included on purpose; ask if you get stuck or want
your answer checked.

---

## Level 1 — Warm-up (SELECT, WHERE, ORDER BY, basic functions)

1. List all customers from Lagos, ordered by signup date (most recent first).
2. Find all products in the "Phones & Tablets" category priced above ₦100,000.
3. How many orders have a status of 'Cancelled'?
4. List the 10 most expensive products with their category.
5. Find all reviews with a rating of 1 or 2 (the unhappy customers).

## Level 2 — Aggregation (GROUP BY, HAVING, COUNT/SUM/AVG)

6. What's the total revenue (sum of `amount`) from successful payments only?
7. How many orders has each customer placed? Show customer name + order count, highest first.
8. What's the average rating per product? Only include products with at least 5 reviews.
9. Which state has the most customers?
10. What's the average order value (via order_items: quantity × unit_price) per payment provider?

## Level 3 — Joins (INNER, LEFT, multi-table)

11. List each order along with the customer's name and city.
12. Find customers who have never placed an order (LEFT JOIN + IS NULL, or a different approach — try both).
13. For each product, show total quantity ever sold across all order_items — including products that have never sold a single unit.
14. List the top 5 products by total revenue (quantity × unit_price, summed across order_items).
15. Show each order with its item count and total order value, alongside the payment status for that order.

## Level 4 — Subqueries & CTEs

16. Find customers whose total spend (sum of successful payments) is above the average total spend across all customers.
17. Using a CTE, rank products within each category by total revenue.
18. Find the most recent order for each customer (one row per customer).
19. Which products have never been reviewed?
20. Find customers who ordered from at least 3 different product categories.

## Level 5 — Window functions

21. For each customer, calculate a running total of their spend over time, ordered by payment date.
22. Rank customers by total spend within their state (RANK vs DENSE_RANK — try both, notice the difference).
23. For each order, show the days since that customer's *previous* order (LAG).
24. Calculate each product's revenue as a percentage of its category's total revenue.
25. Find the month-over-month change in total revenue (using DATE_TRUNC + LAG).

## Level 6 — Real-world messiness (this is where it gets interesting)

26. Some payments are 'Failed' or 'Pending' but the order status is 'Delivered' — find these inconsistent records. (In a real business, this is exactly the kind of data-quality bug you'd flag to engineering.)
27. Calculate the cancellation rate by referral source — does one acquisition channel produce worse customers?
28. Build a simple cohort analysis: group customers by signup month, then track what % of each cohort placed a second order within 60 days.
29. Identify products where stock_quantity is low (<20) but they're still selling well (top 25% by units sold in the last 90 days of data) — a restock priority list.
30. Write a query that calculates customer lifetime value (CLV) segments: Bronze/Silver/Gold based on total successful payment amount, using NTILE or CASE with percentile cutoffs.

---

### Tips as you go
- `EXPLAIN ANALYZE` in front of any query shows you the query plan — worth getting used to reading this early.
- Since `payments.status` isn't always 'Successful', most revenue questions should filter on that — it's a deliberate trap in the dataset, mirroring real messy data.
- Money is in Naira (₦), stored as plain NUMERIC — no currency formatting logic baked in on purpose.
