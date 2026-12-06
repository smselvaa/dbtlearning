{{ config(materialized='table') }}

SELECT
    o.ORDER_ID,
    o.ORDER_DATE,
    o.PRODUCT_NAME,
    o.QUANTITY,
    o.UNIT_PRICE,
    o.ORDER_AMOUNT,

    c.CUSTOMER_ID,
    c.CUSTOMER_NAME,
    c.EMAIL,
    c.CITY,
    c.CUSTOMER_REGION

FROM {{ ref('stg_orders') }} o

INNER JOIN {{ ref('stg_customers') }} c
    ON o.CUSTOMER_ID = c.CUSTOMER_ID