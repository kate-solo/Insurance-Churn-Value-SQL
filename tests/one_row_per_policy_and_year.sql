select policy_id, year_start from {{ ref('stg_policy_year') }} group by all having count(*) > 1
