-- Aggregate clickstream behavior per customer
select
    customer_id,
    count(*)                                        as total_events,
    sum(event_count)                                as total_event_count,
    sum(case when event_type = 'page_view'
             then event_count else 0 end)           as total_page_views,
    sum(case when event_type = 'product_view'
             then event_count else 0 end)           as total_product_views,
    sum(case when event_type = 'add_to_cart'
             then event_count else 0 end)           as total_add_to_carts,
    sum(engagement_score)                           as total_engagement_score,
    count(distinct category)                        as unique_categories_browsed,
    max(cast(event_date as date))                   as last_event_date,
    datediff('day',
        max(cast(event_date as date)),
        current_date)                               as days_since_last_browse,
    -- browse to cart ratio (signals purchase intent)
    round(
        sum(case when event_type = 'add_to_cart'
                 then event_count else 0 end) * 1.0
        / nullif(sum(case when event_type = 'product_view'
                          then event_count else 0 end), 0)
    , 2)                                            as browse_to_cart_ratio
from {{ ref('stg_events') }}
group by customer_id