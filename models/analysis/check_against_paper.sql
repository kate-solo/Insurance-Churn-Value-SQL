-- The published description states 105,555 rows.
select count(*) as rows_here, 105555 as rows_published, count(distinct policy_id) as policies from {{ ref('stg_policy_year') }}
