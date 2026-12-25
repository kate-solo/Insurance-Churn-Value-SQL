-- The same number of retention offers, given to everyone at random or to the segments with the most money at risk (chosen on one half, measured on the other).
-- Money at risk = lapse rate x yearly margin. Whatever share of leavers an offer keeps, the ratio between the two plans stays the same,
-- if that share is equal in all segments.
with ranked as (
    select *, sum(renewals_test) over (order by money_at_risk_choose desc, channel, payment, tenure_group) / sum(renewals_test) over () as reach
    from {{ ref('segment_decision') }}
)
select
    'Everyone' as plan, 1.0 as share_of_customers, sum(money_at_risk_test * renewals_test) / sum(renewals_test) as money_at_risk_per_customer
from ranked
union all
select 'Targeted', sum(renewals_test) / (select sum(renewals_test) from ranked), sum(money_at_risk_test * renewals_test) / sum(renewals_test)
from ranked where reach <= 0.5
