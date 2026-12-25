-- If a year never started, it cannot have claims. A little recording noise is accepted (1% plus 5 rows, so that the small sample does not fail by chance).
select * from (select sum((claims_cost > 0)::int) as with_claims, count(*) as n from {{ ref('stg_policy_year') }} where year_result = 'never started')
where with_claims > 0.01 * n + 5
