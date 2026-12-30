# IT Service Operations and SLA Intelligence

A Power BI report on an IT service desk: how many tickets come in, how many are
fixed inside their SLA, which teams fall behind, and why.

**The data is synthetic.** `scripts/generate_tickets.py` makes 5,000 tickets for
July to September 2026. The patterns were put there by the script, so the findings
show how the analysis works. They say nothing about a real company.

## Pages

| Page | Question |
|---|---|
| Overview | How many tickets, and are we keeping the SLA? |
| SLA | Which teams and priorities miss it? |
| Teams | Who is slow, and is there enough data to say so? |
| Causes | Is a team slow or are its tickets harder? How late were the misses? What if work were faster? |
| Risk | Which open tickets are past their target or about to be? |
| Ticket details | Hidden page. Right click a team or agent, then Drill through. |

## What it shows

1. **Network Ops misses its SLA most, and its ticket mix is not the reason.** It fixes
   64.3% inside the target. A team matching the whole desk on each priority would
   have got 78.5% with the same mix, so 14 points are unexplained by priority.
2. **Most of the agent ranking is noise.** The top agent is at 91.2%, but with 239
   tickets the 95% range is 86.9% to 94.2%, which overlaps the next eight agents. The
   gap between the top and bottom agents is real. The gap between neighbours is not.
3. **Over a third of breaches are near misses.** 36.9% were late by a quarter of the
   target or less. 18.9% took more than double the target. Those need different fixes.
4. **Speed alone will not rescue Network Ops.** If every ticket were fixed 20% faster it
   would reach 74.7%, still below where the other three teams are today.

## How it works

```
generate_tickets.py -> tickets.csv -> SQLite -> star schema CSVs -> Power BI
```

- `sql/00_checks.sql` stops the build if the data is broken.
- `sql/01_views.sql` works out the SLA flags once, in one view.
- `sql/02_star_schema.sql` makes one fact table and four dimension tables.
- `sql/03_analysis.sql` answers the dashboard's questions in SQL. The answers are in
  `docs/expected_numbers.md`.

Power BI reads CSV files because it has no built in SQLite connector.

## Open it

1. Install [Power BI Desktop](https://www.microsoft.com/power-platform/products/power-bi/desktop) (free, Windows).
2. Open `powerbi/IT Service SLA.pbip`.
3. If you moved the folder: Transform data > Edit parameters > set `DataFolder` to
   the full path of `data\model`.
4. Click Refresh.

To rebuild the data:

```
pip install -r requirements.txt
python scripts/generate_tickets.py
python scripts/build_database.py
```

## Two things that were easy to get wrong

**Blank equals zero in DAX.** The first version of Breached Tickets was
`CALCULATE([Total Tickets], FactTickets[resolution_met] = 0)`. It gave 1,136 and SQL
gave 1,061. The extra 75 were the open tickets, whose `resolution_met` is blank, and
`BLANK() = 0` is true in DAX. Using `==` fixed it.

**The SLA % leaves out open tickets.** A ticket that is still open and already past its
target has failed, but the usual measure ignores it. `SLA Counting Overdue %` includes
those. Here it moves the number only from 78.5% to 78.2%, because just 16 are overdue.

## Limits

- The SLA clock runs 24x7. Many real desks count working hours only.
- "Expected SLA %" adjusts for priority only, not for category or channel.
- The what if assumes every ticket speeds up by the same share.
- The report is a picture of one moment, 1 October 2026. It does not track the backlog
  day by day.
