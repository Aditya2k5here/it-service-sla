-- SLA targets, in hours. The clock runs 24x7.
DROP TABLE IF EXISTS sla_targets;
CREATE TABLE sla_targets (
  priority TEXT PRIMARY KEY, priority_name TEXT,
  sla_response_hours REAL, sla_resolution_hours REAL
);
INSERT INTO sla_targets VALUES
  ('P1', 'P1 Critical', 0.25,  4),
  ('P2', 'P2 High',     1,     8),
  ('P3', 'P3 Medium',   4,    24),
  ('P4', 'P4 Low',      8,    72);

-- The dashboard is a picture of one moment.
DROP TABLE IF EXISTS snapshot;
CREATE TABLE snapshot AS SELECT '2026-10-01 00:00:00' AS as_of;

-- One clean row per ticket with its SLA flags. Everything reads from here.
DROP VIEW IF EXISTS v_tickets;
CREATE VIEW v_tickets AS
WITH base AS (
  SELECT t.*, s.sla_response_hours, s.sla_resolution_hours,
         CASE WHEN t.resolved_at IS NULL THEN 1 ELSE 0 END AS is_open,
         CASE WHEN t.resolved_at IS NULL
              THEN ROUND((julianday(n.as_of) - julianday(t.created_at)) * 24, 1)
         END AS age_hours
  FROM tickets t
  JOIN sla_targets s ON s.priority = t.priority
  CROSS JOIN snapshot n
)
SELECT *,
       -- no reply yet and still inside the target: too early to say, so NULL
       CASE WHEN response_hours IS NOT NULL THEN response_hours <= sla_response_hours
            WHEN age_hours > sla_response_hours THEN 0
       END AS response_met,
       -- open tickets have no result yet, so NULL
       CASE WHEN is_open = 0 THEN resolution_hours <= sla_resolution_hours
       END AS resolution_met,
       -- share of the resolution target an open ticket has used up
       CASE WHEN is_open = 1 THEN ROUND(age_hours / sla_resolution_hours, 3)
       END AS sla_used,
       CASE WHEN is_open = 0 THEN 'Resolved'
            WHEN age_hours >  sla_resolution_hours       THEN 'Overdue'
            WHEN age_hours >= 0.8 * sla_resolution_hours THEN 'At risk'
            ELSE 'On track' END AS risk_status,
       -- how badly a breached ticket missed: a near miss needs a different fix
       CASE WHEN is_open = 1 OR resolution_hours <= sla_resolution_hours THEN NULL
            WHEN resolution_hours <= 1.25 * sla_resolution_hours THEN 'Up to 25% over'
            WHEN resolution_hours <= 2    * sla_resolution_hours THEN '25% to 100% over'
            ELSE 'More than double' END AS late_by,
       CASE WHEN is_open = 1 OR resolution_hours <= sla_resolution_hours THEN NULL
            WHEN resolution_hours <= 1.25 * sla_resolution_hours THEN 1
            WHEN resolution_hours <= 2    * sla_resolution_hours THEN 2
            ELSE 3 END AS late_by_order,
       CASE WHEN is_open = 0     THEN NULL
            WHEN age_hours <  24 THEN 'Under 1 day'
            WHEN age_hours <  72 THEN '1 to 3 days'
            WHEN age_hours < 168 THEN '3 to 7 days'
            ELSE 'Over 7 days' END AS age_bucket,
       CASE WHEN is_open = 0     THEN NULL
            WHEN age_hours <  24 THEN 1
            WHEN age_hours <  72 THEN 2
            WHEN age_hours < 168 THEN 3
            ELSE 4 END AS age_bucket_order
FROM base;
