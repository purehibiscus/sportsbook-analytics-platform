# Data Quality Framework
## Overview
Defines quality validation standards across all dbt layers.

# Validation Categories
## 1. Schema Validation
- not_null
- unique
- relationships
- accepted_values

## 2. Business Validation
- payout cannot exceed stake * odds
- negative deposits not allowed
- timestamps cannot be future-dated

## 3. Freshness Validation
- source freshness checks
- delayed ingestion monitoring

# Severity Levels
| Severity  | Meaning           |
|-----------|-------------------|
| error     | Pipeline failure  |
| warn      | Review required   |

# Monitoring
Validation occurs during:
- dbt build
- CI/CD deployment
- scheduled orchestration runs