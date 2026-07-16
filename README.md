# NaijaCart SQL Practice

A self-contained SQL practice project built on a synthetic Nigerian e-commerce
dataset, "NaijaCart." Built to get back into shape on PostgreSQL after some
time away — joins, aggregation, subqueries, CTEs, and window functions,
working up to real-world-style data quality and business analysis questions.

## Dataset

`schema/naijacart.sql` creates and populates six related tables:

| Table | Rows | Description |
|---|---|---|
| `customers` | 500 | Nigerian customers across 12 cities/states |
| `products` | 36 | Products across 6 categories (Phones & Tablets, Electronics, Fashion, Groceries, Home & Living, Beauty) |
| `orders` | 2,200 | Orders with status: Delivered, Shipped, Processing, Cancelled, Returned |
| `order_items` | ~4,690 | Line items per order |
| `payments` | 2,200 | One payment per order, with provider (Paystack, Flutterwave, Bank Transfer, USSD, Cash on Delivery) and status (Successful, Pending, Failed, Refunded) |
| `reviews` | ~835 | Product reviews, 1–5 star ratings |

The data includes deliberate real-world messiness: some orders marked
"Delivered" with a failed or pending payment, some products with zero
reviews, some customers who never ordered. It's meant to be practiced on,
not just queried cleanly.

## Database Schema Design

Below is the Star Schema architecture used, generated via DBML:

![Database Schema](schema/schema.png)

### Setup

1. Create a database in PostgreSQL (e.g. `naijacart`).
2. Run `schema/naijacart.sql` in full — it drops and recreates all tables,
   so it's safe to re-run from scratch at any time.

```bash
psql -d naijacart -f schema/naijacart.sql
```

Or open it directly in pgAdmin's Query Tool and execute.

## Practice

- [`practice/questions.md`](practice/questions.md) — 30 questions across 6
  levels, from basic `SELECT`/`WHERE` up through cohort analysis and CLV
  segmentation.
- [`practice/solutions.sql`](practice/solutions.sql) — worked solutions,
  refined through review (several early drafts had real bugs — NULL sort
  order with `LEFT JOIN` + `DESC`, join-column mismatches, aggregating at
  the wrong grain — fixed as part of the practice, not hidden from it).

## What this covers

- `INNER`/`LEFT` joins and when a `WHERE` clause silently turns a `LEFT
  JOIN` back into an `INNER JOIN`
- Aggregation grain (aggregating at the wrong level when joining
  one-to-many tables)
- `NULL` sort behavior in Postgres (`NULL` sorts as largest by default —
  a common trap with `LEFT JOIN` + `ORDER BY ... DESC`)
- CTEs vs. subqueries for readability
- Window functions: `RANK`, `DENSE_RANK`, `NTILE`, `LAG`, `LEAD`, running
  totals, percent-of-category calculations
- Cohort analysis and CLV segmentation
- Spotting data-quality issues directly in SQL (inconsistent order/payment
  status combinations)

## Tools

PostgreSQL, pgAdmin.
