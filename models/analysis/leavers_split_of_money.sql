-- Leavers in two groups: those who brought money and those who cost money.
select lost_money, count(*) as leavers, count(*) / sum(count(*)) over () as share, sum(margin) as total_margin, sum(earned_premium - claims_cost_capped) as total_margin_capped, median(margin / years_covered) as median_margin_per_year
from {{ ref('fct_policy_value') }} where has_left group by lost_money
