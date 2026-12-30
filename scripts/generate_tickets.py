"""Generate synthetic IT service desk tickets.

Nothing here is real. The patterns (which team is slow, which hours are busy)
are set by the numbers below, so any "finding" in the dashboard is something
this script put there.
"""
from pathlib import Path

import numpy as np
import pandas as pd

SEED = 42
N = 5000
START = pd.Timestamp("2026-07-01")
SNAPSHOT = pd.Timestamp("2026-10-01")  # "today" for the dashboard

# SLA targets in hours: (first response, resolution). The clock runs 24x7.
SLA = {"P1": (0.25, 4), "P2": (1, 8), "P3": (4, 24), "P4": (8, 72)}
PRIORITY_MIX = {"P1": 0.05, "P2": 0.20, "P3": 0.45, "P4": 0.30}
CHANNEL_MIX = {"Portal": 0.5, "Email": 0.3, "Phone": 0.2}

# share of tickets, speed (above 1 is slower), prefix for agent ids, agents
TEAMS = {
    "Service Desk": (0.40, 0.85, "SER", 8),
    "Network Ops": (0.20, 1.30, "NET", 6),
    "App Support": (0.25, 1.05, "APP", 7),
    "Infrastructure": (0.15, 1.10, "INF", 5),
}
# what each team mostly works on: Access, Email, Hardware, Network, Software
CATEGORIES = ["Access", "Email", "Hardware", "Network", "Software"]
CATEGORY_MIX = {
    "Service Desk": [0.40, 0.25, 0.15, 0.05, 0.15],
    "Network Ops": [0.10, 0.05, 0.10, 0.70, 0.05],
    "App Support": [0.10, 0.15, 0.02, 0.03, 0.70],
    "Infrastructure": [0.10, 0.10, 0.50, 0.20, 0.10],
}
WEEKDAY_WEIGHT = [1.35, 1.20, 1.10, 1.05, 1.00, 0.35, 0.25]  # Mon to Sun
HOUR_WEIGHT = [0.15] * 7 + [0.5, 1.0, 1.8, 2.0, 1.8, 1.3, 1.2, 1.6, 1.6, 1.4, 1.0,
                            0.6, 0.4, 0.35, 0.3, 0.25, 0.2]


def main() -> None:
    rng = np.random.default_rng(SEED)

    # When tickets arrive: pick an hour slot by weight, then a minute inside it.
    slots = pd.date_range(START, SNAPSHOT, freq="h", inclusive="left")
    weight = np.array([WEEKDAY_WEIGHT[s.dayofweek] * HOUR_WEIGHT[s.hour] for s in slots])
    weight *= np.linspace(0.9, 1.1, len(slots))  # slow growth over the quarter
    picked = rng.choice(len(slots), N, p=weight / weight.sum())
    created = slots[picked] + pd.to_timedelta(rng.integers(0, 60, N), unit="min")
    created = created.sort_values()

    priority = rng.choice(list(PRIORITY_MIX), N, p=list(PRIORITY_MIX.values()))
    team = rng.choice(list(TEAMS), N, p=[t[0] for t in TEAMS.values()])
    category = np.array([rng.choice(CATEGORIES, p=CATEGORY_MIX[t]) for t in team])
    channel = rng.choice(list(CHANNEL_MIX), N, p=list(CHANNEL_MIX.values()))

    # Each agent is a bit faster or slower than their team.
    agent_speed = {
        f"{prefix}-{i}": rng.uniform(0.8, 1.25)
        for _, _, prefix, count in TEAMS.values()
        for i in range(1, count + 1)
    }
    agent = np.array([f"{TEAMS[t][2]}-{rng.integers(1, TEAMS[t][3] + 1)}" for t in team])
    speed = np.array([TEAMS[t][1] for t in team]) * np.array([agent_speed[a] for a in agent])

    response_target = np.array([SLA[p][0] for p in priority])
    resolution_target = np.array([SLA[p][1] for p in priority])

    # Gamma gives a skewed shape: most tickets are quick, a few drag on.
    response_h = rng.gamma(2.0, response_target / 3.2) * speed
    resolution_h = rng.gamma(2.0, resolution_target / 3.2) * speed
    stuck = rng.random(N) < 0.025  # waiting on a vendor or a part
    resolution_h = np.where(stuck, resolution_h * rng.uniform(4, 12, N), resolution_h)
    resolution_h = np.maximum(resolution_h, response_h + 0.05)

    age_h = (SNAPSHOT - created).total_seconds().to_numpy() / 3600
    is_open = resolution_h > age_h
    no_reply_yet = response_h > age_h
    late = resolution_h > resolution_target
    csat = np.clip(np.round(rng.normal(4.3, 0.7, N) - late * 1.0), 1, 5)
    answered_survey = rng.random(N) < 0.6
    reopened = (rng.random(N) < 0.05) & ~is_open

    resolved_at = pd.Series(created + pd.to_timedelta(resolution_h, unit="h")).dt.round("s")
    df = pd.DataFrame({
        "ticket_id": np.arange(1, N + 1),
        "created_at": created,
        "priority": priority,
        "team": team,
        "agent_id": agent,
        "category": category,
        "channel": channel,
        "response_hours": np.where(no_reply_yet, np.nan, response_h.round(2)),
        "resolved_at": resolved_at.where(~is_open),
        "resolution_hours": np.where(is_open, np.nan, resolution_h.round(2)),
        "reopened": reopened.astype(int),
        "csat": np.where(is_open | ~answered_survey, np.nan, csat),
    })
    out = Path(__file__).resolve().parents[1] / "data" / "tickets.csv"
    out.parent.mkdir(exist_ok=True)
    df.to_csv(out, index=False, date_format="%Y-%m-%d %H:%M:%S")
    print(f"{len(df)} tickets, {int(is_open.sum())} open, written to {out}")


if __name__ == "__main__":
    main()
