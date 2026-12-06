with customers as (
    select * from {{ ref('stg_customers') }}
),

orders as (
    select * from {{ ref('stg_orders') }}
)

select
    customers.customer_id,
    customers.first_name,
    customers.last_name,
    customers.email,
    count(orders.order_id) as order_count,
    coalesce(
        sum(case when orders.status = 'completed' then orders.amount else 0 end),
        0
    )::number(10, 2) as completed_order_amount
from customers
left join orders
    on customers.customer_id = orders.customer_id
group by
    customers.customer_id,
    customers.first_name,
    customers.last_name,
    customers.email
