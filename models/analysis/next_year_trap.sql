-- "Will a loss-making customer lose money again?" The file seems to answer yes very strongly. claim_order_check shows why this answer cannot be used.
select a.claims_cost > a.earned_premium as lost_money_this_year, count(*) as policies, sum(b.claims_cost) / sum(b.earned_premium) as loss_ratio_next_year
from {{ ref('fct_policy_year') }} a
join {{ ref('fct_policy_year') }} b on b.policy_id = a.policy_id and b.year_no = a.year_no + 1
where a.year_result = 'renewed' and b.year_result = 'renewed'
group by 1
