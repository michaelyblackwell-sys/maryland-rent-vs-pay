-- Analysis views. Run after 01_schema.sql and loading data/raw/*.csv.

-- 1. Entry-level analyst pay by BLS wage area.
--    Entry level = 10th percentile annual wage, averaged across five analyst occupations.
--    Where BLS doesn't publish an occupation for an area (Data Scientists in Salisbury and
--    the Maryland nonmetro area), the average uses the occupations that are published.
DROP VIEW IF EXISTS v_area_pay;
CREATE VIEW v_area_pay AS
SELECT
    oews_area_code,
    oews_area_name,
    COUNT(annual_p10)             AS occupations_used,
    ROUND(AVG(annual_p10), 0)     AS entry_annual_pay,
    ROUND(AVG(annual_median), 0)  AS median_annual_pay
FROM oews_wages
WHERE oews_area_code <> '2400000'   -- statewide row kept for reference only
GROUP BY oews_area_code, oews_area_name;

-- 2. Income scenarios per county: the entry-level wage, the median analyst wage, and a salary
--    grid from $30,000 to $200,000 in $500 steps (used to find the salary each rule requires).
DROP VIEW IF EXISTS v_income_scenarios;
CREATE VIEW v_income_scenarios AS
WITH RECURSIVE grid(gross) AS (
    SELECT 30000
    UNION ALL
    SELECT gross + 500 FROM grid WHERE gross < 200000
)
SELECT c.county_fips, 'entry' AS scenario, p.entry_annual_pay AS gross
FROM counties c JOIN v_area_pay p ON p.oews_area_code = c.oews_area_code
UNION ALL
SELECT c.county_fips, 'median', p.median_annual_pay
FROM counties c JOIN v_area_pay p ON p.oews_area_code = c.oews_area_code
UNION ALL
SELECT c.county_fips, 'grid', g.gross
FROM counties c CROSS JOIN grid g;

-- 3. Estimated 2026 take-home pay for a single filer, for every scenario.
--    Progressive brackets are applied with a join: each bracket taxes the slice of income inside it.
--    Simplified: standard deductions only, no credits, no pre-tax benefits or retirement savings.
DROP VIEW IF EXISTS v_take_home_all;
CREATE VIEW v_take_home_all AS
WITH params AS (
    SELECT
        MAX(CASE WHEN assumption = 'federal_standard_deduction' THEN value END) AS fed_std,
        MAX(CASE WHEN assumption = 'social_security_rate'       THEN value END) AS ss_rate,
        MAX(CASE WHEN assumption = 'social_security_wage_base'  THEN value END) AS ss_base,
        MAX(CASE WHEN assumption = 'medicare_rate'              THEN value END) AS medicare_rate,
        MAX(CASE WHEN assumption = 'md_standard_deduction'      THEN value END) AS md_std,
        MAX(CASE WHEN assumption = 'md_personal_exemption'      THEN value END) AS md_exempt
    FROM assumptions
),
base AS (
    SELECT
        s.county_fips,
        s.scenario,
        s.gross,
        MAX(s.gross - prm.fed_std, 0) AS fed_taxable,
        -- Maryland personal exemption phases down for single filers above $100k
        MAX(s.gross - prm.md_std - CASE WHEN s.gross <= 100000 THEN prm.md_exempt
                                        WHEN s.gross <= 125000 THEN prm.md_exempt / 2
                                        WHEN s.gross <= 150000 THEN prm.md_exempt / 4
                                        ELSE 0 END, 0) AS md_taxable,
        MIN(s.gross, prm.ss_base) * prm.ss_rate + s.gross * prm.medicare_rate AS fica_tax
    FROM v_income_scenarios s
    CROSS JOIN params prm
),
bracket_tax AS (
    SELECT
        b.county_fips, b.scenario, b.gross,
        SUM(CASE WHEN t.jurisdiction = 'FEDERAL'
                 THEN t.rate * MAX(MIN(b.fed_taxable, t.bracket_ceiling) - t.bracket_floor, 0) ELSE 0 END) AS federal_tax,
        SUM(CASE WHEN t.jurisdiction = 'MD_STATE'
                 THEN t.rate * MAX(MIN(b.md_taxable, t.bracket_ceiling) - t.bracket_floor, 0) ELSE 0 END)  AS state_tax,
        SUM(CASE WHEN t.jurisdiction = b.county_fips
                 THEN t.rate * MAX(MIN(b.md_taxable, t.bracket_ceiling) - t.bracket_floor, 0) ELSE 0 END)  AS local_tax
    FROM base b
    JOIN tax_brackets t ON t.jurisdiction IN ('FEDERAL', 'MD_STATE', b.county_fips)
    GROUP BY b.county_fips, b.scenario, b.gross
)
SELECT
    b.county_fips,
    b.scenario,
    b.gross,
    ROUND(t.federal_tax, 0) AS federal_tax,
    ROUND(t.state_tax, 0)   AS state_tax,
    ROUND(t.local_tax, 0)   AS local_tax,
    ROUND(b.fica_tax, 0)    AS fica_tax,
    ROUND(b.gross - t.federal_tax - t.state_tax - t.local_tax - b.fica_tax, 0) AS take_home_annual
FROM base b
JOIN bracket_tax t
  ON t.county_fips = b.county_fips AND t.scenario = b.scenario AND t.gross = b.gross;

DROP VIEW IF EXISTS v_take_home;
CREATE VIEW v_take_home AS
SELECT * FROM v_take_home_all WHERE scenario = 'entry';

-- 4. Lowest salary that passes each rule for a one-bedroom at the FY2027 Fair Market Rent.
DROP VIEW IF EXISTS v_salary_needed;
CREATE VIEW v_salary_needed AS
WITH params AS (
    SELECT
        MAX(CASE WHEN assumption = 'rent_rule_share_of_gross' THEN value END) AS rule30,
        MAX(CASE WHEN assumption = 'needs_share_of_take_home' THEN value END) AS needs_share,
        MAX(CASE WHEN assumption = 'other_needs_monthly'      THEN value END) AS other_needs
    FROM assumptions
)
SELECT
    th.county_fips,
    MIN(CASE WHEN f.fmr_monthly <= prm.rule30 * th.gross / 12.0 THEN th.gross END) AS salary_needed_30_rule,
    MIN(CASE WHEN f.fmr_monthly + prm.other_needs <= prm.needs_share * th.take_home_annual / 12.0
             THEN th.gross END) AS salary_needed_50_30_20
FROM v_take_home_all th
JOIN hud_fmr f ON f.county_fips = th.county_fips AND f.fmr_fiscal_year = 2027 AND f.bedrooms = 1
CROSS JOIN params prm
WHERE th.scenario = 'grid'
GROUP BY th.county_fips;

-- 5. The main county table: one row per county, everything the dashboard needs.
DROP VIEW IF EXISTS v_county_rent_vs_pay;
CREATE VIEW v_county_rent_vs_pay AS
WITH params AS (
    SELECT
        MAX(CASE WHEN assumption = 'rent_rule_share_of_gross' THEN value END) AS rule30,
        MAX(CASE WHEN assumption = 'needs_share_of_take_home' THEN value END) AS needs_share,
        MAX(CASE WHEN assumption = 'other_needs_monthly'      THEN value END) AS other_needs
    FROM assumptions
),
rent AS (
    SELECT county_fips,
           MAX(CASE WHEN bedrooms = 0 THEN fmr_monthly END) AS fmr_studio_2027,
           MAX(CASE WHEN bedrooms = 1 THEN fmr_monthly END) AS fmr_1br_2027
    FROM hud_fmr
    WHERE fmr_fiscal_year = 2027
    GROUP BY county_fips
)
SELECT
    c.county_fips,
    c.county_name,
    c.county_name || ', Maryland'                            AS map_location,
    c.region,
    p.oews_area_name                                         AS wage_area,
    r.fmr_studio_2027,
    r.fmr_1br_2027,
    a.median_gross_rent                                      AS acs_median_gross_rent,
    a.median_household_income                                AS acs_median_household_income,
    p.entry_annual_pay,
    p.median_annual_pay,
    ROUND(p.entry_annual_pay / 12.0, 0)                      AS entry_monthly_gross,
    ROUND(th.take_home_annual / 12.0, 0)                     AS entry_monthly_take_home,
    ROUND(r.fmr_1br_2027 / (p.entry_annual_pay / 12.0), 3)   AS rent_share_of_gross,
    ROUND(r.fmr_1br_2027 / (th.take_home_annual / 12.0), 3)  AS rent_share_of_take_home,
    CASE WHEN r.fmr_1br_2027 <= prm.rule30 * p.entry_annual_pay / 12.0
         THEN 'Pass' ELSE 'Fail' END                         AS passes_30_rule,
    ROUND(prm.rule30 * p.entry_annual_pay / 12.0, 0)         AS max_rent_30_rule,
    ROUND((r.fmr_1br_2027 + prm.other_needs) / (th.take_home_annual / 12.0), 3) AS needs_share_of_take_home,
    CASE WHEN r.fmr_1br_2027 + prm.other_needs <= prm.needs_share * th.take_home_annual / 12.0
         THEN 'Pass' ELSE 'Fail' END                         AS passes_50_30_20,
    ROUND(prm.needs_share * th.take_home_annual / 12.0 - prm.other_needs, 0)    AS max_rent_50_30_20,
    sn.salary_needed_30_rule,
    sn.salary_needed_50_30_20,
    CASE WHEN r.fmr_1br_2027 + prm.other_needs <= prm.needs_share * thm.take_home_annual / 12.0
         THEN 'Pass' ELSE 'Fail' END                         AS passes_50_30_20_at_median_pay,
    ROUND(a.median_gross_rent / (a.median_household_income / 12.0), 3)          AS typical_household_rent_burden
FROM counties c
JOIN rent r          ON r.county_fips = c.county_fips
JOIN acs a           ON a.county_fips = c.county_fips
JOIN v_area_pay p    ON p.oews_area_code = c.oews_area_code
JOIN v_take_home th  ON th.county_fips = c.county_fips
JOIN v_take_home_all thm ON thm.county_fips = c.county_fips AND thm.scenario = 'median'
JOIN v_salary_needed sn  ON sn.county_fips = c.county_fips
CROSS JOIN params prm;

-- 6. Rent trend: one-bedroom FMR by fiscal year, with the 2025 entry wage held constant.
DROP VIEW IF EXISTS v_rent_trend;
CREATE VIEW v_rent_trend AS
SELECT
    c.county_fips,
    c.county_name,
    c.region,
    f.fmr_fiscal_year,
    f.fmr_monthly                                               AS fmr_1br,
    ROUND(f.fmr_monthly / (p.entry_annual_pay / 12.0), 3)       AS rent_share_of_2025_entry_pay,
    ROUND(f.fmr_monthly * 12 / 0.30 / 100.0, 0) * 100                        AS salary_needed_30_rule
FROM hud_fmr f
JOIN counties c   ON c.county_fips = f.county_fips
JOIN v_area_pay p ON p.oews_area_code = c.oews_area_code
WHERE f.bedrooms = 1;
