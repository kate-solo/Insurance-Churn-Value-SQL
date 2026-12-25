-- One row per policy: everything it paid and cost while it was covered. Years are added up because the file does not keep
-- claims in the right year (see claim_order_check).
select
    policy_id,
    coalesce(any_value(ended_on) <= date '{{ var("observed_until") }}', false) as has_left,
    bool_or(policies_cancelled > 0) as customer_cancelled_any,
    sum(days_covered) / 365.25 as years_covered,
    sum(earned_premium) as earned_premium,
    sum(claims) as claims,
    sum(claims_cost) as claims_cost,
    sum(least(claims_cost, 3000)) as claims_cost_capped,
    sum(earned_premium) - sum(claims_cost) as margin,
    sum(claims_cost) > sum(earned_premium) as lost_money
from {{ ref('stg_policy_year') }}
group by policy_id
having sum(days_covered) > 0
