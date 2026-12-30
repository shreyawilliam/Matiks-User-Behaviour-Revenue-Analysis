/* ============================================================
   MATIKS USER DATA - ANALYSIS (PostgreSQL)
   Snapshot: one row per user, 10,000 users, last logins 2025-04-22 to 2025-05-21
   Cleaning done in Excel before import (raw columns kept, clean versions added):
   - Dates standardised to YYYY-MM-DD
   - total_hours_played recalculated as sessions x avg duration / 60 (recalc_total_hours_played)
   - 206 rows with last_login before signup: flagged (date_issue = 1), lifespan left blank
   - 17 free-tier rows with 0 purchases but revenue > 0: set to 0 in clean_total_revenue_usd
   - 1 Silver-tier row with 7 purchases and no revenue: left as is
   - 55 shared emails: users kept (User_ID is unique)
   Cleaning done in SQL (inside the view): 11 negative session durations set to NULL
   ============================================================ */

-- SECTION 1: SETUP
-- SECTION 2: AUDIT CHECKS
-- SECTION 3: VIEW users_analysis
-- SECTION 4: ANALYSIS

CREATE TABLE users (
  user_id text PRIMARY KEY,
  username text,
  email text,
  signup_date date,
  country text,
  age int,
  gender text,
  device_type text,
  game_title text,
  total_play_sessions int,
  avg_session_duration_min numeric,
  total_hours_played numeric,
  recalc_total_hours_played numeric,
  in_game_purchases_count int,
  total_revenue_usd numeric,
  clean_total_revenue_usd numeric,
  last_login date,
  subscription_tier text,
  referral_source text,
  preferred_game_mode text,
  rank_tier text,
  achievement_score int,
  lifespan_days int,
  date_issue int,
  days_since_last_login int,
  payer_flag text,
  signup_month text
);

-- Data Import Audit

-- Check: no NULL revenue (a NULL would silently fall into the 'Low' tier)
SELECT COUNT(*) AS null_revenue
FROM users WHERE clean_total_revenue_usd IS NULL;              -- expect 0

-- Check: payer_flag agrees with cleaned revenue
SELECT payer_flag, COUNT(*), MIN(clean_total_revenue_usd), MAX(clean_total_revenue_usd)
FROM users GROUP BY payer_flag;                                 -- Non-payer: 18 rows, all 0

-- Check: days_since_last_login matches the snapshot date minus last_login
SELECT COUNT(*) AS mismatches
FROM users
WHERE days_since_last_login <> (SELECT MAX(last_login) FROM users) - last_login;  -- expect 0

SELECT
  COUNT(*) AS total_rows,                                        -- 10,000
  COUNT(DISTINCT user_id) AS unique_users,                       -- 10,000
  COUNT(*) FILTER (WHERE lifespan_days IS NULL) AS null_lifespan, -- 206
  SUM(date_issue) AS date_issues,                                -- 206
  MIN(last_login) AS last_login_min,                                -- 2025-04-22
  MAX(last_login) AS last_login_max,                             -- 2025-05-21
  ROUND(SUM(clean_total_revenue_usd),2) AS total_revenue         -- 500955.37
FROM users;

-- Revenue Distribution

SELECT COUNT(*) AS users,
  COUNT(*) FILTER (WHERE clean_total_revenue_usd = 0) AS zero_revenue_users,
  ROUND(AVG(clean_total_revenue_usd),2) AS avg_rev,
  ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY clean_total_revenue_usd)::numeric,2) AS median_rev,
  ROUND(PERCENTILE_CONT(0.9) WITHIN GROUP (ORDER BY clean_total_revenue_usd)::numeric,2) AS p90_rev,
  MAX(clean_total_revenue_usd) AS max_rev
FROM users;

SELECT MIN(age), MAX(age) FROM users;

