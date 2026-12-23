-- Maryland rent vs. entry-level analyst pay
-- Schema. Written for SQLite; uses standard SQL so it ports to SQL Server or Postgres with small changes.

DROP TABLE IF EXISTS counties;
CREATE TABLE counties (
    county_fips      TEXT PRIMARY KEY,   -- 5-digit FIPS, e.g. 24005
    county_name      TEXT NOT NULL,
    region           TEXT NOT NULL,
    oews_area_code   TEXT NOT NULL,      -- BLS wage area the county belongs to
    hud_area_fy2027  TEXT NOT NULL,
    hud_area_fy2022  TEXT NOT NULL
);

DROP TABLE IF EXISTS hud_fmr;
CREATE TABLE hud_fmr (
    county_fips      TEXT NOT NULL REFERENCES counties(county_fips),
    fmr_fiscal_year  INTEGER NOT NULL,   -- HUD fiscal year (FY2027 took effect Oct 1, 2026)
    bedrooms         INTEGER NOT NULL,   -- 0 = studio, 1, 2
    fmr_monthly      INTEGER NOT NULL,   -- gross rent incl. utilities, 40th percentile
    PRIMARY KEY (county_fips, fmr_fiscal_year, bedrooms)
);

DROP TABLE IF EXISTS acs;
CREATE TABLE acs (
    county_fips              TEXT PRIMARY KEY REFERENCES counties(county_fips),
    acs_period               TEXT NOT NULL,
    median_gross_rent        INTEGER NOT NULL,
    median_household_income  INTEGER NOT NULL
);

DROP TABLE IF EXISTS oews_wages;
CREATE TABLE oews_wages (
    oews_area_code  TEXT NOT NULL,
    oews_area_name  TEXT NOT NULL,
    soc_code        TEXT NOT NULL,
    occupation      TEXT NOT NULL,
    wage_year       INTEGER NOT NULL,
    annual_p10      INTEGER,
    annual_median   INTEGER,
    annual_p90      INTEGER,
    PRIMARY KEY (oews_area_code, soc_code, wage_year)
);

DROP TABLE IF EXISTS tax_brackets;
CREATE TABLE tax_brackets (
    jurisdiction    TEXT NOT NULL,       -- FEDERAL, MD_STATE, or a county FIPS for local tax
    bracket_floor   REAL NOT NULL,
    bracket_ceiling REAL NOT NULL,
    rate            REAL NOT NULL,
    note            TEXT
);

DROP TABLE IF EXISTS assumptions;
CREATE TABLE assumptions (
    assumption  TEXT PRIMARY KEY,
    value       REAL NOT NULL,
    note        TEXT
);
