# Naming Conventions

# Model Prefixes
| Prefix | Meaning      |
|--------|--------------|
| stg_   | staging      |
| int_   | intermediate |
| dim_   | dimension    |
| fct_   | fact         |
| mart_  | BI aggregate |

# Column Standards
## IDs
Use:
_id
Examples:
- user_id
- bet_id
- event_id

# Timestamp Standards
Suffix:
_at
Examples:
- placed_at
- created_at
- signup_at

# Flags
Suffix:
_flag
Examples:
- settled_bet_flag
- fraud_flag

# Percentages
Suffix:
_pct
Examples:
- hold_pct
- win_rate
- retention_pct