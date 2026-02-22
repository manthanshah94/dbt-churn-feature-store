-- ============================================================
-- CUSTOMER CHURN PREDICTION FEATURE STORE
-- Ready to plug directly into scikit-learn / XGBoost
-- ============================================================
with customer_orders as (
    select
        customer_id,

        -- RFM FEATURES (classic ML churn signals)
        count(order_id)                             as frequency,
        sum(amount)                                 as monetary_total,
        round(avg(amount), 2)                       as monetary_avg,
        max(order_date)                             as last_order_date,
        min(order_date)                             as first_order_date,
        datediff('day',
            max(order_date),
            current_date)                           as recency_days,

        -- ORDER BEHAVIOR FEATURES
        count(case when is_returned
              then 1 end)                           as total_returns,
        round(
            count(case when is_returned
                  then 1 end) * 1.0
            / nullif(count(order_id), 0)
        , 2)                                        as return_rate,
        round(avg(quantity), 2)                     as avg_order_quantity,
        max(amount)                                 as largest_order_amount,

        -- PRODUCT PREFERENCE FEATURES
        count(distinct category)                    as unique_categories_purchased,
        sum(case when price_tier = 'premium'
            then 1 else 0 end)                      as premium_purchases,
        sum(case when price_tier = 'budget'
            then 1 else 0 end)                      as budget_purchases,

        -- TIME-BASED FEATURES
        datediff('day',
            min(order_date),
            max(order_date))                        as customer_lifespan_days,
        round(
            count(order_id) * 1.0 /
            nullif(datediff('day',
                min(order_date),
                max(order_date)), 0)
        , 4)                                        as order_velocity

    from {{ ref('int_customer_orders') }}
    group by customer_id
),

customer_events as (
    select * from {{ ref('int_customer_events') }}
),

customers as (
    select * from {{ ref('stg_customers') }}
)

-- FINAL FEATURE TABLE
select
    -- IDENTIFIERS
    c.customer_id,
    c.full_name,
    c.membership_tier,
    c.city,
    c.state,
    c.days_since_signup,

    -- RFM FEATURES
    coalesce(o.recency_days, 999)               as recency_days,
    coalesce(o.frequency, 0)                    as purchase_frequency,
    coalesce(o.monetary_total, 0)               as total_spent,
    coalesce(o.monetary_avg, 0)                 as avg_order_value,

    -- ORDER BEHAVIOR
    coalesce(o.total_returns, 0)                as total_returns,
    coalesce(o.return_rate, 0)                  as return_rate,
    coalesce(o.avg_order_quantity, 0)           as avg_order_quantity,
    coalesce(o.largest_order_amount, 0)         as largest_order_amount,
    coalesce(o.customer_lifespan_days, 0)       as customer_lifespan_days,
    coalesce(o.order_velocity, 0)               as order_velocity,

    -- PRODUCT AFFINITY
    coalesce(o.unique_categories_purchased, 0)  as unique_categories_purchased,
    coalesce(o.premium_purchases, 0)            as premium_purchases,
    coalesce(o.budget_purchases, 0)             as budget_purchases,
    case
        when coalesce(o.premium_purchases,0)
           > coalesce(o.budget_purchases,0)     then true
        else false
    end                                          as is_premium_buyer,

    -- BEHAVIORAL / ENGAGEMENT FEATURES
    coalesce(e.total_engagement_score, 0)       as total_engagement_score,
    coalesce(e.total_page_views, 0)             as total_page_views,
    coalesce(e.total_product_views, 0)          as total_product_views,
    coalesce(e.total_add_to_carts, 0)           as total_add_to_carts,
    coalesce(e.browse_to_cart_ratio, 0)         as browse_to_cart_ratio,
    coalesce(e.unique_categories_browsed, 0)    as unique_categories_browsed,
    coalesce(e.days_since_last_browse, 999)     as days_since_last_browse,

    -- CHURN RISK SIGNALS (engineered flags for ML)
    case
        when coalesce(o.recency_days, 999) > 60    then true
        else false
    end                                          as is_inactive_60d,
    case
        when coalesce(o.recency_days, 999) > 30
         and coalesce(e.days_since_last_browse,999) > 30
                                                then true
        else false
    end                                          as is_disengaged,
    case
        when coalesce(o.return_rate, 0) > 0.3   then true
        else false
    end                                          as is_high_returner,
    case
        when coalesce(o.order_velocity, 0) = 0
         and coalesce(o.recency_days, 999) > 45 then true
        else false
    end                                          as is_one_and_done

from customers c
left join customer_orders o
    on c.customer_id = o.customer_id
left join customer_events e
    on c.customer_id = e.customer_id