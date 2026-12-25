-- Who leaves and who brings money, by what is known on the first day.
with rates as (
    select policy_id, count(*) as renewals_faced, sum((year_result = 'ended')::int) as ended
    from {{ ref('fct_policy_year') }} where year_result in ('ended', 'renewed') group by policy_id
),
joined as (
    select p.*, v.earned_premium, v.claims_cost, v.claims_cost_capped, v.years_covered, coalesce(r.renewals_faced, 0) as renewals_faced, coalesce(r.ended, 0) as ended
    from {{ ref('fct_policy_value') }} v join {{ ref('dim_policy') }} p using (policy_id) left join rates r using (policy_id)
)
select
    case when grouping(channel) = 0 then 'Channel' when grouping(tenure_group) = 0 then 'Tenure' when grouping(payment) = 0 then 'Payment'
         when grouping(age_group) = 0 then 'Age' when grouping(vehicle) = 0 then 'Vehicle' when grouping(area) = 0 then 'Area' else 'All' end as grouped_by,
    coalesce(channel, tenure_group, payment, age_group, vehicle, area, 'All') as group_name,
    count(*) as policies,
    sum(ended) / sum(renewals_faced) as lapse_rate,
    sum(claims_cost) / sum(earned_premium) as loss_ratio,
    sum(earned_premium - claims_cost_capped) / sum(years_covered) as margin_per_year_capped
from joined
group by grouping sets ((channel), (tenure_group), (payment), (age_group), (vehicle), (area), ())
