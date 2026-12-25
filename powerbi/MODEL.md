# Power BI model

Status: built and checked. The report is in [`report/`](report/), all 48 comparisons with `expected.json` match ([check_results.csv](check_results.csv)), and [REPORT_NOTES.md](REPORT_NOTES.md) lists what changed.

## Tables (`data/`, Parquet)

| Table | One row is | Key |
|---|---|---|
| Policy | a policy: channel, payment, vehicle, area, age group, tenure group, first premium | `policy_id` |
| Policy Value | a policy's total result while covered: premium, claims, margin, left or stayed | `policy_id` |
| Policy Year | an insurance year that really started, and how it ended | `policy_id` + `year_no` |
| Date | a day, 2015 to 2019 (mark as date table on `date`) | `date` |
| Segment | the decision table: 12 segments with their box, stand-alone | channel + payment + tenure group |

## Relationships

| From (one) | To | Type |
|---|---|---|
| Policy[policy_id] | Policy Value[policy_id] | one-to-many in the model settings, single direction (each policy appears at most once) |
| Policy[policy_id] | Policy Year[policy_id] | one-to-many, single direction |
| Date[date] | Policy Year[renewal_date] | one-to-many, single direction |

Set the first relationship to one-to-many by hand: Power BI will suggest one-to-one, which filters in both directions.
Date does not filter Policy Value: claims are not kept in the right year in the source, so money must not be shown by year.
Some policies in Policy have no row in Policy Value because they ended before their first year started.
Segment has no relationship. Sort `month_name` by `month_no`. Tenure groups start with a number so that they sort correctly.

## Measures

| Measure | Business meaning | DAX draft |
|---|---|---|
| Policies | Policies with at least one day of cover | `COUNTROWS('Policy Value')` |
| Leavers | Policies that ended by 31 December 2018 | `CALCULATE([Policies], 'Policy Value'[has_left] = TRUE())` |
| Leavers Who Lost Money % | Leavers whose claims were above the premium they paid (the headline) | `DIVIDE(CALCULATE([Leavers], 'Policy Value'[lost_money] = TRUE()), [Leavers])` |
| Stayers Who Lost Money % | The same for policies that stayed | `DIVIDE(CALCULATE([Policies], 'Policy Value'[has_left] = FALSE(), 'Policy Value'[lost_money] = TRUE()), CALCULATE([Policies], 'Policy Value'[has_left] = FALSE()))` |
| Loss Ratio | Claims as a share of premium | `DIVIDE(SUM('Policy Value'[claims_cost]), SUM('Policy Value'[earned_premium]))` |
| Leavers Margin EUR | Premium minus claims of leavers | `CALCULATE(SUM('Policy Value'[margin]), 'Policy Value'[has_left] = TRUE())` |
| Margin per Year EUR (capped) | Yearly margin with claims capped at 3,000 euros a year | `DIVIDE(SUM('Policy Value'[earned_premium]) - SUM('Policy Value'[claims_cost_capped]), SUM('Policy Value'[years_covered]))` |
| Lapse Rate | Finished insurance years that ended with the customer leaving | `DIVIDE(CALCULATE(COUNTROWS('Policy Year'), 'Policy Year'[year_result] = "ended"), CALCULATE(COUNTROWS('Policy Year'), 'Policy Year'[year_result] IN {"ended", "renewed"}))` |

Format: percentages without decimals, euros without decimals.

## Check

`expected.json` holds every measure in total and under five filters, calculated in SQL
([powerbi_expected.sql](../models/analysis/powerbi_expected.sql)). Each DAX result must match to four significant digits.
