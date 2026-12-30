-- The questions the dashboard answers, asked in SQL.
-- The answers are saved in docs/expected_numbers.md to compare with Power BI.

-- name: Headline numbers
SELECT COUNT(*) AS total_tickets,
       SUM(is_open) AS open_backlog,
       ROUND(100.0 * AVG(response_met), 1) AS response_sla_pct,
       ROUND(100.0 * AVG(resolution_met), 1) AS resolution_sla_pct,
       ROUND(AVG(resolution_hours), 1) AS mttr_hours,
       SUM(resolution_met = 0) AS breached_tickets,
       ROUND(100.0 * SUM(reopened) / SUM(is_open = 0), 1) AS reopen_rate_pct,
       ROUND(AVG(csat), 2) AS avg_csat
FROM v_tickets;

-- name: Median resolution time
SELECT ROUND(AVG(resolution_hours), 1) AS median_resolution_hours
FROM (SELECT resolution_hours, ROW_NUMBER() OVER (ORDER BY resolution_hours) AS rn,
             COUNT(*) OVER () AS n
      FROM v_tickets WHERE is_open = 0)
WHERE rn IN ((n + 1) / 2, (n + 2) / 2);

-- name: Tickets by month
WITH m AS (SELECT strftime('%Y-%m', created_at) AS month, COUNT(*) AS tickets
           FROM v_tickets GROUP BY 1)
SELECT month, tickets,
       ROUND(100.0 * (tickets - LAG(tickets) OVER (ORDER BY month))
             / LAG(tickets) OVER (ORDER BY month), 1) AS change_pct
FROM m;

-- name: Resolution SLA % by team and priority
SELECT team,
       ROUND(100.0 * AVG(CASE WHEN priority = 'P1' THEN resolution_met END), 1) AS P1,
       ROUND(100.0 * AVG(CASE WHEN priority = 'P2' THEN resolution_met END), 1) AS P2,
       ROUND(100.0 * AVG(CASE WHEN priority = 'P3' THEN resolution_met END), 1) AS P3,
       ROUND(100.0 * AVG(CASE WHEN priority = 'P4' THEN resolution_met END), 1) AS P4,
       ROUND(100.0 * AVG(resolution_met), 1) AS all_priorities
FROM v_tickets GROUP BY team ORDER BY team;

-- name: Breached tickets by category
SELECT category, SUM(resolution_met = 0) AS breached_tickets, COUNT(*) AS tickets
FROM v_tickets GROUP BY category ORDER BY breached_tickets DESC;

-- name: Agents ranked by resolution SLA %
SELECT agent_id, team, COUNT(*) AS tickets,
       ROUND(100.0 * AVG(resolution_met), 1) AS resolution_sla_pct,
       ROUND(AVG(resolution_hours), 1) AS mttr_hours,
       ROUND(AVG(csat), 2) AS avg_csat
FROM v_tickets GROUP BY agent_id, team ORDER BY AVG(resolution_met) DESC;

-- name: Open tickets by age
SELECT age_bucket, COUNT(*) AS open_tickets
FROM v_tickets WHERE is_open = 1
GROUP BY age_bucket, age_bucket_order ORDER BY age_bucket_order;

-- name: Open tickets by risk
SELECT risk_status, COUNT(*) AS open_tickets
FROM v_tickets WHERE is_open = 1 GROUP BY risk_status ORDER BY open_tickets DESC;

-- name: Ten open tickets furthest past their target
SELECT ticket_id, team, agent_id, priority, age_hours, sla_resolution_hours AS target_hours,
       ROUND(100 * sla_used) AS target_used_pct
FROM v_tickets WHERE is_open = 1 ORDER BY sla_used DESC, ticket_id LIMIT 10;

-- name: Is a team slow, or does it just get harder tickets
-- expected = the SLA % the team would have if it matched the whole desk on every
-- priority. The gap is what the priority mix cannot explain.
WITH desk AS (SELECT priority, AVG(resolution_met) AS rate
              FROM v_tickets WHERE is_open = 0 GROUP BY priority)
SELECT t.team, ROUND(100.0 * AVG(t.resolution_met), 1) AS actual_pct,
       ROUND(100.0 * AVG(d.rate), 1) AS expected_pct,
       ROUND(100.0 * (AVG(t.resolution_met) - AVG(d.rate)), 1) AS gap_points
FROM v_tickets t JOIN desk d ON d.priority = t.priority
WHERE t.is_open = 0 GROUP BY t.team ORDER BY gap_points;

-- name: Agent SLA % with a 95% range
-- Wilson interval. Two agents whose ranges overlap a lot should not be ranked
-- against each other on this data.
WITH a AS (SELECT agent_id, COUNT(*) AS n, AVG(resolution_met) AS p
           FROM v_tickets WHERE is_open = 0 GROUP BY agent_id)
SELECT agent_id, n AS resolved, ROUND(100 * p, 1) AS sla_pct,
       ROUND(100 * (p + 1.9208 / n - 1.96 * sqrt(p * (1 - p) / n + 0.9604 / (n * n)))
             / (1 + 3.8416 / n), 1) AS low,
       ROUND(100 * (p + 1.9208 / n + 1.96 * sqrt(p * (1 - p) / n + 0.9604 / (n * n)))
             / (1 + 3.8416 / n), 1) AS high
FROM a ORDER BY p DESC;

-- name: How late were the breached tickets
SELECT late_by, COUNT(*) AS tickets,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS share_pct
FROM v_tickets WHERE resolution_met = 0
GROUP BY late_by, late_by_order ORDER BY late_by_order;

-- name: What if every ticket were resolved faster
SELECT team, ROUND(100.0 * AVG(resolution_met), 1) AS now,
       ROUND(100.0 * AVG(resolution_hours * 0.90 <= sla_resolution_hours), 1) AS faster_10,
       ROUND(100.0 * AVG(resolution_hours * 0.80 <= sla_resolution_hours), 1) AS faster_20,
       ROUND(100.0 * AVG(resolution_hours * 0.70 <= sla_resolution_hours), 1) AS faster_30
FROM v_tickets WHERE is_open = 0 GROUP BY team ORDER BY now;

-- name: Does leaving out open tickets flatter the SLA
-- An open ticket past its target has already failed, but the usual SLA % skips it.
SELECT ROUND(100.0 * AVG(resolution_met), 2) AS resolved_only_pct,
       ROUND(100.0 * SUM(resolution_met = 1)
             / (SUM(is_open = 0) + SUM(risk_status = 'Overdue')), 2) AS counting_overdue_pct
FROM v_tickets;
