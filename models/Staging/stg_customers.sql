{{ config(materialized='table') }}

SELECT
    CUSTOMER_ID,
    UPPER(CUSTOMER_NAME) AS CUSTOMER_NAME,
    EMAIL,
    CITY,
    CREATED_DATE,

    CASE
        WHEN CITY IN ('Chennai', 'Bangalore', 'Hyderabad') THEN 'SOUTH'
        WHEN CITY IN ('Mumbai', 'Delhi') THEN 'WEST_NORTH'
        ELSE 'OTHER'
    END AS CUSTOMER_REGION

FROM {{ source('raw', 'CUSTOMERS') }}