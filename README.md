# Snowflake Composable Semantic Views

## Overview

This project demonstrates composable semantic views in Snowflake, focusing on reusable business definitions, semantic view dependencies, late binding, selective imports and dependency impact analysis.

## Technologies Used

- Snowflake
- SQL
- Git and GitHub

## Architecture

```text
           SV_ACCOUNT_DIM
           /     |      \
          /      |       \
    SV_SALES  SV_SUBSET  SV_MARKETING
          \              /
           \            /
            SV_COMBINED
```

## Physical Tables

- DIM_ACCOUNTS — Account information
- FCT_SALES — Sales transactions
- FCT_MARKETING — Marketing expenditure

## Semantic Views

| Semantic View | Purpose |
|---|---|
| SV_ACCOUNT_DIM | Shared business dimensions and account metrics |
| SV_SALES | Sales revenue analytics |
| SV_MARKETING | Marketing expenditure analytics |
| SV_COMBINED | Combined sales and marketing analytics |
| SV_SUBSET | Selective dimension imports |

## Key Concepts Implemented

- Reusable semantic definitions
- Full and selective imports
- Diamond dependency architecture
- Late binding
- Automatic propagation of business definition changes
- Dependency impact analysis using INFORMATION_SCHEMA

## Experimental Results

### Combined Analytics

| Industry | Revenue | Marketing Spend | Accounts |
|---|---:|---:|---:|
| Technology | 125000 | 13000 | 2 |
| Finance | 75000 | 3000 | 2 |

### Late Binding

Changing the region definition from EU to EMEA in the shared semantic view automatically propagated to downstream semantic views without modifying the physical tables or recreating downstream views.

### Selective Imports

SV_SUBSET successfully imported the account name dimension while excluding other dimensions.

### Dependency Analysis

Five direct dependency relationships were identified using Snowflake metadata.

## Project Structure

```text
snowflake-composable-semantic-views/
├── semantic_views.sql
├── README.md
└── .gitignore
```

## Execution

Execute semantic_views.sql in a fresh Snowflake project environment with the required privileges, composable semantic view support and an existing BI_WH warehouse.

## Conclusion

Composable semantic views enable centralized business definitions, modular analytics and consistent metrics across business domains. Dependency tracking helps manage downstream impact before modifying shared semantic definitions.