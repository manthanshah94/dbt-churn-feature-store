select
    customer_id,
    full_name,
    lower(email)                    as email,
    city,
    state,
    cast(signup_date as date)       as signup_date,
    membership_tier,
    datediff('day',
        cast(signup_date as date),
        current_date)               as days_since_signup
from main.raw_customers
where customer_id is not null