select
    order_id::number(10, 0) as order_id,
    customer_id::number(10, 0) as customer_id,
    order_date::date as order_date,
    lower(trim(status)) as status,
    amount::number(10, 2) as amount
from {{ ref('orders') }}
