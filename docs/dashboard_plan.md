# Power BI dashboard plan

Load these from `data/clean/`: `county_rent_vs_pay.csv` (main), `rent_trend_1br.csv`, `wages_by_occupation.csv`, `entry_pay_by_wage_area.csv`, `take_home_grid.csv`.
Relationships: `county_fips` from the main table to `rent_trend_1br` and `take_home_grid` (one to many).

## Page 1: Overview
- Title: "Can an entry-level analyst afford to rent in Maryland?"
- KPI cards: counties passing the 30% rule (10 of 24), counties passing 50/30/20 (0), statewide median rent share of entry pay.
- Filled map (Shape map or Azure map on `map_location`) colored by `rent_share_of_gross`, with a diverging scale centered at 30%.
- Slicer: rule (30% or 50/30/20).

## Page 2: County comparison
- Horizontal bar chart: `rent_share_of_gross` by county, sorted, with a constant line at 30%.
- Table: county, 1BR rent, entry pay, max rent under each rule, pass or fail. Conditional formatting green or red on the pass columns.
- Tooltip page: rent, take-home, salary needed.

## Page 3: What would I need to earn? (interactive)
- What-if parameters: Salary ($40,000 to $150,000, step $500) and Other essentials ($400 to $1,500 a month, step $50).
- Measures (DAX):
  ```
  Rent share of salary = DIVIDE(SELECTEDVALUE(county_rent_vs_pay[fmr_1br_2027]), [Salary Value] / 12)
  Take-home at salary =
      CALCULATE(MAX(take_home_grid[take_home_annual]),
                take_home_grid[gross] = [Salary Value])
  Passes 30% = IF(SELECTEDVALUE(county_rent_vs_pay[fmr_1br_2027]) <= 0.3 * [Salary Value] / 12, "Pass", "Fail")
  Passes 50/30/20 =
      IF(SELECTEDVALUE(county_rent_vs_pay[fmr_1br_2027]) + [Other essentials Value]
           <= 0.5 * [Take-home at salary] / 12, "Pass", "Fail")
  Counties passing 50/30/20 = SUMX(VALUES(county_rent_vs_pay[county_fips]), IF([Passes 50/30/20] = "Pass", 1, 0))
  ```
- Map colored by `Passes 50/30/20`, a card with the count of counties passing.

## Page 4: Rent trend
- Line chart: one-bedroom Fair Market Rent FY2022, FY2026, FY2027 by region.
- Dumbbell or clustered bar: salary needed for the 30% rule in FY2022 vs. FY2027 by county.
- Note on Calvert County's area change.

## Page 5: Pay context
- Clustered bar: 10th percentile, median and 90th percentile pay by occupation for the selected wage area (`wages_by_occupation.csv`).
- Scatter: entry pay vs. ACS median household income by county, sized by 1BR rent.

## Page 7: Recommendations
- Seven short recommendation cards, each with the number behind it (copy from the README).
- Table from Q8: studio share of pay and whether half of a two-bedroom passes 50/30/20, by county.

## Page 6: About
- Sources, method, limits (copy from the README) and a link to the GitHub repo (https://github.com/michaelyblackwell-sys/maryland-rent-vs-pay).

## Design
- One accent color for "Pass" and one for "Fail"; neutral grays for everything else.
- Format shares as percentages with one decimal and money with no cents.
- The figures were verified on December 23, 2026 (log in `docs/sources.md`), so the report is ready to publish once it's built.

## Build steps: pages 4 to 6

### Page 4: Rent trend (7 steps)
1. In **Data view**, select `fmr_fiscal_year` in rent_trend_1br and set **Summarization** to **Don't summarize**, so Power BI treats it as a year, not a number to add up.
2. Set `fmr_1br` and `salary_needed_30_rule` to currency with no cents, and `rent_share_of_2025_entry_pay` to a percentage with one decimal.
3. Add a **line chart** with `fmr_fiscal_year` on the X-axis, **Average** of `fmr_1br` as the value and `region` as the legend. Title it "Average one-bedroom rent by region".
4. Add a **clustered bar chart** with `county_name` on the Y-axis, `salary_needed_30_rule` as the value and `fmr_fiscal_year` as the legend. In the **Filters** pane, keep only 2022 and 2027. Title it "Salary needed for the 30% rule, FY2022 vs. FY2027".
5. Sort that bar chart by `salary_needed_30_rule`, highest first, so the DC suburbs sit at the top.
6. Add a **slicer** on `region` so viewers can focus on one part of the state.
7. Add a **text box** under the bar chart: "Calvert County's FY2022 rent comes from the Washington metro area. HUD gave Calvert its own rent area later, which is why its change looks small."

### Page 5: Pay context (6 steps)
1. Add a **slicer** on `oews_area_name` from wages_by_occupation, set to **Single select**, with Baltimore-Columbia-Towson MD selected.
2. Add a **clustered bar chart** with `occupation` on the Y-axis and `annual_p10`, `annual_median` and `annual_p90` as values. Rename the three values "Entry (10th percentile)", "Median" and "Top (90th percentile)" in the **Visualizations** pane.
3. Add a **card** with **Average** of `annual_p10`, titled "Entry-level pay in this area", so it matches the figure the other pages use.
4. Add a **scatter chart** from county_rent_vs_pay: `entry_annual_pay` on the X-axis, `acs_median_household_income` on the Y-axis, `fmr_1br_2027` as **Size** and `county_name` as **Values**.
5. Add a **text box** beside the scatter: "Baltimore City is the only jurisdiction where an entry-level analyst earns more than the typical household ($63,922 vs. $62,177)."
6. Set the scatter chart to **Edit interactions > None** with the occupation slicer, since the slicer only applies to the bar chart.

### Page 6: About (5 steps)
1. Add a **text box** titled "About this project" with two sentences on the question and who it's for (from "The question" in the README).
2. Add a **text box** with the five data sources from the README's source table, each as a hyperlink (select the text and use **Insert link**).
3. Add a **text box** with the five method steps and the limits, copied from the README.
4. Add a line at the bottom: "Data verified December 23, 2026. Code and SQL: " followed by the GitHub repo link (https://github.com/michaelyblackwell-sys/maryland-rent-vs-pay), plus your name and LinkedIn link.
5. Check every page in **View > Mobile layout** and drag the main visuals onto the phone canvas, since many recruiters will open the link on a phone.

### Page 7: Recommendations (5 steps)
1. Add a new page after page 3 (drag its tab), titled "What this means", so recommendations come right after the slider.
2. Load `data/raw/hud_fmr.csv` with **Get data > Text/CSV**, filter `fmr_fiscal_year` to 2027 and `bedrooms` to 0 and 2 in **Power Query**, then **Pivot column** on `bedrooms` (values `fmr_monthly`) so each county has one row, and rename the new columns `fmr_studio` and `fmr_2br`. Link it to county_rent_vs_pay on `county_fips`.
3. Add two measures to that table: `Studio share = DIVIDE(SUM(hud_fmr[fmr_studio]), SUM(county_rent_vs_pay[entry_annual_pay]) / 12)` and `Shared 2BR fits 50/30/20 = IF(SUM(hud_fmr[fmr_2br]) / 2 <= SUM(county_rent_vs_pay[max_rent_50_30_20]), "Pass", "Fail")`.
4. Add a **table** with county, `fmr_1br_2027`, Studio share and Shared 2BR fits 50/30/20, with the same green and red conditional formatting as page 2.
5. Add one **text box** per recommendation from the README, each starting with the bold headline, and split them into "If you're job hunting" and "If you're hiring".
