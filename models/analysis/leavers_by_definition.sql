-- The headline under each way of saying "left". The first line is the trap: most of those rows describe a year that never started.
select '1 Row marked Lapse, as it stands' as definition, count(*) as leavers, avg((claims_cost > premium)::int) as share_lost_money,
    avg((year_result = 'never started')::int) as share_never_started
from {{ ref('stg_policy_year') }} where policies_cancelled > 0
union all
select '2 This policy ended (used here)', count(*), avg(lost_money::int), null from {{ ref('fct_policy_value') }} where has_left
union all
select '3 Customer cancelled any policy', count(*), avg(lost_money::int), null from {{ ref('fct_policy_value') }} where customer_cancelled_any
union all
select '4 This policy stayed', count(*), avg(lost_money::int), null from {{ ref('fct_policy_value') }} where not has_left
