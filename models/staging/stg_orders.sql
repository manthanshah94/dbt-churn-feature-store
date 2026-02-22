select
    order_id,
    customer_id,
    product_id,
    quantity,
    amount,
    cast(order_date as date)        as order_date,
    status,
    -- DATA QUALITY FLAG: flag suspicious orders
    case
        when amount > 10000         then true
        when quantity > 50          then true
        when amount <= 0            then true
        else false
    end                             as is_anomalous,
    datediff('day',
        cast(order_date as date),
        current_date)               as days_since_order
from main.raw_orders
where order_id is not null