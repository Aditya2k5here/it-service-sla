-- One fact table and four dimension tables for Power BI.
-- build_database.py writes each one to data/model/<name>.csv

DROP TABLE IF EXISTS fact_tickets;
CREATE TABLE fact_tickets AS
SELECT ticket_id, date(created_at) AS created_date, created_at,
       CAST(strftime('%H', created_at) AS INTEGER) AS created_hour,
       priority, team, agent_id, category, channel,
       response_hours, response_met, resolved_at, resolution_hours, resolution_met,
       is_open, age_hours, sla_used, risk_status, age_bucket, age_bucket_order,
       late_by, late_by_order, reopened, csat
FROM v_tickets
ORDER BY ticket_id;

DROP TABLE IF EXISTS dim_team;
CREATE TABLE dim_team AS SELECT DISTINCT team FROM tickets ORDER BY team;

DROP TABLE IF EXISTS dim_agent;
CREATE TABLE dim_agent AS
SELECT DISTINCT agent_id, team AS agent_team FROM tickets ORDER BY agent_id;

DROP TABLE IF EXISTS dim_priority;
CREATE TABLE dim_priority AS SELECT * FROM sla_targets ORDER BY priority;

-- Every day from July to September, including days with no tickets.
DROP TABLE IF EXISTS dim_date;
CREATE TABLE dim_date AS
WITH RECURSIVE d(day) AS (
  SELECT '2026-07-01'
  UNION ALL
  SELECT date(day, '+1 day') FROM d WHERE day < '2026-09-30'
)
SELECT day AS date,
       CAST(strftime('%m', day) AS INTEGER) AS month_no,
       CASE strftime('%m', day) WHEN '07' THEN 'Jul 2026' WHEN '08' THEN 'Aug 2026'
            ELSE 'Sep 2026' END AS month,
       date(day, 'weekday 0', '-6 days') AS week_start,
       ((CAST(strftime('%w', day) AS INTEGER) + 6) % 7) + 1 AS weekday_no,
       substr('MonTueWedThuFriSatSun',
              ((CAST(strftime('%w', day) AS INTEGER) + 6) % 7) * 3 + 1, 3) AS weekday
FROM d;
