# SQL Results

Aggregated outputs of the queries in [matiks_analysis.sql](matiks_analysis.sql), copied from pgAdmin. No user-level data is included. Query numbers match the comments in the SQL file.

Benchmarks used throughout: average spend per user $50.10, and 10% of users are High spenders by definition (top 10% by revenue).

## 1. Data checks

**Load check**

| Rows | Unique users | Blank lifespans | Date issues | First login | Last login | Total revenue (cleaned) |
|---|---|---|---|---|---|---|
| 10,000 | 10,000 | 206 | 206 | 2025-04-22 | 2025-05-21 | $500,955.37 |

**Revenue distribution**

| Users | Zero-revenue users | Average | Median | 90th percentile | Maximum |
|---|---|---|---|---|---|
| 10,000 | 18 | $50.10 | $34.66 | $115.67 | $428.59 |

**Overview KPIs**

| Users | Payers | Total revenue | ARPU | ARPPU | Avg sessions | Avg session (min) |
|---|---|---|---|---|---|---|
| 10,000 | 99.8% | $500,955 | $50.10 | $50.19 | 20.0 | 30.1 |

**Age groups (cutoff check)**

| Age group | Min age | Max age | Users |
|---|---|---|---|
| Teen | 13 | 17 | 1,330 |
| Young Adult | 18 | 24 | 1,906 |
| Adult | 25 | 34 | 2,712 |
| Mature | 35 | 49 | 4,052 |

**Session duration spread (minutes, all users)**

| Min | 25th percentile | Median | 75th percentile | Max |
|---|---|---|---|---|
| -5.64 | 23.2 | 29.9 | 36.9 | 75.62 |

**Range check**

| Negative durations | Zero durations | Negative recalculated hours | Sessions (min-max) | Purchases (min-max) | Min achievement score |
|---|---|---|---|---|---|
| 11 | 0 | 11 | 6 to 42 | 0 to 17 | 0 |

**Session length groups (after excluding the 11 negative values)**

| Group | Users | Min (min) | Max (min) |
|---|---|---|---|
| Flagged (excluded) | 11 | -5.6 | -0.2 |
| Short | 2,495 | 0.2 | 23.3 |
| Medium | 4,998 | 23.3 | 36.9 |
| Long | 2,496 | 36.9 | 75.6 |

## 2. Revenue structure

**Revenue by spend tier**

| Spend tier | Users | Min spend | Max spend | Revenue | Share of revenue |
|---|---|---|---|---|---|
| High | 1,000 | $115.71 | $428.59 | $164,463 | 32.8% |
| Mid | 4,000 | $34.66 | $115.67 | $258,444 | 51.6% |
| Low | 5,000 | $0.00 | $34.65 | $78,048 | 15.6% |

**Average lifetime revenue by signup month (Q7)**

Excludes the 206 users whose last login is before their signup date (183 signed up in 2025-05 and 23 in 2025-04; every other month is unchanged).

| Signup month | Users | Avg spend | Signup month | Users | Avg spend |
|---|---|---|---|---|---|
| 2023-05 | 146 | $50.49 | 2024-06 | 412 | $46.61 |
| 2023-06 | 397 | $55.09 | 2024-07 | 423 | $49.14 |
| 2023-07 | 419 | $51.60 | 2024-08 | 438 | $45.56 |
| 2023-08 | 437 | $50.63 | 2024-09 | 403 | $52.23 |
| 2023-09 | 423 | $50.10 | 2024-10 | 424 | $51.25 |
| 2023-10 | 389 | $52.20 | 2024-11 | 408 | $49.69 |
| 2023-11 | 384 | $50.06 | 2024-12 | 396 | $48.30 |
| 2023-12 | 419 | $53.90 | 2025-01 | 447 | $50.73 |
| 2024-01 | 446 | $50.43 | 2025-02 | 357 | $49.37 |
| 2024-02 | 425 | $47.34 | 2025-03 | 468 | $47.91 |
| 2024-03 | 396 | $51.67 | 2025-04 | 398 | $49.71 |
| 2024-04 | 412 | $50.32 | 2025-05 | 111 | $49.63 |
| 2024-05 | 416 | $48.28 | | | |

## 3. Segments (Q1, Q2, Q3, Q5a-d, Q8a-b, Q10, Q11)

High-spender % is the share of users in the group who are in the top 10% by spend.

**Device (Q1)**

| Device | Users | High-spender % | Avg spend |
|---|---|---|---|
| PC | 3,304 | 10.4% | $50.62 |
| Mobile | 3,301 | 10.2% | $50.01 |
| Console | 3,395 | 9.4% | $49.67 |

**Subscription tier (Q2)**

| Tier | Users | High-spender % | Avg spend |
|---|---|---|---|
| Silver | 2,522 | 10.4% | $50.42 |
| Free | 2,536 | 10.1% | $50.25 |
| Gold | 2,536 | 10.1% | $49.36 |
| Platinum | 2,406 | 9.5% | $50.37 |

**Referral source (Q3)**

