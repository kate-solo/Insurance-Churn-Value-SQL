-- The answer key for the Power BI report: every measure in total and under five filters.
{% set filters = [
    ("Total", "true"), ("Channel = Broker", "channel = 'Broker'"), ("Payment = Half-yearly", "payment = 'Half-yearly'"),
    ("Tenure = Year 5 or later", "tenure_group = '3 Year 5 or later'"), ("Vehicle = Motorbike", "vehicle = 'Motorbike'"),
    ("Channel = Agent and Area = Urban", "channel = 'Agent' and area = 'Urban'")] %}
{% for name, condition in filters %}
select '{{ name }}' as filter_name, v.*, y.* from (
    select count(*) as "Policies", sum(has_left::int)::int as "Leavers", avg(lost_money::int) filter (where has_left) as "Leavers Who Lost Money %",
        avg(lost_money::int) filter (where not has_left) as "Stayers Who Lost Money %", sum(claims_cost) / sum(earned_premium) as "Loss Ratio",
        sum(margin) filter (where has_left) as "Leavers Margin EUR", sum(earned_premium - claims_cost_capped) / sum(years_covered) as "Margin per Year EUR (capped)"
    from {{ ref('fct_policy_value') }} join {{ ref('dim_policy') }} using (policy_id) where {{ condition }}) v,
    (select sum((year_result = 'ended')::int) / count(*) as "Lapse Rate"
    from {{ ref('fct_policy_year') }} join {{ ref('dim_policy') }} using (policy_id) where year_result in ('ended', 'renewed') and {{ condition }}) y
{{ "union all" if not loop.last }}
{% endfor %}
