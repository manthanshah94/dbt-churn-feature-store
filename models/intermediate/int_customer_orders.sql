-- Join orders with product details, exclude anomalous orders
select
    o.order_id,
    o.customer_id,
    o.order_date,
    o.quantity,
    o.amount,
    o.status,
    o.days_since_order,
    o.is_anomalous,
    p.product_name,
    p.category,
    p.price_tier,
    p.unit_price,
    -- derived fields
    round(o.amount / nullif(o.quantity, 0), 2)  as avg_unit_price_paid,
    case
        when o.status = 'returned'              then true
        else false
    end                                          as is_returned
from {{ ref('stg_orders') }} o
left join {{ ref('stg_products') }} p
    on o.product_id = p.product_id
where o.is_anomalous = false  -- filter out bad data