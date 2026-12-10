# Dashboard Findings

The values below are observations from the dashboard screenshots and must be rechecked in the final refreshed PBIX.

## Executive Overview
- Total Sales is displayed as approximately $15.74M.
- Average Order Value is displayed as $160.24.
- Total Orders and Total Customers are shown at approximately 98K/95K, depending on the distinct-customer measure.
- Monthly sales rise over much of the displayed period, with fluctuations in late 2017 and 2018.
- On-Time Delivery Rate is displayed as 91.89%.
- The final displayed month is September 2018; check whether it is a partial month before interpreting its decline.

## Product & Category Analysis
- Total Category Revenue is displayed as approximately 13.49M.
- Items Sold is displayed as approximately 112K.
- Average Category/Product Price is displayed as 145.92.
- `health_beauty`, `watches_gifts` and `bed_bath_table` appear among the leading categories by revenue.
- `bed_bath_table` and `health_beauty` rank prominently in item volume.
- The donut groups the leading ten categories individually and the remainder as Others.

## Customer & Delivery Analysis
- Total Customers is displayed at approximately 95K.
- Total Customer Orders is displayed at approximately 98K.
- Total Customer Product Spend is displayed at approximately 13.49M.
- SP (São Paulo) is the largest state contributor in the displayed spend chart, followed by RJ and MG.
- São Paulo and Rio de Janeiro lead the displayed city-order chart.
- Average actual delivery time is displayed as 12.50 days.
- On-Time Delivery Rate is displayed as 91.89%.
- Delivery status shows approximately 89K On Time and 8K Late.

## Interpretation
The visuals suggest that sales/category revenue and customer activity are concentrated among a subset of categories and geographic areas. Most orders in the displayed delivery-status population are classified as on time. These are descriptive observations, not causal conclusions.

Before publishing, confirm currency/unit conventions, whether Total Sales includes freight, the delivery-rate denominator, distinct-customer logic and the final-month completeness.
