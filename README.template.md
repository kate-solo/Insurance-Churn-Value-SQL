<!-- Generated from README.template.md by scripts/report.py; every number comes from results/summary.json. -->
# Insurance Churn and Customer Value

**Business question:** when car insurance customers leave, which of them were worth keeping?

## Answer: {{share}} of leavers had cost more than they paid

**Of {{leavers}} policies that ended, {{share}} had claims above the premium they paid while covered. Among policies that stayed it is {{stay_share}}.**
The other {{made_share}} of leavers brought {{made_money}} in premium above claims. So most leavers are a loss to the business, and about one in four is not.

A quick look at the file gives {{naive_share}}, not {{share}}. {{never_share}} of the rows marked as lapsed describe a renewal cancelled on or before its first day:
a full premium is shown, but the year never started and could not have claims.

## What I would recommend

1. Stop using one churn target for everyone. Report leavers in two groups, those who brought money and those who cost money.
2. Start with long-standing customers who came through a broker. They bring more than average and leave more often than other long-standing customers.
3. Keep retention offers small. If an offer keeps one leaver in five, one more year is worth about {{offer_max}} per customer contacted,
   because most of those contacted would have stayed anyway. Choosing segments helps, but only by {{lift}}.

![Share of policies that lost money, leavers and stayers](results/leavers_and_stayers.png)

## Who leaves, and who brings money

| Group | Leave at renewal | Margin per year |
|---|---|---|
| Sold by an agent | {{agent_lapse}} | {{agent_margin}} |
| Sold by a broker | {{broker_lapse}} | {{broker_margin}} |
| Pays once a year | {{yearly_lapse}} | {{yearly_margin}} |
| Pays twice a year | {{half_lapse}} | {{half_margin}} |
| First year | {{t1_lapse}} | {{t1_margin}} |
| Years 2 to 4 | {{t2_lapse}} | {{t2_margin}} |
| Year 5 or later | {{t3_lapse}} | {{t3_margin}} |

Margin is premium minus claims, with claims capped at €3,000 a year so that a few very large ones do not decide the picture.

**Decision table and budget:** {{segments}} segments (channel, payment, tenure) were placed in four boxes using half of the policies; {{boxes}} landed in the same box on the other half.
Offers to the best segments, {{reach}} of customers, reach {{targeted}} of margin at risk per customer, against {{even}} when spread evenly.

## Data model

```mermaid
erDiagram
    dim_policy ||--o{ fct_policy_year : "insurance years"
    dim_policy ||--o| fct_policy_value : "total result"
    dim_date ||--o{ fct_policy_year : "renewal date"
    dim_policy { int policy_id PK
                 varchar channel
                 varchar payment
                 varchar tenure_group
                 varchar age_group }
    fct_policy_year { int policy_id FK
                      int year_no
                      varchar year_result
                      double earned_premium }
    fct_policy_value { int policy_id FK
                       bool has_left
                       double margin
                       bool lost_money }
```

## Power BI report

[![First page of the Power BI report with different filters; over all policies 23% of leavers had cost more than they paid](docs/powerbi-demo.gif)](docs/powerbi-1.png)

Open `powerbi/report/InsuranceChurn.pbix` in Power BI Desktop: the data is inside. To use the project version, open `powerbi/report/InsuranceChurn.pbip`, set the `DataFolder` parameter to your local `powerbi/data/` folder and refresh.

More pages: [who leaves](docs/powerbi-2.png), [decision](docs/powerbi-3.png). Model, measures and checks: [`powerbi/`](powerbi/MODEL.md), [notes](powerbi/REPORT_NOTES.md).

## Queries worth reading

**[stg_policy_year.sql](models/staging/stg_policy_year.sql)**: decides what really happened to each insurance year.

```sql
case when ended_on <= year_start then 'never started' ... when ended_on <= year_end then 'ended' else 'renewed' end
```

**[claim_order_check.sql](models/analysis/claim_order_check.sql)**: shows that claims are not kept in the right year.
**[segment_decision.sql](models/analysis/segment_decision.sql)**: chooses segments on one half of the policies and tests them on the other.

## What "left" means here

`Lapse` counts all policies a customer cancelled that year, so it can point to a different policy. `Date_lapse` is the day this policy ended. This project uses the second.
Counting every customer who cancelled any policy gives {{customer_share}} of {{customer_n}} instead of {{share}}.

## How it was checked

- **Against the publishers:** {{rows}} rows, as stated in the paper; {{policies}} policies.
- **Same length of cover:** among policies covered for two years, {{two_left}} of leavers and {{two_stay}} of stayers lost money, so the gap is not only a matter of time.
  The second figure is rough: only {{two_stay_n}} stayers have exactly two years of cover.
- **With running costs:** if a quarter of the premium goes to costs, {{costs_share}} of leavers lose money.
- **Broken on purpose:** `scripts/negative_control.sh` doubles rows, moves end dates and drops policies. A different test catches each.

## Limits

- **The file cannot say whether a loss-making customer will lose money again.** Within a policy the yearly claim counts are sorted: when they change, they go up
  in only {{order_up}} of {{order_n}} cases, where about half would be normal. A direct comparison would suggest a strong "yes" (next year's claims at {{trap_yes}} of premium against
  {{trap_no}}), and that would be an effect of the sorting. For this reason claims are added up per policy, and past losses are not used to choose customers.
- The loss-making leavers cost {{lost_money}} more than they paid, which puts leavers as a group at minus {{net}}. That total depends on few very large claims:
  50 policies account for {{top50}}, and with claims capped at €3,000 a year the group is at plus {{net_capped}}. The {{share}} does not depend on them.
- Losing money is a fact about the past, not a forecast. A claim can also be the reason for leaving, for example when a car is written off.
- Running costs and reinsurance are not in the file, so "margin" here is only premium minus claims.
- Premium is counted for the days covered. Refund rules of the insurer are not known.
- {{never_n}} rows are renewals that never started. Policies that ended on or before their first day in the file have no history here and are not counted.
- No offer was ever tested in this data. "One in five" is an example. The {{lift}} gain assumes that an offer works equally
  well in every segment and that a customer who is kept then costs as much as the rest of the segment.
- Payment method is the last one recorded, not always the one on day one.
- One Spanish insurer, 2015 to 2018. Claims from 2018 were not fully settled when the file was made.

## Run it

```bash
python -m venv .venv && source .venv/bin/activate && pip install -r requirements.txt && uv tool install dbt-oss==2.0.15
python scripts/prepare.py                                     # after placing the publisher's CSV anywhere under data/raw
dbt build --profiles-dir . && python scripts/report.py
```

## Data and licence

- [Dataset of an actual motor vehicle insurance portfolio](https://data.mendeley.com/datasets/5cxyb5fp4f/2), CC BY 4.0. Described by Segura-Gisbert, Lledó and Pavía in the
  European Actuarial Journal (2025). Download it by hand from the page.
- Changes: dates of birth and driving licence were turned into an age group and dropped; unused columns were removed. `data/sample` is a small renumbered extract.
- Code: MIT.

Independent portfolio project by Kateryna Ipek. It is not affiliated with the insurer or the authors and uses no employer's data or systems.
