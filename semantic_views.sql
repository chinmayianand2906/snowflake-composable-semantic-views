USE ROLE ACCOUNTADMIN;

CREATE DATABASE IF NOT EXISTS SEMANTIC_DB;

USE DATABASE SEMANTIC_DB;

USE SCHEMA PUBLIC;

USE WAREHOUSE BI_WH;

ALTER SESSION SET QUERY_TAG = 'SEMANTIC_VIEW_PROJECT';

SELECT
    CURRENT_DATABASE(),
    CURRENT_SCHEMA(),
    CURRENT_WAREHOUSE(),
    CURRENT_ROLE

CREATE TABLE DIM_ACCOUNTS (
    ACCOUNT_ID NUMBER PRIMARY KEY,
    ACCOUNT_NAME VARCHAR(100),
    INDUSTRY VARCHAR(50),
    REGION VARCHAR(20)
);

CREATE TABLE FCT_SALES (
    SALE_ID NUMBER PRIMARY KEY,
    ACCOUNT_ID NUMBER,
    AMOUNT NUMBER(12,2),
    FOREIGN KEY (ACCOUNT_ID)
        REFERENCES DIM_ACCOUNTS(ACCOUNT_ID)
);

CREATE TABLE FCT_MARKETING (
    CAMPAIGN_ID NUMBER PRIMARY KEY,
    ACCOUNT_ID NUMBER,
    SPEND NUMBER(12,2),
    FOREIGN KEY (ACCOUNT_ID)
        REFERENCES DIM_ACCOUNTS(ACCOUNT_ID)
);

SHOW TABLES IN SEMANTIC_DB.PUBLIC;

INSERT INTO DIM_ACCOUNTS
VALUES
    (1, 'Alpha Technologies', 'Technology', 'US'),
    (2, 'Beta Finance', 'Finance', 'US'),
    (3, 'Gamma Technologies', 'Technology', 'EU'),
    (4, 'Delta Finance', 'Finance', 'EU');

INSERT INTO FCT_SALES
VALUES
    (101, 1, 60000),
    (102, 1, 40000),
    (103, 2, 50000),
    (104, 3, 25000),
    (105, 4, 25000);

INSERT INTO FCT_MARKETING
VALUES
    (201, 1, 5000),
    (202, 1, 3000),
    (203, 2, 2000),
    (204, 3, 5000),
    (205, 4, 1000);

SELECT * FROM DIM_ACCOUNTS;

SELECT * FROM FCT_SALES;

SELECT * FROM FCT_MARKETING;

CREATE OR REPLACE SEMANTIC VIEW SV_ACCOUNT_DIM
    TABLES (
        accounts AS DIM_ACCOUNTS
        PRIMARY KEY (ACCOUNT_ID)
    )
    DIMENSIONS (
        accounts.d_account_name AS ACCOUNT_NAME,
        accounts.d_industry AS INDUSTRY,
        accounts.d_region AS REGION
    )
    METRICS (
        accounts.m_account_count AS COUNT(ACCOUNT_ID)
    );

SELECT *
FROM SEMANTIC_VIEW(
    SV_ACCOUNT_DIM
    DIMENSIONS accounts.d_region
    METRICS accounts.m_account_count
);
SHOW SEMANTIC VIEWS;

DESC SEMANTIC VIEW SV_ACCOUNT_DIM;

CREATE OR REPLACE SEMANTIC VIEW SV_SALES
    IMPORTS (SV_ACCOUNT_DIM)
    TABLES (
        sales AS FCT_SALES
        PRIMARY KEY (SALE_ID)
    )
    RELATIONSHIPS (
        sales_to_accounts AS
        sales (ACCOUNT_ID) REFERENCES accounts
    )
    METRICS (
        sales.m_total_revenue AS SUM(AMOUNT)
    );

SELECT *
FROM SEMANTIC_VIEW(
    SV_SALES
    DIMENSIONS accounts.d_region
    METRICS
        sales.m_total_revenue,
        accounts.m_account_count
);

