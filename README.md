# Can an entry-level analyst afford to rent in Maryland?

I'm looking for my first analyst job, and I live near Baltimore, so I wanted to know where in Maryland that kind of salary would let me live on my own. This compares one-bedroom rent with entry-level analyst pay in all 24 jurisdictions (23 counties and Baltimore City), using public data from HUD, the Census Bureau and the Bureau of Labor Statistics.

**Tools:** SQL (SQLite), Python for loading, and an interactive web map.

**Live map:** https://michaelyblackwell-sys.github.io/rent-vs-pay.html (works from pay after taxes; pick a 30% or 40% limit, click a county for the salary it takes to rent there on your own, or try your own salary)

**Code and data:** https://github.com/michaelyblackwell-sys/maryland-rent-vs-pay

## The question

If you land your first analyst job in Maryland, which counties can you afford to live in on your own?

I tested two common budgeting rules, plus an after-tax version of the first (nobody pays rent with their gross salary):

- **30% rule:** rent should be no more than 30% of gross pay. This is HUD's guideline, and it's the main test here.
- **30% or 40% of take-home pay:** the same idea after federal, Maryland, county and payroll taxes. The live map uses this one. 30% is the cautious limit, and 40% is for a leaner budget.
- **50/30/20 rule:** needs (rent plus other essentials) should be no more than 50% of take-home pay.

## Key findings