DROP VIEW IF EXISTS users_analysis;
CREATE VIEW users_analysis AS
WITH cut AS (
  SELECT PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY clean_total_revenue_usd) AS p50,
         PERCENTILE_CONT(0.9) WITHIN GROUP (ORDER BY clean_total_revenue_usd) AS p90
  FROM users
),
dur AS (
  SELECT PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY avg_session_duration_min) AS d25,
         PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY avg_session_duration_min) AS d75
  FROM users
  WHERE avg_session_duration_min >= 0
)
SELECT u.*,
  (u.avg_session_duration_min < 0) AS flag_neg_duration,
  CASE WHEN u.avg_session_duration_min < 0 THEN NULL
       ELSE u.avg_session_duration_min END AS duration_clean,
  CASE WHEN u.avg_session_duration_min < 0 THEN NULL
       ELSE u.recalc_total_hours_played END AS hours_clean,
  CASE
    WHEN u.age BETWEEN 13 AND 17 THEN 'Teen (13-17)'
    WHEN u.age BETWEEN 18 AND 24 THEN 'Young Adult (18-24)'
    WHEN u.age BETWEEN 25 AND 34 THEN 'Adult (25-34)'
    WHEN u.age BETWEEN 35 AND 49 THEN 'Mature (35-49)'
    ELSE 'Other / Check'
  END AS age_group,
  CASE WHEN u.clean_total_revenue_usd >= c.p90 THEN 'High'
       WHEN u.clean_total_revenue_usd >= c.p50 THEN 'Mid'
       ELSE 'Low' END AS spend_tier,
  CASE WHEN u.avg_session_duration_min < 0 THEN NULL
       WHEN u.avg_session_duration_min < d.d25 THEN 'Short'
       WHEN u.avg_session_duration_min <= d.d75 THEN 'Medium'
       ELSE 'Long' END AS session_length_group
FROM users u CROSS JOIN cut c CROSS JOIN dur d;

SELECT age_group, MIN(age), MAX(age), COUNT(*)
FROM users_analysis
GROUP BY age_group
ORDER BY MIN(age);

--How much money does each spend tier bring in

SELECT spend_tier,
  COUNT(*) AS users,
  ROUND(MIN(clean_total_revenue_usd),2) AS min_rev,
  ROUND(MAX(clean_total_revenue_usd),2) AS max_rev,
  ROUND(SUM(clean_total_revenue_usd),0) AS revenue,
  ROUND(100.0*SUM(clean_total_revenue_usd)/SUM(SUM(clean_total_revenue_usd)) OVER (),1) AS pct_of_revenue
FROM users_analysis
GROUP BY spend_tier
ORDER BY min_rev DESC;

--Session length spread
-- Check: spread of average session duration (minutes), all users
-- Result: min -5.64, p25 23.2, median 29.9, p75 36.9, max 75.62
-- Finding: negative minimum is impossible -> 11 rows handled in the view (set to NULL).
-- The quartiles (computed on non-negative rows inside the view) define Short / Medium / Long.
SELECT MIN(avg_session_duration_min) AS min_s,
  ROUND(PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY avg_session_duration_min)::numeric,1) AS p25,
  ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY avg_session_duration_min)::numeric,1) AS p50,
  ROUND(PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY avg_session_duration_min)::numeric,1) AS p75,
  MAX(avg_session_duration_min) AS max_s
FROM users;

SELECT
  COUNT(*) FILTER (WHERE avg_session_duration_min < 0) AS neg_duration,
  COUNT(*) FILTER (WHERE avg_session_duration_min = 0) AS zero_duration,
  COUNT(*) FILTER (WHERE recalc_total_hours_played < 0) AS neg_recalc_hours,
  MIN(total_play_sessions) AS min_sessions, MAX(total_play_sessions) AS max_sessions,
  MIN(in_game_purchases_count) AS min_purchases, MAX(in_game_purchases_count) AS max_purchases,
  MIN(achievement_score) AS min_score
FROM users;

SELECT session_length_group,
  COUNT(*) AS users,
  ROUND(MIN(avg_session_duration_min)::numeric,1) AS min_dur,
  ROUND(MAX(avg_session_duration_min)::numeric,1) AS max_dur
FROM users_analysis
GROUP BY session_length_group
ORDER BY min_dur;

-- Overview KPIs

SELECT COUNT(*) AS users,
  ROUND(100.0*COUNT(*) FILTER (WHERE payer_flag='Payer')/COUNT(*),1) AS payer_pct,
  ROUND(SUM(clean_total_revenue_usd),0) AS total_revenue,
  ROUND(AVG(clean_total_revenue_usd),2) AS arpu,
  ROUND(AVG(clean_total_revenue_usd) FILTER (WHERE payer_flag='Payer'),2) AS arppu,
  ROUND(AVG(total_play_sessions),1) AS avg_sessions,
  ROUND(AVG(duration_clean),1) AS avg_session_min
FROM users_analysis;

-- Q1: Which devices produce the most high spenders?
SELECT device_type,
  COUNT(*) AS users,
  ROUND(100.0*COUNT(*) FILTER (WHERE spend_tier='High')/COUNT(*),1) AS pct_high,
  ROUND(AVG(clean_total_revenue_usd),2) AS arpu
