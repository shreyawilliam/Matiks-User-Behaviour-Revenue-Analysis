# Matiks-User-Behaviour-Revenue-Analysis
Matiks is a Bengaluru-based competitive "mind sports" and social gaming platform that turns mental math, logic, and memory puzzles into fast-paced multiplayer games. Founded in 2024, Designed as a productive alternative to doomscrolling, Instead of long study sessions, the product relies on 60-second real-time 1v1 duels (Blitz, Fastest Finger First, Classical), solo puzzle feeds (SNAC), and user-generated brain games via Jelo (its AI no-code game creation engine). Matiks operates on a freemium, habit-led consumer model where top-of-funnel volume and retention precede aggressive monetization. 

This dataset was publicly distributed as part of an open hiring assessment by Matiks for Data Analyst in Product & Growth. All analysis, data modeling, and dashboarding were completed independently to demonstrate product analytics and user-behavior tracking skills. Original task: [add link]. Job description: [add link].

The task came with a user-level dataset. The brief was to analyse behavioural and revenue data and explain what is working, what is not, and where the opportunities lie, using an interactive dashboard and a short insights report.

The data covers 10,000 users of four game titles (BattleZone, MysticWar, QuestRaid, SpeedRun), played on PC, mobile and console. Each user has a subscription tier (Free, Silver, Gold, Platinum), a referral source, a preferred game mode, activity totals and lifetime revenue. It is a one-row-per-user snapshot, not an activity log, with last logins between 22 April and 21 May 2025.

Key metrics used throughout: total users, total revenue, ARPU (average revenue per user), median revenue, share of high spenders, and users active within 1, 7 and 30 days of the snapshot date (21 May 2025).

Insights and recommendations are provided on the following key areas:
Category 1: Revenue structure (how revenue is distributed across users)
Category 2: Segments and user attributes (device, tier, game, mode, referral source, age, gender, country)
Category 3: Engagement and high-value users (sessions, session length, purchases)
Category 4: Recency, churn and data coverage (what can and cannot be measured)

The SQL used to inspect and clean the data (audit checks and the users_analysis view) can be found in sql/matiks_analysis.sql.
Targeted SQL queries for each business question are in the same file, each with a comment stating the question and the result.
An interactive Power BI dashboard (3 pages) was built to explore the data. Annotated screenshots and a PDF export are in dashboard/.
The 4-slide insights report is at report/insights_report.pdf.

# Data Structure & Initial Checks
The data is a single table, users, with 10,000 records and 20 original columns, so there is no entity relationship diagram. The columns fall into five groups:
Group
Columns
Identity
user_id, username, email (personal fields, not used in the analysis)
Profile
signup_date, country, age, gender
Platform
device_type, game_title, preferred_game_mode, subscription_tier, referral_source, rank_tier
Engagement
total_play_sessions, avg_session_duration_min, total_hours_played, in_game_purchases_count, achievement_score, last_login
Revenue
total_revenue_usd (lifetime revenue per user)

Columns added during cleaning in Excel: recalc_total_hours_played, clean_total_revenue_usd, lifespan_days, date_issue, days_since_last_login, payer_flag, signup_month. Original columns were kept next to the cleaned versions.
Columns added in the SQL view users_analysis: flag_neg_duration, duration_clean, hours_clean, age_group, spend_tier, session_length_group.
Initial checks after loading into PostgreSQL:
Check
Result
Rows / unique user_id
10,000 / 10,000
Last login range
2025-04-22 to 2025-05-21
Total lifetime revenue (cleaned)
$500,955.37
Age range
13 to 49
Sessions / purchases range
6 to 42 / 0 to 17
Users with $0 revenue
18
Blank lifespans vs. flagged date issues
206 and 206 (they match)
Average session duration
min -5.64, max 75.62 (11 negative values found)

Dates were standardised to YYYY-MM-DD. The audit found no blank values, no fully duplicated rows and no age outliers.

