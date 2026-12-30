# Matiks User Behaviour & Revenue Analysis
Matiks is a Bengaluru-based competitive "mind sports" and social gaming platform that turns mental math, logic, and memory puzzles into fast-paced multiplayer games. Founded in 2024, Designed as a productive alternative to doomscrolling, Instead of long study sessions, the product relies on 60-second real-time 1v1 duels, solo puzzle feeds, and user-generated brain games via Jelo. Matiks operates on a freemium, habit-led consumer model where top-of-funnel volume and retention precede aggressive monetization. 

__This dataset was publicly distributed as part of an open hiring assessment by Matiks for Data Analyst in Product & Growth. All analysis, data modeling, and dashboarding were completed independently to demonstrate product analytics and user-behavior tracking skills.__ [Original task](https://docs.google.com/document/d/1dnTmFMUdVUNG4HuEhONNbpYk1Ls7FAubIP88jJnKnbU/edit?tab=t.0).

_The task came with a user-level dataset. The brief was to analyse behavioural and revenue data and explain what is working, what is not, and where the opportunities lie, using an interactive dashboard and a short insights report.
The data covers 10,000 users of four game titles (BattleZone, MysticWar, QuestRaid, SpeedRun), played on PC, mobile and console. Each user has a subscription tier (Free, Silver, Gold, Platinum), a referral source, a preferred game mode, activity totals and lifetime revenue. It is a one-row-per-user snapshot, not an activity log, with last logins between 22 April and 21 May 2025._

**Key metrics used throughout:** total users, total revenue, ARPU (average revenue per user), median revenue, share of high spenders, and users active within 1, 7 and 30 days of the snapshot date (21 May 2025).

Insights and recommendations are provided on the following key areas:
- **Category 1**: Revenue structure (how revenue is distributed across users)
- **Category 2**: Segments and user attributes (device, tier, game, mode, referral source, age, gender, country)
- **Category 3**: Engagement and high-value users (sessions, session length, purchases)
- **Category 4**: Recency, churn and data coverage (what can and cannot be measured)

### Tools Used & Delivarables

1. **Excel** and **SQL** used to inspect and clean the data (audit checks and the users_analysis view).

2. **[Targeted SQL queries](https://github.com/shreyawilliam/Matiks-User-Behaviour-Revenue-Analysis/blob/main/matiks_analysis.sql) for each business question** are in the same file, each with a comment stating the question and the [**results report**](https://github.com/shreyawilliam/Matiks-User-Behaviour-Revenue-Analysis/blob/main/results.md).

3. An **interactive Power BI dashboard** (3 pages) was built to explore the data. A [pdf export](https://github.com/shreyawilliam/Matiks-User-Behaviour-Revenue-Analysis/blob/main/matiks_analysis_visualisation.pdf) of the dashboard is also included

4. The 4-slide [**insights report**](https://github.com/shreyawilliam/Matiks-User-Behaviour-Revenue-Analysis/blob/main/Matiks%20User%20Behaviour%20%26%20Revenue%20Analysis%20Insights.pdf) is showcased

## Data Structure & Initial Checks
- The data is a single table, users, with 10,000 records and 20 original columns, so there is no entity relationship diagram. The columns fall into five groups:

<img width="470" height="370" alt="data structure" src="https://github.com/user-attachments/assets/9dcd90cc-c634-442a-a66d-82b95efb3b8e" />


- **Columns added during cleaning in Excel**: recalc_total_hours_played, clean_total_revenue_usd, lifespan_days, date_issue, days_since_last_login, payer_flag, signup_month. Original columns were kept next to the cleaned versions.


- **Columns added in the SQL view users_analysis**: flag_neg_duration, duration_clean, hours_clean, age_group, spend_tier, session_length_group.


- **Initial checks after loading into PostgreSQL**:

<img width="477" height="445" alt="initial checks" src="https://github.com/user-attachments/assets/48ff8282-3b1b-46ce-929f-bfa94fe098b8" />


- Dates were standardised to YYYY-MM-DD. The audit found no blank values, no fully duplicated rows and no age outliers.

## Executive Summary
 ### Overview of Findings

1. **Revenue is spread across the base**. The top 10% of users bring 32.8% of revenue, the middle 40% bring 51.6%, and the bottom 50% bring 15.6%. Almost every user pays (99.8%), so the lever is how much users spend, not whether they pay.
2. **Nothing in this data separates high-value users**. Across eight ways of splitting users, average spend varies by about $2 or less in seven of them, and high spenders behave like everyone else (about 20 sessions, 30 minutes per session, 5 purchases).
3. **Churn and retention cannot be measured here**. Every user logged in within the 30 days before the snapshot and there is no activity history, so the data cannot show who has left. The next step is better tracking, not targeting.

<img width="1165" height="662" alt="overview" src="https://github.com/user-attachments/assets/a43542f9-0ee9-49e4-8c06-d15bb6a92d78" />


## Insights Deep Dive

### Category 1: Revenue structure
1. **Revenue comes from a broad base**. 10,000 users generated $500,955 in lifetime revenue. High spenders (the top 10%, about $116 and above) bring $164,463 (32.8%). Mid spenders (the next 40%) bring $258,444 (51.6%), and Low spenders (the bottom 50%) bring $78,048 (15.6%). The largest single spender is $428.59.
2. **A minority of larger spenders pulls the average up**. The average user spends $50.10, but the median user spends $34.66.
3. **Almost every user pays**. 9,982 of 10,000 users (99.8%) have spent something. Only 18 are at $0, so payer conversion is not a useful lever.
4. **Signup month does not predict spend**. Each monthly cohort holds about 400 users, and average lifetime spend per cohort ranges from about $46 to $55 with no trend. The first and last months (May 2023 and May 2025) hold fewer users and are probably partial months.

<img width="342" height="264" alt="donut chart" src="https://github.com/user-attachments/assets/f2c9dc65-7696-48ba-bb9e-e5c1735c6ba2" />


### Category 2: Segments and user attributes
1. **Spend is nearly identical across segments**. Benchmark: average spend $50.10, 10% of users are high spenders.

<img width="410" height="464" alt="segments and user attributes" src="https://github.com/user-attachments/assets/505127b9-0d03-4a9c-8185-3a80beba283c" />


2. **Age is the only visible gap, and it is weak**. Teens (13-17, 1,330 users) average $53.26 and 11.9% are high spenders. Their median spend is 35.81,close to Young Adults(33.37), Adults (35.65)and Mature users(34.28), so a few large spenders pull the teen average up.
3. **Free users spend as much as Platinum users**. $50.25 versus $50.37 average spend, so paid tiers may not be adding spend.
4. **Referral source and country are not reliable levers**. Referral sources differ by about $1.25 (Ads $50.70, Social Media $49.45). Country has 243 countries and territories with 25 to 83 users each, too thin to compare. Spend and high-spender share swing widely at that sample size (ARPU $41.58 to $57.64 across the ten largest), so country was not used as a segment.

<img width="293" height="213" alt="device" src="https://github.com/user-attachments/assets/e3de4f54-81d2-4d04-b175-933d432588d5" /> <img width="277" height="211" alt="age group" src="https://github.com/user-attachments/assets/d2277ff6-4dfc-477a-b4fe-85d638ce9756" /> <img width="313" height="210" alt="subscription tier" src="https://github.com/user-attachments/assets/316c6d66-6764-4ffd-a789-c2e0a6f07ef6" /> <img width="291" height="257" alt="referral source" src="https://github.com/user-attachments/assets/0cc2a364-c088-4168-8c77-ebdec7e34350" /> <img width="356" height="255" alt="game" src="https://github.com/user-attachments/assets/69cc300d-a242-4e90-828b-e8a4a2eabb43" /> <img width="309" height="256" alt="game mode" src="https://github.com/user-attachments/assets/5a1bb350-440b-4a00-9f3a-05940281aa16" /> <img width="249" height="208" alt="gender" src="https://github.com/user-attachments/assets/bd0efa6a-a177-400b-859a-b42a52071891" />








### Category 3: Engagement and high-value users
1. **High spenders play the same as everyone else**.

<img width="642" height="154" alt="high spender" src="https://github.com/user-attachments/assets/bdbe47bb-8960-4da2-aa19-fa29d05d68f2" />


2. **Session count and purchase count do not predict spend**. Average spend by sessions: under 15 sessions $53.98 (1,044 users), 15-24 $49.67 (7,391), 25+ $49.50 (1,565). By purchases: 0-3 $47.50 (2,691), 4-6 $51.88 (4,968), 7+ $49.29 (2,341). The "many purchases" group does not spend more than the "some purchases" group.
3. **Short sessions are not a sign of low value**. Short-session users (under about 23 minutes) average $51.41, Medium $49.53 and Long $50.04.
4. **Revenue does not track purchase count**. High and low spenders make the same number of purchases but differ about 10x in total spend. How revenue is recorded (item prices, bundles, subscriptions) is worth checking with the team.

### Category 4: Recency, churn and data coverage
1. Active users, as of 21 May 2025. 2,303 users (23%) logged in within 7 days of the snapshot, and all 10,000 within 30 days. **This is a proxy for DAU/WAU/MAU, not the real metric.**
2. **Days since last login is a weak signal at best**.

<img width="640" height="212" alt="days since last login" src="https://github.com/user-attachments/assets/df8a72f4-04c4-4082-85f1-c3cf08c26ca4" />


Recent users spend slightly more on average, but the medians do not fall steadily as the gap grows, so inactivity is not clearly linked to lower spend. These figures exclude the 206 users whose last login is before their signup date.

3. **No one has left yet**. Every user logged in within the 30 days before the snapshot, so no user can be confirmed as churned. Users who have already left are probably missing from the data (survivorship).
4. **What the data cannot show** - DAU/WAU/MAU trends, retention, true churn, high-retention users, funnels, revenue over time (there are no purchase dates, so the signup-month chart shows lifetime revenue per cohort), and channel ROI (there is no acquisition cost).

## Recommendations

Based on the insights and findings above, we would recommend the Matiks product and growth teams consider the following:

1. **Observation**: Free users spend as much as Platinum users ($50.25 vs $50.37).

   **Recommendation**: Test what each subscription tier delivers, since the paid tiers may not be adding spend.
2. **Observation**: High and low spenders make the same number of purchases but spend about 10x more in total, and spend does not rise with purchase count.

   **Recommendation**: Find out what drives revenue. Check how it is recorded (item prices, bundles, subscriptions) before designing offers.
3. **Observation**: The middle 40% of users bring 51.6% of revenue.

   **Recommendation**: Run offer experiments on this group with a controlled A/B test, and measure the ARPU lift against a control group.
4. **Observation**: Retention, churn and funnels could not be measured, and the data had quality issues (206 users with a last login before signup, 11 negative session lengths, original hours inconsistent with sessions x duration).

   **Recommendation**: Start tracking daily session events, purchase timestamps and onboarding events, and add basic data validation.
5. **Observation**: Users aged 13-17 are 13.3% of the base (1,330 users).

   **Recommendation**: Review spending by under-18 users, and check parental controls and compliance before designing any offers aimed at them.

## Assumptions and Caveats

Throughout the analysis, several assumptions were made to manage challenges with the data:

1. Snapshot date: the latest login in the data (21 May 2025) is treated as "today". The real extraction date is unknown, so inactivity may be understated.

2. Revenue is lifetime revenue per user. Older signup cohorts have had longer to spend, so cohort comparisons are approximate.

3. 206 users had a last login before their signup date. These were flagged, their lifespan was left blank, and they are excluded from login-gap analysis. They are kept for revenue and segment analysis. All 206 users with a last login before signup date joined in April or May 2025, which suggests a tracking or data-generation issue for recent signups.

4. 17 free-tier users had revenue but no purchases. Their revenue was set to 0 in clean_total_revenue_usd. This assumes revenue should follow purchases, although the data shows the two do not track each other closely. The effect is small (17 rows).

5. 1 Silver-tier user had 7 purchases and missing revenue. The row was left as is.

6. 11 users had a negative average session duration. These were set to NULL in the view and excluded from session-length and playtime analysis.

7. Total hours were recalculated as sessions x average session duration / 60, because only 0.4% of rows had original hours within 10% of that figure (a one-off check, not in the SQL file). Original hours were kept, and hours are not used in any finding.

8. 55 rows shared an email address with another row. They were kept as separate users because user_id is unique. Email is not used in the analysis.

9. Group cutoffs are judgement calls: age bands, login-gap bands (0-9, 10-19, 20-29 days) and the session and purchase groups. Spend tiers (top 10% / next 40% / bottom 50%) and session-length groups (quartiles of non-negative durations) are based on this dataset's distribution, so they are relative to it.

10. Country looks unvalidated (it includes territories with almost no population) and was not used as a segment. Rank tier was not analysed.

SHREYA WILLIAM [LinkedIn](https://www.linkedin.com/in/shreya-william-a9188b210/)