FROM users_analysis
GROUP BY device_type
ORDER BY pct_high DESC;

-- Q2: Does subscription tier relate to high spending?
SELECT subscription_tier,
  COUNT(*) AS users,
  ROUND(100.0*COUNT(*) FILTER (WHERE spend_tier='High')/COUNT(*),1) AS pct_high,
  ROUND(AVG(clean_total_revenue_usd),2) AS arpu
FROM users_analysis
GROUP BY subscription_tier
ORDER BY pct_high DESC;

-- Q3: Which referral sources bring the best users?
SELECT referral_source,
  COUNT(*) AS users,
  ROUND(100.0*COUNT(*) FILTER (WHERE spend_tier='High')/COUNT(*),1) AS pct_high,
  ROUND(AVG(clean_total_revenue_usd),2) AS arpu
FROM users_analysis
GROUP BY referral_source
ORDER BY pct_high DESC;

-- Q4a: Do users who play more sessions spend more?
SELECT
  CASE WHEN total_play_sessions < 15 THEN '1. Low (under 15)'
       WHEN total_play_sessions < 25 THEN '2. Medium (15-24)'
       ELSE '3. High (25+)' END AS session_group,
  COUNT(*) AS users,
  ROUND(AVG(clean_total_revenue_usd),2) AS arpu,
  ROUND(100.0*COUNT(*) FILTER (WHERE spend_tier='High')/COUNT(*),1) AS pct_high
FROM users_analysis
GROUP BY 1
ORDER BY 1;

-- Q4b: Do users who make more purchases spend more?
SELECT
  CASE WHEN in_game_purchases_count < 4 THEN '1. Few (0-3)'
       WHEN in_game_purchases_count < 7 THEN '2. Some (4-6)'
       ELSE '3. Many (7+)' END AS purchase_group,
  COUNT(*) AS users,
  ROUND(AVG(clean_total_revenue_usd),2) AS arpu,
  ROUND(100.0*COUNT(*) FILTER (WHERE spend_tier='High')/COUNT(*),1) AS pct_high
FROM users_analysis
GROUP BY 1
ORDER BY 1;

-- Q4c: Do users who logged in more recently spend more?
SELECT
  CASE WHEN days_since_last_login < 10 THEN '1. Recent (0-9 days)'
       WHEN days_since_last_login < 20 THEN '2. Middle (10-19 days)'
       ELSE '3. Longest gap (20-29 days)' END AS login_gap_group,
  COUNT(*) AS users,
  ROUND(AVG(clean_total_revenue_usd),2) AS arpu,
  ROUND(100.0*COUNT(*) FILTER (WHERE spend_tier='High')/COUNT(*),1) AS pct_high
FROM users_analysis
WHERE date_issue = 0
GROUP BY 1
ORDER BY 1;

-- Q4d: Recency group, mean vs median
SELECT
  CASE WHEN days_since_last_login BETWEEN 0 AND 9 THEN '1. Recent (0-9 days)'
       WHEN days_since_last_login BETWEEN 10 AND 19 THEN '2. Middle (10-19 days)'
       ELSE '3. Longest gap (20-29 days)' END AS login_gap_group,
  COUNT(*) AS users,
  ROUND(AVG(clean_total_revenue_usd),2) AS arpu,
  ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY clean_total_revenue_usd)::numeric,2) AS median_rev
FROM users_analysis
WHERE date_issue = 0
GROUP BY 1
ORDER BY 1;

-- Q5a: Which games produce the most high spenders?
SELECT game_title,
  COUNT(*) AS users,
  ROUND(100.0*COUNT(*) FILTER (WHERE spend_tier='High')/COUNT(*),1) AS pct_high,
  ROUND(AVG(clean_total_revenue_usd),2) AS arpu
FROM users_analysis
GROUP BY game_title
ORDER BY pct_high DESC;

-- Q5b: Which game modes produce the most high spenders?
SELECT preferred_game_mode,
  COUNT(*) AS users,
  ROUND(100.0*COUNT(*) FILTER (WHERE spend_tier='High')/COUNT(*),1) AS pct_high,
  ROUND(AVG(clean_total_revenue_usd),2) AS arpu
FROM users_analysis
GROUP BY preferred_game_mode
ORDER BY pct_high DESC;

