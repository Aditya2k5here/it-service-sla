# Data dictionary

`fact_tickets`, one row per ticket

| Column | Meaning |
|---|---|
| ticket_id | Ticket number |
| created_date, created_at, created_hour | When it was raised |
| priority, team, agent_id | Links to the dimension tables |
| category, channel | What it was about and how it came in |
| response_hours | Hours to the first reply. Blank if there was none by 1 October |
| response_met | 1 if the first reply was inside the target, 0 if not, blank if too early to say |
| resolved_at, resolution_hours | When it was fixed and how long that took. Blank if open |
| resolution_met | 1 if fixed inside the target, 0 if not, blank if open |
| is_open | 1 if not fixed by 1 October 2026 |
| age_hours | Hours an open ticket has been open |
| sla_used | Age divided by the target. 1 means the target has just passed |
| risk_status | Resolved, On track, At risk (80% to 100% of target used), Overdue |
| age_bucket | Under 1 day, 1 to 3 days, 3 to 7 days, Over 7 days |
| late_by | For breached tickets: how far past the target |
| reopened | 1 if it came back after being fixed |
| csat | Survey score, 1 to 5. About 60% of fixed tickets have one |

SLA targets in hours

| Priority | First reply | Fix |
|---|---|---|
| P1 Critical | 0.25 | 4 |
| P2 High | 1 | 8 |
| P3 Medium | 4 | 24 |
| P4 Low | 8 | 72 |
