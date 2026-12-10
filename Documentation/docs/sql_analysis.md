# SQL Analysis Guide

SQL supports database creation, table relationships, data validation and preparation of analytical views.

## Concepts used
- Database/table creation, data types and constraints
- Primary keys, foreign keys and indexes
- Joins and aggregations
- `SUM`, `COUNT`, `AVG`
- `GROUP BY`, `HAVING`, `ORDER BY`
- CTEs and window functions where present in the final query scripts
- Views for reusable reporting datasets

## Business questions
1. What is sales value by month?
2. How many distinct orders and customers are represented?
3. Which categories generate the highest item revenue?
4. Which categories sell the most items?
5. What is average item price by category?
6. Which states contribute the most product spend?
7. Which cities have the highest order counts?
8. What is average delivery duration?
9. What share of delivered orders were on time?

## Grain and join safety
`orders`, `order_items`, `order_payments` and `order_reviews` have different grains. Joining multiple one-to-many tables at raw grain can multiply rows and overstate totals.

Aggregate item, payment and review data separately when needed. Count distinct order IDs for order counts. Use item rows for item counts and item-level revenue. Validate each total against a query at the intended grain.

For every final query/view, document the business question, source tables, join keys, output grain, metric definitions, filters and validation result. This guide does not replace the executable SQL scripts.
