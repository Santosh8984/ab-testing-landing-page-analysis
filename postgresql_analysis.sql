-- PostgreSQL queries for Kaggle ab_data.csv imported as public.ab_testing.
-- Original column "group" must be quoted because GROUP is reserved.
 -- Convert timestamp to TIMESTAMP and converted to INTEGER before analysis.

-- 0. Create the import table if needed. Keep user_id NON-UNIQUE deliberately.
CREATE TABLE IF NOT EXISTS ab_testing (
    user_id BIGINT,
    "timestamp" TIMESTAMP,
    "group" VARCHAR(20),
    landing_page VARCHAR(20),
    converted INTEGER
);

-- Q1. Overall rows, distinct users and extra occurrences
SELECT COUNT(*) AS raw_rows,
       COUNT(DISTINCT user_id) AS distinct_users,
       COUNT(user_id) - COUNT(DISTINCT user_id) AS extra_user_id_occurrences
FROM ab_testing;

-- Q2. Missing values for each field
SELECT COUNT(*) FILTER (WHERE user_id IS NULL) AS missing_user_id,
       COUNT(*) FILTER (WHERE "timestamp" IS NULL) AS missing_timestamp,
       COUNT(*) FILTER (WHERE "group" IS NULL) AS missing_group,
       COUNT(*) FILTER (WHERE landing_page IS NULL) AS missing_landing_page,
       COUNT(*) FILTER (WHERE converted IS NULL) AS missing_converted
FROM ab_testing;

-- Q3. Arm counts and conversions (RAW DESCRIPTIVE, not validated user-level results)
SELECT "group", COUNT(*) AS rows,
       COUNT(DISTINCT user_id) AS distinct_users,
       COUNT(DISTINCT user_id) FILTER (WHERE converted = 1) AS converted_distinct_users,
       ROUND(100.0 * COUNT(DISTINCT user_id) FILTER (WHERE converted = 1)
           / NULLIF(COUNT(DISTINCT user_id),0),3) AS raw_conversion_rate_pct
FROM ab_testing
GROUP BY "group";

-- Q4. Detect users assigned to both groups
SELECT user_id, COUNT(DISTINCT "group") AS assigned_groups,
       COUNT(*) AS source_rows
FROM ab_testing
WHERE user_id IS NOT NULL
GROUP BY user_id
HAVING COUNT(DISTINCT "group") > 1
ORDER BY source_rows DESC, user_id;

-- Q5. Wrong page exposure rows
SELECT "group", COUNT(*) AS rows,
       COUNT(*) FILTER (WHERE ("group"='control' AND landing_page='new_page')
                             OR ("group"='treatment' AND landing_page='old_page')) AS mismatch_rows
FROM ab_testing
GROUP BY "group";

-- Q6. Build consistent user-level view for core comparisons.
-- Keep mismatches flagged; exclude cross-arm assignment conflicts;
-- repeated same-arm records use max(converted) = ever-converted assumption.
CREATE OR REPLACE VIEW ab_valid_users AS
WITH valid_events AS (
    SELECT user_id, "timestamp", lower(trim("group")) AS experiment_group,
           lower(trim(landing_page)) AS landing_page, converted
    FROM ab_testing
    WHERE user_id IS NOT NULL
      AND lower(trim("group")) IN ('control','treatment')
      AND lower(trim(landing_page)) IN ('old_page','new_page')
      AND converted IN (0,1)
), arm_counts AS (
    SELECT user_id
    FROM valid_events
    GROUP BY user_id
    HAVING COUNT(DISTINCT experiment_group) = 1
)
SELECT e.user_id,
       MAX(e.experiment_group) AS experiment_group,
       MAX(e.converted) AS converted,
       MIN(e."timestamp") AS first_timestamp,
       BOOL_OR(
           (e.experiment_group='control' AND e.landing_page <> 'old_page')
           OR (e.experiment_group='treatment' AND e.landing_page <> 'new_page')
       ) AS page_mismatch,
       COUNT(*) AS source_rows
FROM valid_events e
JOIN arm_counts a ON a.user_id = e.user_id
GROUP BY e.user_id;

-- Q7. Validated comparison: conversion rate by assigned group
SELECT experiment_group, COUNT(*) AS users, SUM(converted) AS conversions,
       ROUND(100.0 * SUM(converted)/NULLIF(COUNT(*),0),3) AS conversion_rate_pct
FROM ab_valid_users
GROUP BY experiment_group
ORDER BY experiment_group;

-- Q8. Absolute and relative lift
WITH rates AS (
   SELECT experiment_group, AVG(converted::NUMERIC) AS cr
   FROM ab_valid_users GROUP BY experiment_group
)
SELECT ROUND(c.cr*100,3) AS control_cr_pct,
       ROUND(t.cr*100,3) AS treatment_cr_pct,
       ROUND((t.cr-c.cr)*100,3) AS absolute_lift_pp,
       ROUND((t.cr-c.cr)/NULLIF(c.cr,0)*100,3) AS relative_lift_pct
FROM rates c CROSS JOIN rates t
WHERE c.experiment_group='control' AND t.experiment_group='treatment';

-- Q9. Daily trend (first logged day, not daily visits)
SELECT first_timestamp::DATE AS experiment_date,
       experiment_group, COUNT(*) AS users, SUM(converted) AS conversions,
       ROUND(100.0*SUM(converted)/NULLIF(COUNT(*),0),2) AS conversion_rate_pct
FROM ab_valid_users
WHERE first_timestamp IS NOT NULL
GROUP BY first_timestamp::DATE, experiment_group
ORDER BY experiment_date, experiment_group;

-- Q10. Mismatch rates in validated user-level sample
SELECT experiment_group, COUNT(*) AS users,
       COUNT(*) FILTER (WHERE page_mismatch) AS users_with_mismatch,
       ROUND(100.0*COUNT(*) FILTER (WHERE page_mismatch) / NULLIF(COUNT(*),0),2) AS mismatch_pct
FROM ab_valid_users
GROUP BY experiment_group;

-- For inference use the Python two-proportion test and CI on the SAME
-- user-level population. Do not claim significance from a rate comparison.
