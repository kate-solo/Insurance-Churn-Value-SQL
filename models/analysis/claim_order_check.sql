-- Can we say in which year a claim happened? If years were recorded correctly, about half of the changes from one year to the next would go up.
with pairs as (
    select claims as this_year, lead(claims) over (partition by policy_id order by year_no) as next_year,
        lead(year_result) over (partition by policy_id order by year_no) as next_result
    from {{ ref('stg_policy_year') }}
)
select
    count(*) as pairs,
    count(*) filter (where next_year > this_year) as went_up,
    count(*) filter (where next_year < this_year) as went_down,
    count(*) filter (where next_year = this_year and this_year > 0) as same_and_not_zero,
    went_up / (went_up + went_down) as share_up
from pairs
where next_result in ('renewed', 'ended')
