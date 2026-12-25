# Report notes

**Checks**
- 8 of 8 measures match `expected.json` in all 6 filter contexts: 48 of 48 comparisons, to four significant digits, run as real DAX queries. Details: `check_results.csv`.
- Negative control: with the Policy Year relationship switched off 5 of 48 comparisons fail; with capped claims in Loss Ratio 6 fail. Both undone, 0 fail.
- No DAX draft needed a fix.

**Differences from MODEL.md and PAGES.md**
- All measures sit in the table Key Measures. Short label columns (Tenure, Result, Label, Segment) and four display measures for the decision table were added; they are not in `expected.json`.
- Overview has a donut (leavers by result) and a Loss Ratio card on top of the list in PAGES.md.
- Decision has no Vehicle filter, because the decision table does not know the vehicle. The Channel filter reaches it through the display measures.
- The decision table shows the box chosen on one half of the policies and the figures of the other half, so one dot can lie just across a dashed line.
- "10 of the 12 segments" on the Decision page comes from `results/summary.json`, not from a measure.

**Open it**
- `InsuranceChurn.pbip` is the project. Set the `DataFolder` parameter to your own `powerbi/data/` path (with a final backslash) and refresh.

**Not tested**
- Filters were tested by presetting Broker, Agent, Motorbike, and Broker with Van, and reloading, not by mouse clicks.
- Screen reader reading order, Power BI Service, mobile layout, and versions of Power BI Desktop other than 2.161.
