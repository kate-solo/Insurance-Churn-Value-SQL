-- Documents a known fault of the source: yearly claim counts are sorted. If a new version fixes it (share near one half), this test fails and the year-by-year question can be reopened.
select * from {{ ref('claim_order_check') }} where share_up > 0.2
