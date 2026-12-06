{{ config(materialized='table') }}

SELECT
    ORDER_ID,
    CUSTOMER_ID,
    ORDER_DATE,
    PRODUCT_NAME,
    QUANTITY,
    UNIT_PRICE,
    QUANTITY * UNIT_PRICE AS ORDER_AMOUNT

FROM {{ source('raw', 'ORDERS') }}