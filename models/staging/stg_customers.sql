select
    customer_id::number(10, 0) as customer_id,
    trim(first_name) as first_name,
    trim(last_name) as last_name,
    lower(trim(email)) as email
from {{ ref('customers') }}
