# Sportsbook Analytics Lineage Governance
## Overview
This document defines the end-to-end data lineage, governance policies, 
data ownership standards, and transformation lifecycle for the sportsbook analytics platform built with dbt and BigQuery.

The architecture follows a layered Medallion design:
Bronze → Staging → Intermediate → Marts → BI Layer

# 1. Data Lineage Architecture
## Bronze Layer (Raw Sources)
Source system tables ingested directly from operational systems.

### Raw Tables
- bronze_bets
- bronze_users
- bronze_events
- bronze_transactions
- bronze_sessions
- bronze_promotions
- bronze_user_promotions
- bronze_odds_history

Characteristics:
- Immutable raw ingestion
- No business logic
- Minimal transformations
- Audit-safe historical records

# 2. Staging Layer
## Purpose
Standardize raw data into analytics-ready structures.

### Responsibilities
- Type casting
- Null handling
- Standardized naming
- Timestamp normalization
- Lowercase normalization
- Surrogate key generation

### Staging Models
- stg_bets
- stg_users
- stg_events
- stg_transactions
- stg_sessions
- stg_promotions
- stg_user_promotions
- stg_odds_history

# 3. Intermediate Layer
## Purpose
Create reusable enriched business entities.

### Intermediate Models
- int_bets_enriched
- int_user_metrics

### Responsibilities
- Business calculations
- Metric enrichment
- Reusable joins
- Feature engineering
- KPI standardization

# 4. Mart Layer
## Purpose
Provide domain-specific analytics models for BI consumption.

### Domains
- acquisition
- crm
- engagement
- finance
- fraud
- product
- retention
- revenue
- risk
- sportsbook
- trading
- shared

### Shared Dimensions
- dim_users
- dim_events
- dim_dates
- dim_sports
- dim_leagues
- dim_devices
- dim_promotions
- dim_countries

### Core Facts
- fct_bets

# 5. BI Layer
## Tableau Dashboards
- Finance Overview
- Trading Performance
- User Lifecycle Dashboard
- Fraud Monitoring Dashboard
- Revenue Analytics Dashboard
- Sportsbook Operations Dashboard

# 6. Ownership Standards
| Layer         | Owner                 |
|---------------|-----------------------|
| Bronze        | Data Engineering      |
| Staging       | Analytics Engineering |
| Intermediate  | Analytics Engineering |
| Marts         | Domain Analytics Teams|
| Dashboards    | BI Team               |

# 7. Governance Rules
## Naming Conventions
### Fact Tables
Prefix:
fct_
Example:
fct_daily_revenue

### Dimension Tables
Prefix:
dim_
Example:
dim_users

### Intermediate Models
Prefix:
int_
Example:
int_bets_enriched

### Staging Models
Prefix:
stg_
Example:
stg_bets

# 8. Testing Standards
Required tests:
- not_null
- unique
- relationships
- accepted_values

Critical columns:
- IDs
- timestamps
- financial metrics
- status flags

# 9. Data Freshness Standards
| Layer         | SLA           |
|---------------|---------------|
| Staging       | 1 hour        |
| Intermediate  | 2 hours       |
| Marts         | 4 hours       |
| BI Dashboards | Daily refresh |

# 10. Security & Access
## Restricted Data
- transaction amounts
- user-level financial metrics
- fraud indicators

## Access Levels
- Analysts → marts only
- BI users → mart_bi only
- Engineers → full access

# 11. dbt Documentation
Documentation generated via:
dbt docs generate

Served through:
dbt docs serve

# 12. Lineage Tracking
Lineage is automatically managed through:
- ref()
- source()
- exposures
- metrics
dbt DAG visualizations serve as the authoritative lineage graph.


# 13. Production Standards
Production requirements:
- CI/CD validation
- Automated dbt tests
- Source freshness checks
- Documentation coverage
- Model tagging
- Incremental optimization

# 14. Auditability
All marts must support:
- traceability to source
- reproducible metrics
- deterministic transformations
- documented KPI definitions