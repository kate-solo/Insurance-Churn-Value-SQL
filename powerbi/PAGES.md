# Report pages (three)

Slicers on every page: Channel, Vehicle. Source line on every page: "Motor insurance portfolio, Segura-Gisbert, Lledó and Pavía, CC BY 4.0. Margin is premium minus claims, without running costs."

## 1. Overview: "About one leaver in four had cost more than they paid"
| Visual | Question | Fields |
|---|---|---|
| Four cards | How big is the problem? | Leavers, Leavers Who Lost Money %, Stayers Who Lost Money %, Lapse Rate |
| Clustered bars | Is it the same everywhere? | Channel × Leavers Who Lost Money %, Stayers Who Lost Money % |
| Columns | Is leaving getting more or less common? | Date[year], 2016 to 2018 × Lapse Rate |

## 2. Who leaves and who brings money: "Broker customers leave more often and bring less"
| Visual | Question | Fields |
|---|---|---|
| Two bar charts side by side, same groups | Who leaves, and who brings money? | Tenure group × Lapse Rate; Tenure group × Margin per Year EUR (capped) |
| Matrix with colour scale | Where do both meet? | Channel × Payment × Tenure group: Lapse Rate, Margin per Year EUR (capped) |

## 3. Decision: "Start with long-standing broker customers"
| Visual | Question | Fields |
|---|---|---|
| Scatter, one point per segment | Which of the four boxes is each segment in? | Segment[lapse_rate_test] × Segment[margin_test], size Segment[policies], colour by channel |
| Table | What to do with each segment? | Segment: channel, payment, tenure group, box, money at risk |

Do not show money by year (see MODEL.md). Do not use a second value axis on any chart.
Write next to the scatter: "Past losses are not used to choose customers, because the source does not keep claims in the right year."
