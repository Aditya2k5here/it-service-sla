-- Data checks. Every query must return 0 or the build stops.

-- name: duplicate ticket ids
SELECT COUNT(*) - COUNT(DISTINCT ticket_id) FROM tickets;

-- name: tickets resolved before they were created
SELECT COUNT(*) FROM tickets WHERE resolved_at < created_at;

-- name: tickets with an unknown priority
SELECT COUNT(*) FROM tickets WHERE priority NOT IN ('P1', 'P2', 'P3', 'P4');

-- name: agents who appear in two teams
SELECT COUNT(*) FROM (SELECT agent_id FROM tickets GROUP BY agent_id HAVING COUNT(DISTINCT team) > 1);

-- name: resolution hours that disagree with the dates
SELECT COUNT(*) FROM tickets
WHERE ABS((julianday(resolved_at) - julianday(created_at)) * 24 - resolution_hours) > 0.02;

-- name: open tickets that already have a resolution time or a survey score
SELECT COUNT(*) FROM tickets
WHERE resolved_at IS NULL AND (resolution_hours IS NOT NULL OR csat IS NOT NULL);