# Executive Summary
Overview of Findings

Revenue is spread across the base. The top 10% of users bring 32.8% of revenue, the middle 40% bring 51.6%, and the bottom 50% bring 15.6%. Almost every user pays (99.8%), so the lever is how much users spend, not whether they pay.
Nothing in this data separates high-value users. Across eight ways of splitting users, average spend varies by about $2 or less in seven of them, and high spenders behave like everyone else (about 20 sessions, 30 minutes per session, 5 purchases).
Churn and retention cannot be measured here. Every user logged in within the 30 days before the snapshot and there is no activity history, so the data cannot show who has left. The next step is better tracking, not targeting.

Dashboard overview

# Insights Deep Dive

Category 1: Revenue structure
1. Revenue comes from a broad base. 10,000 users generated $500,955 in lifetime revenue. High spenders (the top 10%, about $116 and above) bring $164,463 (32.8%). Mid spenders (the next 40%) bring $258,444 (51.6%), and Low spenders (the bottom 50%) bring $78,048 (15.6%). The largest single spender is $428.59.
2. A minority of larger spenders pulls the average up. The average user spends $50.10, but the median user spends $34.66.
3. Almost every user pays. 9,982 of 10,000 users (99.8%) have spent something. Only 18 are at $0, so payer conversion is not a useful lever.
4. Signup month does not predict spend. Each monthly cohort holds about 400 users, and average lifetime spend per cohort ranges from about $46 to $55 with no trend. The first and last months (May 2023 and May 2025) hold fewer users and are probably partial months.

Revenue by spend tier

Category 2: Segments and user attributes
1. Spend is nearly identical across segments. Benchmark: average spend $50.10, 10% of users are high spenders.
Segmentation
Avg spend per user (range)
High-spender share (range)
Device
$49.67 to $50.62
9.4% to 10.4%
Subscription tier
$49.36 to $50.42
9.5% to 10.4%
Referral source
$49.45 to $50.70
9.2% to 10.8%
Game
$48.91 to $51.07
9.1% to 10.3%
Game mode
$49.55 to $50.40
9.8% to 10.4%
Gender
$49.78 to $50.29
9.9% to 10.1%
Session length
$49.53 to $51.41
9.6% to 10.8%
Age group
$49.08 to $53.26
9.4% to 11.9%

2. Age is the only visible gap, and it is weak. Teens (13-17, 1,330 users) average $53.26 and 11.9% are high spenders. Their median spend is 35.81,closetoYoungAdults(33.37), Adults (35.65)andMatureusers(34.28), so a few large spenders pull the teen average up.
3. Free users spend as much as Platinum users. $50.25 versus $50.37 average spend, so paid tiers may not be adding spend.
4. Referral source and country are not reliable levers. Referral sources differ by about $1.25 (Ads $50.70, Social Media $49.45). Country has 243 countries and territories with 25 to 83 users each, too thin to compare. Spend and high-spender share swing widely at that sample size (ARPU $41.58 to $57.64 across the ten largest), so country was not used as a segment.

Spend per user by segment

Category 3: Engagement and high-value users
1. High spenders play the same as everyone else.
Spend tier
Users
Avg sessions
Avg session (min)
Avg purchases
High
1,000
19.8
29.6
5.0
Mid
4,000
19.9
30.1
5.0
Low
5,000
20.1
30.1
5.0

2. Session count and purchase count do not predict spend. Average spend by sessions: under 15 sessions $53.98 (1,044 users), 15-24 $49.67 (7,391), 25+ $49.50 (1,565). By purchases: 0-3 $47.50 (2,691), 4-6 $51.88 (4,968), 7+ $49.29 (2,341). The "many purchases" group does not spend more than the "some purchases" group.
3. Short sessions are not a sign of low value. Short-session users (under about 23 minutes) average $51.41, Medium $49.53 and Long $50.04.
4. Revenue does not track purchase count. High and low spenders make the same number of purchases but differ about 10x in total spend. How revenue is recorded (item prices, bundles, subscriptions) is worth checking with the team.