-- Q5c: Which age groups produce the most high spenders?
SELECT age_group,
  COUNT(*) AS users,
  ROUND(100.0*COUNT(*) FILTER (WHERE spend_tier='High')/COUNT(*),1) AS pct_high,
  ROUND(AVG(clean_total_revenue_usd),2) AS arpu
FROM users_analysis
GROUP BY age_group
ORDER BY MIN(age);

-- Q5d: Do short-session users spend less?
SELECT session_length_group,
  COUNT(*) AS users,
  ROUND(100.0*COUNT(*) FILTER (WHERE spend_tier='High')/COUNT(*),1) AS pct_high,
  ROUND(AVG(clean_total_revenue_usd),2) AS arpu
FROM users_analysis
WHERE session_length_group IS NOT NULL
GROUP BY session_length_group
ORDER BY MIN(duration_clean);

-- Q6: Age group, mean vs. median revenue
SELECT age_group,
  COUNT(*) AS users,
  ROUND(AVG(clean_total_revenue_usd),2) AS arpu,
  ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY clean_total_revenue_usd)::numeric,2) AS median_rev
FROM users_analysis
GROUP BY age_group
ORDER BY MIN(age);

-- Q7: Revenue per user by signup month
SELECT signup_month, COUNT(*) AS users,
  ROUND(AVG(clean_total_revenue_usd),2) AS arpu
FROM users_analysis
WHERE date_issue = 0
GROUP BY signup_month
ORDER BY signup_month;

-- Q8a: Device breakdown: size, revenue and engagement
SELECT device_type,
  COUNT(*) AS users,
  ROUND(SUM(clean_total_revenue_usd),0) AS total_revenue,
  ROUND(AVG(total_play_sessions),1) AS avg_sessions,
  ROUND(AVG(duration_clean),1) AS avg_session_min
FROM users_analysis
GROUP BY device_type
ORDER BY total_revenue DESC;

-- Q8b: Game mode breakdown: size, revenue and engagement
SELECT preferred_game_mode,
  COUNT(*) AS users,
  ROUND(SUM(clean_total_revenue_usd),0) AS total_revenue,
  ROUND(AVG(total_play_sessions),1) AS avg_sessions,
  ROUND(AVG(duration_clean),1) AS avg_session_min
FROM users_analysis
GROUP BY preferred_game_mode
ORDER BY total_revenue DESC;

-- Q9: Do high spenders play differently?
SELECT spend_tier,
  COUNT(*) AS users,
  ROUND(AVG(total_play_sessions),1) AS avg_sessions,
  ROUND(AVG(duration_clean),1) AS avg_session_min,
  ROUND(AVG(in_game_purchases_count),1) AS avg_purchases,
  ROUND(AVG(clean_total_revenue_usd),2) AS arpu
FROM users_analysis
GROUP BY spend_tier
ORDER BY MIN(clean_total_revenue_usd) DESC;

-- Q10: Gender breakdown: size, spend and high-spender share
SELECT gender,
  COUNT(*) AS users,
  ROUND(100.0*COUNT(*) FILTER (WHERE spend_tier='High')/COUNT(*),1) AS pct_high,
  ROUND(AVG(clean_total_revenue_usd),2) AS arpu
FROM users_analysis
GROUP BY gender
ORDER BY pct_high DESC;

SELECT * FROM users_analysis;

-- Q11a: How many countries, and how many users does each have?
-- Result: 243 countries/territories, 25 to 83 users each (average 41.2).
-- Finding: no country holds a meaningful share of the 10,000 users (largest = Korea, 83 users, 0.8%)
WITH country_counts AS (
  SELECT country, COUNT(*) AS users
  FROM users_analysis
  GROUP BY country
)
SELECT COUNT(*) AS countries,
  MIN(users) AS fewest_users,
  MAX(users) AS most_users,
  ROUND(AVG(users),1) AS avg_users
FROM country_counts;

-- Q11b: Top 10 countries by number of users, with high-spender share and ARPU
-- Result: the top 10 hold only ~617 users (about 6% of the base), 55 to 83 users each.
--Caution: ~55-83 users per country, so ARPU and high-spender % swing by chance and shouldn't be compared.
-- Finding: country is too thin to use as a segment. A regional view would need a
--   country-to-region mapping and more users per region.
SELECT country,
  COUNT(*) AS users,
  ROUND(100.0*COUNT(*) FILTER (WHERE spend_tier='High')/COUNT(*),1) AS pct_high,
  ROUND(AVG(clean_total_revenue_usd),2) AS arpu
FROM users_analysis
GROUP BY country
ORDER BY users DESC
LIMIT 10;