# Limitations and Recommendations

## Limitations
- The dataset is historical, not live.
- It describes one marketplace and should not be generalized to all e-commerce businesses.
- Sales, product revenue, freight, spend and payment values can have different definitions.
- Joining multiple one-to-many tables without aggregation can inflate totals.
- The first or last month may be incomplete.
- Delivery metrics must define which statuses are included.
- City/state and ZIP-prefix data may contain spelling or location inconsistencies.
- The report is descriptive; it does not establish causality or forecast future performance.

## Business recommendations for further investigation
- Review inventory and merchandising for categories with high revenue and item volume.
- Compare high-volume, lower-revenue categories to understand price differences; margin data is not present.
- Investigate delivery performance by state and city.
- Analyze late orders alongside seller, freight and review information in a future iteration.
- Track monthly performance using complete periods and consistent definitions.

## Future technical enhancements
- Build a star schema with Date, Customer, Product, Seller and Geography dimensions.
- Add automated SQL data-quality checks and a refreshable ETL pipeline.
- Add seller, payment method, installment and review-score analysis.
- Add month-over-month/year-over-year measures, drill-through pages and tooltip pages.
