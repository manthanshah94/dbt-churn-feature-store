select
    customer_id,
    event_type,
    category,
    cast(event_date as date)        as event_date,
    event_count,
    -- classify engagement level per event
    case
        when event_type = 'add_to_cart'   then 3
        when event_type = 'product_view'  then 2
        when event_type = 'page_view'     then 1
        else 0
    end                             as engagement_score
from main.raw_events
where customer_id is not null