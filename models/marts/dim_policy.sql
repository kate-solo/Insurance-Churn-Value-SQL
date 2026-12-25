-- One row per policy: what the insurer knew at the first year in the file.
select
    policy_id,
    case channel_code when 0 then 'Agent' when 1 then 'Broker' end as channel,
    case payment_code when 0 then 'Yearly' when 1 then 'Half-yearly' end as payment,
    case vehicle_code when 1 then 'Motorbike' when 2 then 'Van' when 3 then 'Car' when 4 then 'Farm vehicle' end as vehicle,
    case area_code when 0 then 'Rural' when 1 then 'Urban' end as area,
    age_group,
    case when tenure_years = 0 then '1 First year' when tenure_years <= 3 then '2 Years 2 to 4' else '3 Year 5 or later' end as tenure_group,
    premium as first_premium,
    -- half of the policies are used to choose segments, the other half to test the choice
    case when md5_number_lower(policy_id::varchar) % 2 = 0 then 'choose' else 'test' end as half
from {{ ref('stg_policy_year') }}
where year_no = 1
