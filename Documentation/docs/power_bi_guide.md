# Power BI Guide

## Page 1 — Executive Overview
Subtitle: An executive overview of revenue, order trends, customer reach, product performance, and delivery outcomes.

Visuals: Total Sales, Average Order Value, Total Orders, Total Customers and On-Time Delivery Rate cards; Monthly Sales Trend line chart; On-Time vs Late Deliveries donut; Revenue by Product Category bar chart; Order Month and Delivery Status slicers.

## Page 2 — Product & Category Analysis
Subtitle: An analysis of product category revenue, sales volume, average product prices, and category-wise contribution to overall revenue.

Visuals: Total Category Revenue, Items Sold and Average Category/Product Price cards; Revenue by Product Category; Top Categories by Items Sold; Revenue Contribution donut with Top 10 categories and Others.

## Page 3 — Customer & Delivery Analysis
Subtitle: Customer purchasing behavior, geographic performance, and delivery efficiency.

Visuals: Total Customers, Total Customer Orders, Total Customer Product Spend, Average Delivery Time and On-Time Delivery Rate cards; Customer Spending by State; Top 10 Cities by Customer Orders; Order Delivery Status Distribution; Customer State and Delivery Status slicers.

## Top 10 vs Others
Use a category-level grouping field or dimension for the donut legend. Do not use a measure that returns a category label without a single category context. Rank categories using a consistent metric such as total revenue. Use the group field as the legend and revenue as values. Confirm the donut segments sum to the total revenue in the same filter context and that each non-top-ten category is included once in Others.

## Formatting and validation
- Use consistent titles, subtitles, colors and alignment.
- Sort ranking charts descending.
- Format percentages as percentages, days as decimal values and currency consistently.
- Put secondary metrics in tooltips rather than mixing unrelated measures on an axis.
- Test slicers and visual interactions.
- Refresh the PBIX and reconcile KPIs against SQL before sharing.
