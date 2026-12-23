-- The questions the project answers. Each query runs on the views in 02_views.sql.

-- Q1. Rent as a share of entry-level analyst pay, by county (cheapest share first).
SELECT county_name, region, fmr_1br_2027, entry_annual_pay,
       rent_share_of_gross, rent_share_of_take_home, passes_30_rule, passes_50_30_20
FROM v_county_rent_vs_pay
ORDER BY rent_share_of_gross;

-- Q2. How many counties pass each rule?
SELECT
    SUM(CASE WHEN passes_30_rule  = 'Pass' THEN 1 ELSE 0 END) AS counties_passing_30_rule,
    SUM(CASE WHEN passes_50_30_20 = 'Pass' THEN 1 ELSE 0 END) AS counties_passing_50_30_20,
    SUM(CASE WHEN passes_30_rule = 'Pass' AND passes_50_30_20 = 'Pass' THEN 1 ELSE 0 END) AS counties_passing_both,
    COUNT(*) AS counties_total
FROM v_county_rent_vs_pay;

-- Q3. Counties that fail, and how far over budget they are each month.
SELECT county_name, fmr_1br_2027, max_rent_30_rule,
       fmr_1br_2027 - max_rent_30_rule  AS over_30_rule_by,
       max_rent_50_30_20,
       fmr_1br_2027 - max_rent_50_30_20 AS over_50_30_20_by
FROM v_county_rent_vs_pay
WHERE passes_30_rule = 'Fail' OR passes_50_30_20 = 'Fail'
ORDER BY over_50_30_20_by DESC;

-- Q4. Region summary.
SELECT region,
       COUNT(*)                          AS counties,
       ROUND(AVG(fmr_1br_2027), 0)       AS avg_1br_rent,
       ROUND(AVG(entry_annual_pay), 0)   AS avg_entry_pay,
       ROUND(AVG(rent_share_of_gross), 3) AS avg_rent_share
FROM v_county_rent_vs_pay
GROUP BY region
ORDER BY avg_rent_share;

-- Q5. Rent change FY2022 to FY2027 and what it did to affordability (2025 pay held constant).
WITH t AS (
    SELECT county_name,
           MAX(CASE WHEN fmr_fiscal_year = 2022 THEN fmr_1br END) AS rent_2022,
           MAX(CASE WHEN fmr_fiscal_year = 2026 THEN fmr_1br END) AS rent_2026,
           MAX(CASE WHEN fmr_fiscal_year = 2027 THEN fmr_1br END) AS rent_2027,
           MAX(CASE WHEN fmr_fiscal_year = 2022 THEN rent_share_of_2025_entry_pay END) AS share_2022,
           MAX(CASE WHEN fmr_fiscal_year = 2027 THEN rent_share_of_2025_entry_pay END) AS share_2027,
           MAX(CASE WHEN fmr_fiscal_year = 2022 THEN salary_needed_30_rule END) AS salary_needed_2022,
           MAX(CASE WHEN fmr_fiscal_year = 2027 THEN salary_needed_30_rule END) AS salary_needed_2027
    FROM v_rent_trend
    GROUP BY county_name
)
SELECT *,
       ROUND(100.0 * (rent_2027 - rent_2022) / rent_2022, 1) AS pct_change_2022_2027,
       RANK() OVER (ORDER BY 1.0 * (rent_2027 - rent_2022) / rent_2022 DESC) AS rank_fastest_rising
FROM t
ORDER BY pct_change_2022_2027 DESC;

-- Q6. Entry pay vs. typical local household: where an entry analyst out-earns the median household.
SELECT county_name, entry_annual_pay, acs_median_household_income,
       entry_annual_pay - acs_median_household_income AS entry_minus_median_household,
       typical_household_rent_burden
FROM v_county_rent_vs_pay
ORDER BY entry_minus_median_household DESC;

-- Q7. What salary does each county take? Lowest salary (in $500 steps) that passes each rule,
--     next to the entry-level and median analyst pay there.
SELECT county_name, fmr_1br_2027, entry_annual_pay, median_annual_pay,
       salary_needed_30_rule, salary_needed_50_30_20, passes_50_30_20_at_median_pay
FROM v_county_rent_vs_pay
ORDER BY salary_needed_50_30_20;

-- Q8. Options that fit on entry pay (used in the README's recommendations):
--     a studio under the 30% rule, and half of a two-bedroom (shared evenly) under 50/30/20.
WITH units AS (
    SELECT county_fips,
           MAX(CASE WHEN bedrooms = 0 THEN fmr_monthly END) AS fmr_studio,
           MAX(CASE WHEN bedrooms = 2 THEN fmr_monthly END) AS fmr_2br
    FROM hud_fmr WHERE fmr_fiscal_year = 2027 GROUP BY county_fips
)
SELECT v.county_name, v.entry_annual_pay,
       u.fmr_studio,
       ROUND(u.fmr_studio / (v.entry_annual_pay / 12.0), 3)          AS studio_share_of_gross,
       CASE WHEN u.fmr_studio <= v.max_rent_30_rule THEN 'Pass' ELSE 'Fail' END AS studio_passes_30_rule,
       u.fmr_2br / 2.0                                                AS half_of_2br,
       v.max_rent_50_30_20,
       CASE WHEN u.fmr_2br / 2.0 <= v.max_rent_50_30_20 THEN 'Pass' ELSE 'Fail' END AS shared_2br_passes_50_30_20,
       v.salary_needed_30_rule - v.entry_annual_pay                   AS raise_needed_30_rule  -- negative = room to spare
FROM v_county_rent_vs_pay v JOIN units u USING (county_fips)
ORDER BY studio_share_of_gross;

-- Q9. Earn in one wage area, rent in another: one-bedroom rent in each county as a share of
--     entry pay in each wage area that has Maryland counties.
SELECT p.oews_area_name AS paid_in, v.county_name AS live_in, p.entry_annual_pay, v.fmr_1br_2027,
       ROUND(v.fmr_1br_2027 / (p.entry_annual_pay / 12.0), 3) AS rent_share_of_gross
FROM v_area_pay p CROSS JOIN v_county_rent_vs_pay v
WHERE p.oews_area_name LIKE 'Washington%' AND v.wage_area LIKE 'Baltimore%'
ORDER BY v.county_name;
