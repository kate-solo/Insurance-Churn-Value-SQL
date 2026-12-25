-- Same question at the same length of cover, because a longer history has more time to lose or to make money.
select
    coalesce(length, 'All') as length_of_cover, has_left,
    count(*) as policies,
    avg(lost_money::int) as share_lost_money,
    avg((claims_cost > 0.75 * earned_premium)::int) as share_lost_money_after_25pct_costs,
    sum(claims_cost) / sum(earned_premium) as loss_ratio,
    sum(claims_cost_capped) / sum(earned_premium) as loss_ratio_capped,
    median(margin / years_covered) as median_margin_per_year,
    sum(margin) as total_margin
from (select *, case when years_covered < 0.99 then '1 under a year' when years_covered < 1.02 then '2 one year' when years_covered < 1.98 then '3 one to two years'
        when years_covered < 2.02 then '4 two years' else '5 over two years' end as length from {{ ref('fct_policy_value') }})
group by grouping sets ((length, has_left), (has_left))
