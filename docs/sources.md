# Sources

Values were collected on December 21, 2026 and checked against the official sources on December 23, 2026 (see the verification log at the end).

## Rent
- HUD FY2027 Fair Market Rent schedule (Maryland section): https://www.huduser.gov/portal/datasets/fmr/fmr2027/FY2027_FMR_Schedule.pdf
- HUD FY2027 county-level data file: https://www.huduser.gov/portal/datasets/fmr/fmr2027/FY27_FMRs.xlsx
- HUD FY2026 schedule: https://www.huduser.gov/portal/datasets/fmr/fmr2026/FY2026_FMR_Schedule.pdf
- HUD FY2022 schedule: https://www.huduser.gov/portal/datasets/fmr/fmr2022/FY2022_FMR_Schedule.pdf

## Census ACS 2020-2024 (5-year)
- Median gross rent by jurisdiction, Maryland Department of Planning: https://planning.maryland.gov/MSDC/Documents/American_Community_Survey/2020-2024/CNTY_map_GrossRent_ACS-2020-2024.PDF
- Median household income (Chart 1), Maryland Department of Planning status report: https://planning.maryland.gov/MSDC/Documents/American_Community_Survey/2020-2024/Report/Status%20report%20on%20MD%27s%20jurisdiction%20from%20the%20ACS%202020-2024_Final.pdf
- Median household income by jurisdiction (map), Maryland Department of Planning: https://planning.maryland.gov/MSDC/Documents/American_Community_Survey/2020-2024/CNTY_map_MedHHInc_ACS-2020-2024.PDF
- County profiles (DP03 and DP04 tables), Maryland Department of Planning, for example Baltimore City: https://planning.maryland.gov/MSDC/SiteAssets/ACS_Tables/5-Year/2020-2024/Reports/CNTY_24510_ACS_2020-2024.aspx
- Census tables B25064 (median gross rent) and B19013 (median household income) at https://data.census.gov

## Wages (BLS OEWS May 2025, via O*NET OnLine)
- County to wage-area list: https://www.bls.gov/oes/2025/may/md_counties.htm
- Data Scientists: https://www.onetonline.org/link/localwages/15-2051.00?st=MD
- Management Analysts: https://www.onetonline.org/link/localwages/13-1111.00?st=MD
- Computer Systems Analysts: https://www.onetonline.org/link/localwages/15-1211.00?st=MD
- Market Research Analysts: https://www.onetonline.org/link/localwages/13-1161.00?st=MD
- Operations Research Analysts: https://www.onetonline.org/link/localwages/15-2031.00?st=MD

## Taxes (2026)
- Maryland county local rates: https://dls.maryland.gov/pubs/prod/NoPblTabPDF/2026CountyLocalTaxRates.pdf
- Maryland state brackets and Anne Arundel / Frederick graduated rates: https://www.marylandcomptroller.gov/content/dam/mdcomp/md/state-payroll/memos/2026/2026-maryland-state-and-local-withholding-information.pdf
- Federal 2026 brackets and standard deduction: IRS Revenue Procedure 2025-32, https://www.irs.gov/pub/irs-drop/rp-25-32.pdf
- Maryland 2026 standard deduction: Comptroller of Maryland 2026 withholding guide, https://www.marylandcomptroller.gov/content/dam/mdcomp/tax/instructions/withholding/2026/withholding-guide.pdf
- Maryland personal exemption and 2026 Social Security wage base: Comptroller payroll memo, https://www.marylandcomptroller.gov/content/dam/mdcomp/md/state-payroll/memos/2026/payroll-changes-effective-january-1-2026.pdf
- Maryland 2025 standard deduction change: Comptroller tax alert, https://www.marylandcomptroller.gov/content/dam/mdcomp/tax/legal-publications/alerts/tax-alert-changes-to-standard-and-itemized-deductions-and-to-state-and-local-income-tax-rates-from-the-2025-legislative-session.pdf

## Verification log (December 23, 2026)

| Data | Checked against | Result |
|---|---|---|
| HUD FY2027 Fair Market Rents, 0BR, 1BR, 2BR, all 24 jurisdictions | FY2027 FMR schedule PDF (Maryland pages) | All match |
| HUD FY2026 and FY2022 Fair Market Rents | FY2026 and FY2022 schedule PDFs | All match, including the FY2022 area names (Calvert in the Washington area, Cumberland, California-Lexington Park, Worcester HMFA) |
| ACS 2020-2024 median gross rent | Maryland Department of Planning gross rent map, values labeled by jurisdiction | All 24 match |
| ACS 2020-2024 median household income | Maryland Department of Planning income map (labeled by jurisdiction) and the status report's Chart 1; county profiles for Baltimore City, Baltimore County and Montgomery County | All 24 match; state median $103,678 |
| OEWS May 2025 wages (10th percentile, median, 90th percentile), 5 occupations, all wage areas | O*NET OnLine local wage pages for Maryland (BLS 2025 wage data) | All match |
| County to wage area | BLS OEWS May 2025 Maryland county list | All 24 match |
| County local income tax rates, including Anne Arundel and Frederick brackets | DLS 2026 county rates and Comptroller 2026 withholding memo | All match |
| Maryland state brackets (single) | Comptroller 2026 withholding memo | Match |
| Federal 2026 brackets and $16,100 standard deduction | IRS Revenue Procedure 2025-32 | Match |
| Maryland standard deduction | Comptroller 2026 withholding guide | **Changed:** $3,350 (the 2025 amount) to $3,400 for 2026 |
| Payroll tax | Comptroller payroll memo (2026 Social Security wage base $184,500) | **Changed:** FICA now stops Social Security tax at the wage base instead of 7.65% on all pay |

Effect of the two changes: estimated take-home pay rose by about $4 a year. No pass or fail result, salary-needed figure or headline finding changed.

Notes:
- The HUD Excel file (FY27_FMRs.xlsx) couldn't be downloaded from the build environment, so the published schedule PDFs were used instead. They carry the same figures.
- Census API access needs a key, so ACS values were checked on the Maryland Department of Planning's copies of the Census tables. Anyone repeating the check can pull B25064 and B19013 for Maryland counties from data.census.gov.
