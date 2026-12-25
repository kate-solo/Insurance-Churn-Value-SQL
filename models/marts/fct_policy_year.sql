-- One row per policy and insurance year that really started.
select policy_id, year_no, year_start, year_end, tenure_years, year_result, days_covered, earned_premium, claims, claims_cost
from {{ ref('stg_policy_year') }}
where year_result <> 'never started'
