# Expected numbers

Written by `scripts/build_database.py` from `sql/03_analysis.sql`.
With no slicer selected, the dashboard should show the same numbers.

## Headline numbers

| total_tickets | open_backlog | response_sla_pct | resolution_sla_pct | mttr_hours | breached_tickets | reopen_rate_pct | avg_csat |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 5000 | 75 | 79.1 | 78.5 | 26.0 | 1061 | 4.9 | 4.05 |

## Median resolution time

| median_resolution_hours |
| --- |
| 13.5 |

## Tickets by month

| month | tickets | change_pct |
| --- | --- | --- |
| 2026-07 | 1640 |  |
| 2026-08 | 1621 | -1.2 |
| 2026-09 | 1739 | 7.3 |

## Resolution SLA % by team and priority

| team | P1 | P2 | P3 | P4 | all_priorities |
| --- | --- | --- | --- | --- | --- |
| App Support | 80.3 | 80.6 | 76.1 | 80.2 | 78.4 |
| Infrastructure | 84.2 | 76.1 | 77.3 | 76.9 | 77.3 |
| Network Ops | 67.4 | 65.7 | 65.8 | 60.7 | 64.3 |
| Service Desk | 82.6 | 86.2 | 85.3 | 86.1 | 85.6 |

## Breached tickets by category

| category | breached_tickets | tickets |
| --- | --- | --- |
| Software | 289 | 1360 |
| Network | 289 | 979 |
| Access | 176 | 1055 |
| Email | 154 | 831 |
| Hardware | 153 | 775 |

## Agents ranked by resolution SLA %

| agent_id | team | tickets | resolution_sla_pct | mttr_hours | avg_csat |
| --- | --- | --- | --- | --- | --- |
| SER-2 | Service Desk | 242 | 91.2 | 17.3 | 4.23 |
| SER-1 | Service Desk | 236 | 89.8 | 20.1 | 4.2 |
| SER-5 | Service Desk | 245 | 88.1 | 22.7 | 4.18 |
| APP-2 | App Support | 169 | 88.0 | 21.6 | 4.14 |
| INF-2 | Infrastructure | 161 | 84.8 | 26.5 | 4.05 |
| SER-6 | Service Desk | 263 | 84.7 | 23.7 | 4.1 |
| SER-3 | Service Desk | 264 | 84.6 | 23.3 | 4.21 |
| SER-8 | Service Desk | 241 | 84.4 | 21.3 | 4.07 |
| APP-7 | App Support | 195 | 83.0 | 22.6 | 4.05 |
| SER-7 | Service Desk | 251 | 82.4 | 20.3 | 4.07 |
| SER-4 | Service Desk | 244 | 80.1 | 29.6 | 4.06 |
| APP-4 | App Support | 178 | 79.8 | 24.6 | 4.03 |
| INF-3 | Infrastructure | 169 | 78.8 | 23.7 | 4.06 |
| APP-3 | App Support | 183 | 78.8 | 26.9 | 3.94 |
| APP-1 | App Support | 183 | 78.1 | 26.6 | 3.97 |
| INF-1 | Infrastructure | 159 | 77.7 | 29.1 | 3.91 |
| APP-6 | App Support | 183 | 76.4 | 23.9 | 4.09 |
| NET-2 | Network Ops | 157 | 75.3 | 26.1 | 4.05 |
| INF-5 | Infrastructure | 144 | 72.9 | 36.3 | 3.9 |
| INF-4 | Infrastructure | 129 | 70.3 | 28.8 | 4.08 |
| APP-5 | App Support | 211 | 66.7 | 30.5 | 3.88 |
| NET-1 | Network Ops | 163 | 66.0 | 26.7 | 3.91 |
| NET-6 | Network Ops | 171 | 65.1 | 31.6 | 4.01 |
| NET-4 | Network Ops | 148 | 63.7 | 32.2 | 3.92 |
| NET-5 | Network Ops | 149 | 59.0 | 41.3 | 4.02 |
| NET-3 | Network Ops | 162 | 56.6 | 37.9 | 3.75 |

## Open tickets by age

| age_bucket | open_tickets |
| --- | --- |
| Under 1 day | 42 |
| 1 to 3 days | 23 |
| 3 to 7 days | 3 |
| Over 7 days | 7 |

## Open tickets by risk

| risk_status | open_tickets |
| --- | --- |
| On track | 54 |
| Overdue | 16 |
| At risk | 5 |

## Ten open tickets furthest past their target