- **10 of 24 jurisdictions pass the 30% rule** at entry-level analyst pay. They are the three Western Maryland counties, six of the nine Eastern Shore counties (all but Cecil, Queen Anne's and Talbot) and St. Mary's County.
- **After taxes, only 4 of 24 pass at 30%.** They are Allegany, Garrett, Washington and Somerset counties. At 40% of take-home pay, 19 of 24 pass, and only Talbot County and the four DC-suburb counties miss.
- **The Baltimore metro just misses.** A one-bedroom at $1,625 a month is 30.5% of entry pay, about $27 a month over the line.
- **The DC suburbs are the hardest.** In Montgomery, Prince George's, Frederick and Charles, rent takes 36.5% of entry pay. Passing the 30% rule there takes about $88,500 a year.
- **No county passes 50/30/20 at entry pay** once $900 a month of other essentials is counted, but every county passes at the median analyst wage. The salary needed runs from about $55,000 in Garrett County to $82,500 around Baltimore and $105,000 in the DC suburbs.
- **Rent rose sharply.** One-bedroom Fair Market Rents went up roughly 30% to 47% from FY2022 to FY2027 in 23 of 24 jurisdictions. In the Baltimore metro the salary needed to meet the 30% rule went from $45,000 to $65,000.
- **Baltimore City is the only place where an entry-level analyst out-earns the typical household** ($63,922 vs. $62,177 median household income).

## Recommendations

This is what I would do with these numbers, first as the analyst and then as the employer. The queries behind them are Q7 to Q9 of `sql/03_questions.sql` and in `results/query_results.txt`.

I use the 30% rule on pay before taxes unless I say otherwise. After taxes the bar is higher: renting alone in Baltimore City takes about $89,100 a year to keep rent at 30% of take-home pay, or about $63,600 at 40%. Entry pay there is $63,922, so it only just clears the leaner limit.

**For an entry-level analyst choosing where to live**

1. **In the Baltimore area, take a studio or negotiate about $1,100 more.** A one-bedroom misses the 30% rule by $27 a month at entry pay ($63,922), but a studio at $1,523 is 28.6% of pay, and an offer of $65,000 clears the rule for a one-bedroom.
2. **Share a two-bedroom if you follow 50/30/20.** No county passes 50/30/20 for a one-bedroom on entry pay, but half of a two-bedroom fits the needs budget in 22 of 24 jurisdictions. In the Baltimore area, half is $1,003 against a limit of about $1,145.
3. **Earn DC-area pay and rent in the Baltimore area, if you can stand the commute.** DC-area entry pay ($72,508) puts a Baltimore-area one-bedroom at 26.9% of pay, compared with 36.5% for living in the DC suburbs. Howard and Anne Arundel counties sit between the two job markets, so check the commute before deciding.
4. **I wouldn't plan on living alone in the DC suburbs at entry pay.** A one-bedroom there takes $88,500, about $16,000 more than entry pay. Even a studio is 34.9% of pay; half of a two-bedroom ($1,219) is the option that fits.

**For an employer hiring entry-level analysts**

5. **Baltimore-area employers can close the gap cheaply.** Raising entry offers from about $63,900 to $65,000 (1.7%) lets a new hire rent a one-bedroom within the 30% rule anywhere in the metro.
6. **DC-suburb employers face a $16,000 gap that pay alone won't close cheaply.** Hybrid or remote schedules that let hires live in the Baltimore area, or a housing stipend, are cheaper levers than a 22% raise to $88,500.
7. **Check entry pay bands against rent, not just against other employers.** One-bedroom rents rose roughly 30% to 47% from FY2022 to FY2027 in 23 of 24 jurisdictions, so a band that hasn't grown at that pace buys less housing than it did in 2022.

## Data sources

| Data | Source | Why this one |
|---|---|---|
| One-bedroom and studio rent, FY2027 (plus FY2022 and FY2026 for the trend) | HUD Fair Market Rents, FY2027 schedule (effective Oct 1, 2026) | Official rent for a standard unit, covers every county, updated every year |
| Median gross rent and median household income, 2020-2024 | Census Bureau American Community Survey 5-year estimates (via Maryland Department of Planning) | Newest county-level ACS release; the 2021-2025 release is due January 2027 |
| Analyst wages, 2025 (10th percentile, median, 90th percentile) | BLS Occupational Employment and Wage Statistics, May 2025, as published by O*NET OnLine | Only source with local percentile wages; the 10th percentile is a conservative entry-level wage |
| County to wage-area mapping | BLS OEWS Maryland county list, May 2025 | Matches each county to the metro area BLS reports wages for |
| 2026 income tax | IRS 2026 brackets, Maryland Comptroller 2026 withholding memo, Maryland Department of Legislative Services 2026 county rates | Needed for take-home pay in the after-tax and 50/30/20 tests |

Full links, and a log of how every figure was checked against the official source, are in [docs/sources.md](docs/sources.md). All source figures were verified on December 23, 2026.

## Method

1. **Entry-level pay** is the average 10th-percentile annual wage of five analyst occupations in the county's BLS wage area: Data Scientists (15-2051), Management Analysts (13-1111), Computer Systems Analysts (15-1211), Market Research Analysts (13-1161) and Operations Research Analysts (15-2031). BLS doesn't publish Data Scientist wages for Salisbury or rural Maryland, so those areas average the other four.
2. **Rent** is HUD's FY2027 one-bedroom Fair Market Rent, which includes utilities.
3. **Take-home pay** is estimated in SQL for a single filer: federal and Maryland brackets, the county's local income tax (graduated in Anne Arundel and Frederick) and FICA, with standard deductions only.
4. **50/30/20** passes when rent plus other essentials ($900 a month by default, editable in `data/raw/assumptions.csv`) is no more than half of take-home pay.
5. **The after-tax test** compares rent with 30% and 40% of that take-home pay, using `rent_share_of_take_home` in the main table. The live map runs the same tax estimate in the browser to find the lowest salary that passes, rounded up to the next $100.
6. A salary grid from $30,000 to $200,000 in $500 steps finds the lowest salary that passes the 30% rule (before taxes) and 50/30/20 in each county.

## Repository layout

```
data/raw/        source tables as collected, one CSV per source
data/clean/      cleaned tables with the results
sql/01_schema.sql      tables
sql/02_views.sql       analysis views (pay, taxes, pass/fail, salary needed, trend)
sql/03_questions.sql   the questions above, one query each
scripts/build.py       loads the CSVs into SQLite, runs the SQL, exports data/clean/
results/query_results.txt   output of every query
docs/sources.md             source links and verification log
```

To rebuild: `python3 scripts/build.py > results/query_results.txt` (Python 3 standard library only, nothing to install). The script recreates `rent_vs_pay.db`, which is left out of the repo because it is rebuilt from the CSVs.

## Main table: `data/clean/county_rent_vs_pay.csv`

| Column | Meaning |
|---|---|
| county_fips, county_name, region | Jurisdiction and its Maryland region |
| map_location | "County, Maryland" text for mapping tools |
| wage_area | BLS metro or nonmetro area used for pay |
| fmr_studio_2027, fmr_1br_2027 | HUD FY2027 Fair Market Rent, monthly |
| acs_median_gross_rent, acs_median_household_income | Census ACS 2020-2024 |
| entry_annual_pay, median_annual_pay | Average 10th-percentile and median wage of the five analyst jobs |
| entry_monthly_gross, entry_monthly_take_home | Monthly pay before and after estimated taxes |
| rent_share_of_gross, rent_share_of_take_home | One-bedroom rent as a share of pay |
| passes_30_rule, max_rent_30_rule | Pass or fail, and the most rent the rule allows |
| needs_share_of_take_home, passes_50_30_20, max_rent_50_30_20 | Same for the 50/30/20 rule |
| salary_needed_30_rule, salary_needed_50_30_20 | Lowest salary that passes each rule |
| passes_50_30_20_at_median_pay | Whether a median-paid analyst passes 50/30/20 |
| typical_household_rent_burden | ACS median rent divided by median household monthly income |

## Limits

- The 10th percentile includes some workers who aren't new; it is used as a cautious stand-in for a first-job salary.
- Fair Market Rents are set for whole metro areas, so counties in the same area share one rent (for example, all seven Baltimore metro jurisdictions).
- Wages are from 2025 and rents from FY2027, so the trend holds pay constant and shows how far rent moved.
- Calvert County's FY2022 rent comes from the Washington metro area; HUD gave Calvert its own area later, which is why its change looks small.
- Taxes are estimates for a single filer with no credits or pre-tax deductions, using 2026 federal, Maryland and county rates.
- ACS figures are 5-year estimates and carry margins of error; HUD Fair Market Rents are generally the 40th percentile of rents for standard units, not the median asking rent.
