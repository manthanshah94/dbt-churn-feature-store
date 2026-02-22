select
    product_id,
    product_name,
    coalesce(category, 'Unknown')   as category,
    coalesce(unit_price, 0)         as unit_price,
    coalesce(brand, 'Unknown')      as brand,
    case
        when unit_price >= 200      then 'premium'
        when unit_price >= 50       then 'mid_range'
        else                             'budget'
    end                             as price_tier
from main.raw_products
where product_id != 999  -- exclude unknown/test products