| Source | Users | High-spender % | Avg spend |
|---|---|---|---|
| Ads | 2,490 | 10.8% | $50.70 |
| Organic | 2,571 | 10.4% | $50.25 |
| Friend | 2,484 | 9.5% | $49.97 |
| Social Media | 2,455 | 9.2% | $49.45 |

**Game (Q5a)**

| Game | Users | High-spender % | Avg spend |
|---|---|---|---|
| QuestRaid | 2,486 | 10.3% | $50.32 |
| BattleZone | 2,476 | 10.3% | $51.07 |
| MysticWar | 2,557 | 10.2% | $50.09 |
| SpeedRun | 2,481 | 9.1% | $48.91 |

**Game mode (Q5b)**

| Mode | Users | High-spender % | Avg spend |
|---|---|---|---|
| Multiplayer | 3,381 | 10.4% | $50.32 |
| Co-op | 3,351 | 9.8% | $50.40 |
| Solo | 3,268 | 9.8% | $49.55 |

**Age group (Q5c, Q6)**

| Age group | Users | High-spender % | Avg spend | Median spend |
|---|---|---|---|---|
| Teen (13-17) | 1,330 | 11.9% | $53.26 | $35.81 |
| Young Adult (18-24) | 1,906 | 10.4% | $49.96 | $33.37 |
| Adult (25-34) | 2,712 | 9.7% | $50.16 | $35.65 |
| Mature (35-49) | 4,052 | 9.4% | $49.08 | $34.28 |

**Session length group (Q5d)**

| Group | Users | High-spender % | Avg spend |
|---|---|---|---|
| Short | 2,495 | 10.8% | $51.41 |
| Medium | 4,998 | 9.6% | $49.53 |
| Long | 2,496 | 10.1% | $50.04 |

**Gender (Q10)**

| Gender | Users | High-spender % | Avg spend |
|---|---|---|---|
| Male | 3,366 | 10.1% | $49.78 |
| Other | 3,306 | 9.9% | $50.21 |
| Female | 3,328 | 9.9% | $50.29 |

**Size, revenue and engagement by device (Q8a)**

| Device | Users | Total revenue | Avg sessions | Avg session (min) |
|---|---|---|---|---|
| Console | 3,395 | $168,624 | 20.0 | 30.0 |
| PC | 3,304 | $167,233 | 20.0 | 30.2 |
| Mobile | 3,301 | $165,099 | 19.9 | 30.0 |

**Size, revenue and engagement by game mode (Q8b)**

| Game mode | Users | Total revenue | Avg sessions | Avg session (min) |
|---|---|---|---|---|
| Multiplayer | 3,381 | $170,143 | 20.0 | 30.0 |
| Co-op | 3,351 | $168,876 | 19.9 | 30.5 |
| Solo | 3,268 | $161,937 | 20.1 | 29.8 |

Total revenue is rounded to whole dollars.

**Country (Q11a, Q11b)**

243 countries and territories, with 25 to 83 users each (average 41.2).

| Country | Users | High-spender % | Avg spend |
|---|---|---|---|
| Korea | 83 | 15.7% | $52.30 |
| Congo | 73 | 11.0% | $50.23 |
| Ghana | 64 | 6.3% | $52.40 |
| Nauru | 60 | 10.0% | $49.26 |
| Marshall Islands | 57 | 1.8% | $41.58 |
| Nicaragua | 57 | 7.0% | $47.44 |
| Gibraltar | 57 | 10.5% | $49.19 |
| Mongolia | 56 | 14.3% | $57.64 |
| Australia | 55 | 7.3% | $52.01 |
| Malaysia | 55 | 7.3% | $42.09 |

Samples of 55 to 83 users per country are too small to compare, so spend and high-spender share swing widely.

## 4. Behaviour and recency

**Spend tier vs. behaviour (Q9)**

| Spend tier | Users | Avg sessions | Avg session (min) | Avg purchases | Avg spend |
|---|---|---|---|---|---|
| High | 1,000 | 19.8 | 29.6 | 5.0 | $164.46 |
| Mid | 4,000 | 19.9 | 30.1 | 5.0 | $64.61 |
| Low | 5,000 | 20.1 | 30.1 | 5.0 | $15.61 |

**Sessions (Q4a)**

| Sessions | Users | Avg spend | High-spender % |
|---|---|---|---|
| Low (under 15) | 1,044 | $53.98 | 10.4% |
| Medium (15-24) | 7,391 | $49.67 | 10.1% |
| High (25+) | 1,565 | $49.50 | 9.4% |

**Purchases (Q4b)**

| Purchases | Users | Avg spend | High-spender % |
|---|---|---|---|
| Few (0-3) | 2,691 | $47.50 | 8.8% |
| Some (4-6) | 4,968 | $51.88 | 10.9% |
| Many (7+) | 2,341 | $49.29 | 9.6% |

**Days since last login (Q4c, Q4d)**

Excludes the 206 users whose last login is before their signup date.

| Days since last login | Users | Avg spend | Median spend | High-spender % |
|---|---|---|---|---|
| 0-9 | 3,272 | $52.17 | $36.01 | 11.2% |
| 10-19 | 3,300 | $49.34 | $33.22 | 9.5% |
| 20-29 | 3,222 | $48.67 | $34.51 | 9.2% |
