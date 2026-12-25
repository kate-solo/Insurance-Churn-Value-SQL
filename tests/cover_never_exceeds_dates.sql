-- Nobody is covered after leaving, before joining, or after the last day of the claims record.
select policy_id from {{ ref('stg_policy_year') }}
group by policy_id
having sum(days_covered) > greatest(date_diff('day', min(year_start), least(coalesce(any_value(ended_on), date '{{ var("observed_until") }}'), date '{{ var("observed_until") }}')), 0) + 1
