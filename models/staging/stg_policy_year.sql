-- One row per policy and insurance year, with what really happened to that year.
-- A renewal that was cancelled on its first day is still a row in the file, with a full premium and no claims. It is marked "never started".
with source as (
    select *, row_number() over (partition by policy_id order by year_start) as year_no
    from '{{ var("data_dir") }}/policies.parquet'
)
select
    policy_id, year_no, contract_start, year_start, year_end, age_group, channel_code, payment_code, vehicle_code, area_code,
    policies_cancelled, ended_on, premium, claims_cost, claims,
    greatest(date_diff('year', contract_start, year_start), 0) as tenure_years,
    case when ended_on <= year_start then 'never started'
         when year_end > date '{{ var("observed_until") }}' then 'still running'
         when ended_on <= year_end then 'ended'
         else 'renewed' end as year_result,
    greatest(date_diff('day', year_start, least(year_end, coalesce(ended_on, year_end), date '{{ var("observed_until") }}')), 0) as days_covered,
    premium * days_covered / date_diff('day', year_start, year_end) as earned_premium
from source
