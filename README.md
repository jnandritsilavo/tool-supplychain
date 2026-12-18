# Automated Supplier Performance Analyzer

Turn supplier evaluation from subjective judgment into data-driven decisions.

## Overview

The Automated Supplier Performance Analyzer is a business intelligence solution built on a relational database. It aggregates transactional data from purchase orders, quality controls and incident reports and calculates objective, up-to-date performance scores for each supplier.

Organizations that manage many suppliers often spend a large share of procurement time on manual evaluations that are prone to bias and inconsistency. This project automates the evaluation pipeline so that performance metrics are objective, comparable over time and available on demand.

## Features

### Scoring

- Weighted performance score: punctuality (30%), quality (35%), incident management (20%) and price stability (15%).
- Automatic grade from A to F.
- Historical trend tracking with period-over-period comparison.

### Monitoring

- Supplier ranking by overall score.
- Active order tracking with delay detection.
- Quality conformity rates and defect categorization.
- Financial impact analysis of incidents.

### Alerts

- Notifications for late deliveries, tiered by severity.
- Performance degradation warnings.
- Configurable thresholds and incident escalation tracking.

### Reporting

- Supplier comparison matrices.
- Quality trend analysis.
- Delivery punctuality statistics.
- Incident resolution time tracking and reports for custom date ranges.

### Incident management

- Structured problem documentation.
- Root cause analysis and corrective action tracking.
- Financial impact quantification.

### Database automation and integrity

- Stored procedures for performance calculations.
- Triggers that compute delays and resolution times.
- Views and indexes for fast analytics on large volumes.
- Foreign keys with cascade rules, check constraints, unique constraints on business identifiers and computed columns for derived metrics.

## Database schema

| Table | Purpose |
|---|---|
| `suppliers` | Master supplier registry (status, category, certification) |
| `purchase_orders` | Order lifecycle: delivery dates, delays, amounts |
| `order_items` | Line items: quantities, pricing, received and rejected |
| `quality_controls` | Reception inspections: pass/fail rates, defect categories |
| `incidents` | Problem tracking: severity, resolution time, financial impact |
| `performance_metrics` | Calculated KPIs: scores, grades, aggregated statistics |
| `alerts` | Alert types, severity levels, acknowledgment |
| `performance_weights` | Customizable weights for each scoring criterion |

Main relationships: a supplier has many purchase orders, incidents, performance metrics and alerts. A purchase order has many order items and many quality controls.

The full entity-relationship diagram is in [database_diagram.md](database_diagram.md).

## Installation

### Requirements

- MySQL 8.0 or later
- A database client (MySQL Workbench, command line)
- About 100 MB of storage for the initial schema

The repository currently provides the MySQL script. PostgreSQL and SQL Server versions are planned.

### Quick start

1. Clone the repository.

```bash
git clone https://github.com/jnandritsilavo/tool-supplychain.git
cd tool-supplychain
```

2. Run the script.

```bash
mysql -u root -p < supplier_performance_mysql.sql
```

3. Verify the installation.

```sql
-- Check table creation (expected: 9 tables)
SELECT COUNT(*) FROM information_schema.tables
WHERE table_schema = 'supplier_performance_db'
  AND table_type = 'BASE TABLE';

-- Check view creation (expected: 3 views)
SELECT COUNT(*) FROM information_schema.views
WHERE table_schema = 'supplier_performance_db';

-- Verify default weights (expected: 4 rows)
SELECT * FROM performance_weights;
```

## Usage

### Register a supplier

```sql
INSERT INTO suppliers (supplier_code, company_name, category, status, registration_date)
VALUES ('SUP001', 'Acme Electronics Corp', 'Electronics', 'active', '2024-01-15');
```

### Create a purchase order

```sql
INSERT INTO purchase_orders (order_number, supplier_id, order_date, expected_delivery_date, total_amount)
VALUES ('PO-2024-001', 1, '2024-11-01', '2024-11-15', 25000.00);
```

### Record a quality control

```sql
INSERT INTO quality_controls (order_id, control_date, items_inspected, items_passed, items_failed, severity)
VALUES (1, '2024-11-16', 100, 97, 3, 'minor');
```

### Calculate performance metrics and generate alerts

```sql
CALL sp_calculate_supplier_performance(1, '2024-01-01', '2024-11-22');
CALL sp_generate_alerts();
```

### View the ranking

```sql
SELECT supplier_code, company_name, overall_performance_score, performance_grade,
       on_time_delivery_rate, quality_conformity_rate, performance_rank
FROM v_supplier_ranking
LIMIT 10;
```

## Configuration

Adjust the weight of a scoring criterion:

```sql
UPDATE performance_weights
SET weight_percentage = 40.00
WHERE criteria_name = 'quality_conformity';
```

To customize alert thresholds, modify the stored procedure `sp_generate_alerts()`:

- Delay thresholds (default: 3 days for a warning, 7 days for critical).
- Performance score threshold (default: a score below 70 triggers an alert).
- Incident severity escalation rules.

## Performance considerations

- Indexes are pre-configured on all foreign keys and frequently filtered columns.
- Consider partitioning `purchase_orders` by year beyond 100,000 records.
- Define a retention policy for alerts and old performance metrics.
- Schedule `sp_calculate_supplier_performance()` nightly for all suppliers.

## Roadmap

- [ ] PostgreSQL and SQL Server scripts
- [ ] Machine learning module for predictive failure detection
- [ ] REST API layer for third-party integrations
- [ ] Interactive web dashboard
- [ ] Email and Slack notifications
- [ ] Multi-language support

## Contributing

1. Fork the repository.
2. Create a feature branch.
3. Commit your changes.
4. Push the branch and open a pull request.

Please make sure SQL scripts include appropriate test data.

## Author

Jean Narivelo - [LinkedIn](https://www.linkedin.com/in/jnarivelo/)

## License

Released under the MIT License. See [LICENSE](LICENSE).