| ticket_id | team | agent_id | priority | age_hours | target_hours | target_used_pct |
| --- | --- | --- | --- | --- | --- | --- |
| 3500 | Network Ops | NET-3 | P4 | 636.0 | 72.0 | 883.0 |
| 4490 | App Support | APP-6 | P3 | 202.9 | 24.0 | 845.0 |
| 3732 | Infrastructure | INF-5 | P4 | 516.9 | 72.0 | 718.0 |
| 4597 | Service Desk | SER-4 | P3 | 159.0 | 24.0 | 663.0 |
| 3913 | App Support | APP-5 | P4 | 461.9 | 72.0 | 642.0 |
| 3951 | App Support | APP-1 | P4 | 416.6 | 72.0 | 579.0 |
| 4387 | App Support | APP-5 | P4 | 229.5 | 72.0 | 319.0 |
| 4513 | Infrastructure | INF-2 | P4 | 195.9 | 72.0 | 272.0 |
| 4814 | Infrastructure | INF-5 | P3 | 58.1 | 24.0 | 242.0 |
| 4660 | Network Ops | NET-5 | P4 | 148.2 | 72.0 | 206.0 |

## Is a team slow, or does it just get harder tickets

| team | actual_pct | expected_pct | gap_points |
| --- | --- | --- | --- |
| Network Ops | 64.3 | 78.5 | -14.1 |
| Infrastructure | 77.3 | 78.5 | -1.2 |
| App Support | 78.4 | 78.5 | 0.0 |
| Service Desk | 85.6 | 78.5 | 7.2 |

## Agent SLA % with a 95% range

| agent_id | resolved | sla_pct | low | high |
| --- | --- | --- | --- | --- |
| SER-2 | 239 | 91.2 | 86.9 | 94.2 |
| SER-1 | 235 | 89.8 | 85.3 | 93.0 |
| SER-5 | 243 | 88.1 | 83.4 | 91.6 |
| APP-2 | 167 | 88.0 | 82.2 | 92.1 |
| INF-2 | 158 | 84.8 | 78.4 | 89.6 |
| SER-6 | 262 | 84.7 | 79.9 | 88.6 |
| SER-3 | 260 | 84.6 | 79.7 | 88.5 |
| SER-8 | 237 | 84.4 | 79.2 | 88.5 |
| APP-7 | 194 | 83.0 | 77.1 | 87.6 |
| SER-7 | 250 | 82.4 | 77.2 | 86.6 |
| SER-4 | 241 | 80.1 | 74.6 | 84.6 |
| APP-4 | 178 | 79.8 | 73.3 | 85.0 |
| INF-3 | 165 | 78.8 | 71.9 | 84.3 |
| APP-3 | 179 | 78.8 | 72.2 | 84.1 |
| APP-1 | 178 | 78.1 | 71.5 | 83.5 |
| INF-1 | 157 | 77.7 | 70.6 | 83.5 |
| APP-6 | 182 | 76.4 | 69.7 | 82.0 |
| NET-2 | 154 | 75.3 | 68.0 | 81.5 |
| INF-5 | 140 | 72.9 | 65.0 | 79.5 |
| INF-4 | 128 | 70.3 | 61.9 | 77.5 |
| APP-5 | 201 | 66.7 | 59.9 | 72.8 |
| NET-1 | 159 | 66.0 | 58.4 | 72.9 |
| NET-6 | 169 | 65.1 | 57.6 | 71.9 |
| NET-4 | 146 | 63.7 | 55.6 | 71.1 |
| NET-5 | 144 | 59.0 | 50.9 | 66.7 |
| NET-3 | 159 | 56.6 | 48.8 | 64.1 |

## How late were the breached tickets

| late_by | tickets | share_pct |
| --- | --- | --- |
| Up to 25% over | 391 | 36.9 |
| 25% to 100% over | 469 | 44.2 |
| More than double | 201 | 18.9 |

## What if every ticket were resolved faster

| team | now | faster_10 | faster_20 | faster_30 |
| --- | --- | --- | --- | --- |
| Network Ops | 64.3 | 69.2 | 74.7 | 80.8 |
| Infrastructure | 77.3 | 81.6 | 85.7 | 89.8 |
| App Support | 78.4 | 83.2 | 87.3 | 91.6 |
| Service Desk | 85.6 | 89.1 | 91.6 | 94.1 |

## Does leaving out open tickets flatter the SLA

| resolved_only_pct | counting_overdue_pct |
| --- | --- |
| 78.46 | 78.2 |