Category 4: Recency, churn and data coverage
1. Active users, as of 21 May 2025. 2,303 users (23%) logged in within 7 days of the snapshot, and all 10,000 within 30 days. This is a proxy for DAU/WAU/MAU, not the real metric.
2. Days since last login is a weak signal at best.
Days since last login
Users
Avg spend
Median spend
High-spender share
0-9
3,272
$52.17
$36.01
11.2%
10-19
3,300
$49.34
$33.22
9.5%
20-29
3,222
$48.67
$34.51
9.2%

Recent users spend slightly more on average, but the medians do not fall steadily as the gap grows, so inactivity is not clearly linked to lower spend. These figures exclude the 206 users whose last login is before their signup date.
3. No one has left yet. Every user logged in within the 30 days before the snapshot, so no user can be confirmed as churned. Users who have already left are probably missing from the data (survivorship).
4. What the data cannot show. DAU/WAU/MAU trends, retention, true churn, high-retention users, funnels, revenue over time (there are no purchase dates, so the signup-month chart shows lifetime revenue per cohort), and channel ROI (there is no acquisition cost).

# Recommendations

Based on the insights and findings above, we would recommend the Matiks product and growth teams consider the following:
Observation: Free users spend as much as Platinum users ($50.25 vs $50.37). Recommendation: Test what each subscription tier delivers, since the paid tiers may not be adding spend.
Observation: High and low spenders make the same number of purchases but spend about 10x more in total, and spend does not rise with purchase count. Recommendation: Find out what drives revenue. Check how it is recorded (item prices, bundles, subscriptions) before designing offers.
Observation: The middle 40% of users bring 51.6% of revenue. Recommendation: Run offer experiments on this group with a controlled A/B test, and measure the ARPU lift against a control group.
Observation: Retention, churn and funnels could not be measured, and the data had quality issues (206 users with a last login before signup, 11 negative session lengths, original hours inconsistent with sessions x duration). Recommendation: Start tracking daily session events, purchase timestamps and onboarding events, and add basic data validation.
Observation: Users aged 13-17 are 13.3% of the base (1,330 users). Recommendation: Review spending by under-18 users, and check parental controls and compliance before designing any offers aimed at them.

# Assumptions and Caveats

1. Throughout the analysis, several assumptions were made to manage challenges with the data:

2. Snapshot date: the latest login in the data (21 May 2025) is treated as "today". The real extraction date is unknown, so inactivity may be understated.

3. Revenue is lifetime revenue per user. Older signup cohorts have had longer to spend, so cohort comparisons are approximate.

4. 206 users had a last login before their signup date. These were flagged, their lifespan was left blank, and they are excluded from login-gap analysis. They are kept for revenue and segment analysis.

5. 17 free-tier users had revenue but no purchases. Their revenue was set to 0 in clean_total_revenue_usd. This assumes revenue should follow purchases, although the data shows the two do not track each other closely. The effect is small (17 rows).

6. 1 Silver-tier user had 7 purchases and missing revenue. The row was left as is.

7. 11 users had a negative average session duration. These were set to NULL in the view and excluded from session-length and playtime analysis.

8. Total hours were recalculated as sessions x average session duration / 60, because only 0.4% of rows had original hours within 10% of that figure (a one-off check, not in the SQL file). Original hours were kept, and hours are not used in any finding.

9. 55 rows shared an email address with another row. They were kept as separate users because user_id is unique. Email is not used in the analysis.

10. Group cutoffs are judgement calls: age bands, login-gap bands (0-9, 10-19, 20-29 days) and the session and purchase groups. Spend tiers (top 10% / next 40% / bottom 50%) and session-length groups (quartiles of non-negative durations) are based on this dataset's distribution, so they are relative to it.

11. Country looks unvalidated (it includes territories with almost no population) and was not used as a segment. Rank tier was not analysed.