CREATE OR REPLACE SEMANTIC VIEW SV_MARKETING
    IMPORTS (SV_ACCOUNT_DIM)
    TABLES (
        marketing AS FCT_MARKETING
        PRIMARY KEY (CAMPAIGN_ID)
    )
    RELATIONSHIPS (
        marketing_to_accounts AS
        marketing (ACCOUNT_ID) REFERENCES accounts
    )
    METRICS (
        marketing.m_total_spend AS SUM(SPEND)
    );
SELECT *
FROM SEMANTIC_VIEW(
    SV_MARKETING
    DIMENSIONS accounts.d_region
    METRICS
        marketing.m_total_spend,
        accounts.m_account_count
);

CREATE OR REPLACE SEMANTIC VIEW SV_COMBINED
    IMPORTS (SV_SALES, SV_MARKETING);
SELECT *
FROM SEMANTIC_VIEW(
    SV_COMBINED
    DIMENSIONS accounts.d_industry
    METRICS
        sales.m_total_revenue,
        marketing.m_total_spend,
        accounts.m_account_count
);
SHOW SEMANTIC VIEWS;

SELECT "name", "imports", "updated_on"
FROM TABLE(RESULT_SCAN(LAST_QUERY_ID()));


CREATE OR REPLACE SEMANTIC VIEW SV_ACCOUNT_DIM
    TABLES (
        accounts AS DIM_ACCOUNTS
        PRIMARY KEY (ACCOUNT_ID)
    )
    DIMENSIONS (
        accounts.d_account_name AS ACCOUNT_NAME,
        accounts.d_industry AS INDUSTRY,
        accounts.d_region AS
            CASE
                WHEN REGION = 'EU' THEN 'EMEA'
                ELSE REGION
            END
    )
    METRICS (
        accounts.m_account_count AS COUNT(ACCOUNT_ID)
    );

SELECT *
FROM SEMANTIC_VIEW(
    SV_SALES
    DIMENSIONS accounts.d_region
    METRICS sales.m_total_revenue
);

SELECT *
FROM SEMANTIC_VIEW(
    SV_COMBINED
    DIMENSIONS accounts.d_region
    METRICS
        sales.m_total_revenue,
        marketing.m_total_spend
);

SELECT * FROM DIM_ACCOUNTS;

SHOW SEMANTIC VIEWS;

SELECT "name", "updated_on"
FROM TABLE(RESULT_SCAN(LAST_QUERY_ID()));

CREATE OR REPLACE SEMANTIC VIEW SV_SUBSET
    IMPORTS (
        SV_ACCOUNT_DIM
        DIMENSIONS (accounts.d_account_name)
    );

SELECT *
FROM SEMANTIC_VIEW(
    SV_SUBSET
    DIMENSIONS accounts.d_account_name
);

SELECT *
FROM SEMANTIC_VIEW(
    SV_SUBSET
    DIMENSIONS accounts.d_region
);

DESC SEMANTIC VIEW SV_SUBSET;

SELECT *
FROM SEMANTIC_DB.INFORMATION_SCHEMA.SEMANTIC_VIEW_IMPORTS;
SELECT
    SEMANTIC_VIEW_NAME AS IMPORTING_VIEW,
    IMPORTED_SEMANTIC_VIEW_NAME AS SOURCE_VIEW,
    CASE
        WHEN DIMENSIONS_SELECTION IS NULL
         AND METRICS_SELECTION IS NULL
         AND FACTS_SELECTION IS NULL
        THEN 'FULL IMPORT'
        ELSE 'SELECTIVE IMPORT'
    END AS IMPORT_TYPE
FROM SEMANTIC_DB.INFORMATION_SCHEMA.SEMANTIC_VIEW_IMPORTS
ORDER BY SOURCE_VIEW, IMPORTING_VIEW;

ALTER WAREHOUSE BI_WH SUSPEND;