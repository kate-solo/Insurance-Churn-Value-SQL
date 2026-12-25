-- The four-box decision table. Segments are placed in a box on one half of the policies; the other half shows whether the box holds.
-- Claims are capped at 3,000 euros a year here, so that a handful of very large claims does not decide where a segment lands.
with rates as (
    select policy_id, count(*) as renewals_faced, sum((year_result = 'ended')::int) as ended
    from {{ ref('fct_policy_year') }} where year_result in ('ended', 'renewed') group by policy_id
),
segments as (
    select p.half, p.channel, p.payment, p.tenure_group,
        count(*) as policies,
        sum(r.renewals_faced) as renewals_faced,
        sum(r.ended) / sum(r.renewals_faced) as lapse_rate,
        sum(v.earned_premium - v.claims_cost_capped) / sum(v.years_covered) as margin_per_year
    from {{ ref('fct_policy_value') }} v join {{ ref('dim_policy') }} p using (policy_id) left join rates r using (policy_id)
    group by all
),
average as (
    select half, sum(lapse_rate * renewals_faced) / sum(renewals_faced) as avg_lapse, sum(margin_per_year * policies) / sum(policies) as avg_margin
    from segments group by half
),
boxed as (
    select s.*, case when lapse_rate >= avg_lapse then 'leaves often' else 'stays' end || ', '
        || case when margin_per_year >= avg_margin then 'brings more' else 'brings less' end as box
    from segments s join average using (half)
)
select c.channel, c.payment, c.tenure_group, c.box, c.policies + t.policies as policies,
    c.lapse_rate as lapse_rate_choose, t.lapse_rate as lapse_rate_test, c.margin_per_year as margin_choose, t.margin_per_year as margin_test,
    t.renewals_faced as renewals_test, t.box as box_test,
    c.lapse_rate * c.margin_per_year as money_at_risk_choose, t.lapse_rate * t.margin_per_year as money_at_risk_test
from boxed c join boxed t on t.half = 'test' and c.half = 'choose' and c.channel = t.channel and c.payment = t.payment and c.tenure_group = t.tenure_group
