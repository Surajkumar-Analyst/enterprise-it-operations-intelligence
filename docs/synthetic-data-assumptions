# Synthetic Data Assumptions

**Everything in `supplementary_data/` was created for this project.** Original IDs, work types and priorities are copied unchanged. Clock columns in ticket_sla_mapping are derived from source timestamps using simulated rules. Seed: 20261226.

## People
- 1,237 employees, one per distinct reporter or assignee ID. An ID is assumed to be one person; shared accounts cannot be ruled out.
- Names, departments, titles, offices, employment type, status, joining dates and managers are invented.
- All assignees are placed in Information Technology. Other people are assigned to departments at random with fixed weights.
- Teams are random and unrelated to the tickets an agent handled. SupportLevel follows the team.
- `4ggo` is SuspectedAutomation: it posted the same policy notice in 325 of 368 sampled comments, typically seconds after ticket opening. This is a heuristic. It keeps its records and is excluded from rankings.

**Do not report differences between departments, teams, levels, titles or offices as findings. They reflect random assignment.**

## Work types
`service_categories` holds source `issue_type` values: work types, **not verified IT service domains**.

## SLA (simulated, not any company's policy)
- Eligible: Ticket, Service, HD Service, Assistance with a known priority.
- Targets were chosen loosely against observed resolution times so results are not almost all breaches. So compliance rates are illustrative, not a measure of real performance.
- Calendar: Monday-Friday, 09:00-17:00 UTC. No holidays, local time zones or daylight saving. Teams working other hours will look faster or slower than they were.
- Only the `waiting` status pauses the clock, and only when history passes the checks. Otherwise elapsed business time is used.
- Unresolved tickets are not evaluated. Resolutions such as Won't Do or Duplicate are included; filter on `issue_resolution` if you want Done only.
- No first-response compliance. The open-state column is an experimental proxy.

## Analysis window
Prefer 2019 onwards for trends and forecasting. 2019 still has 5.6% unknown priority; assignee gaps run from 5% to 14% a year. March 2023 ends on the 14th: leave it out of monthly training data.
