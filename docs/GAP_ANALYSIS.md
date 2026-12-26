# Gap Analysis

| Business requirement | Source file | Available | Missing | Supplement | Simulated? |
|---|---|---|---|---|---|
| Employee and department analytics | issues.csv | Masked reporter and assignee IDs | Names, departments, titles | employees, departments, locations, reporter mapping | Yes |
| Agent and team analytics | issues_snapshot.csv | Assignee turns, durations | Teams, levels, managers | agents, support_teams, assignee mapping | Yes (turns are original) |
| SLA compliance | issues.csv, history | Priority, created, resolved, statuses | Targets, calendar, first-response time | sla_rules, business_calendar, ticket_sla_mapping | Targets and calendar yes; first response stays missing |
| Service and category analysis | issues.csv | issue_type (work type) | IT service domain | service_categories, category_mapping | Grouping only; domain stays Unclassified |
| Working-hour calculations | holidays_by_country.csv | Holidays by masked code | Real geography, working hours | business_calendar | Yes; holidays not applied |
| Demand forecasting | issues.csv | Creation timestamps | Complete March 2023; demand drivers | None | No new history created |
| Resource and workload | issues_snapshot.csv | Who worked when | Capacity, shifts, effort hours, backlog targets | None | Not simulated: capacity analysis is unsupported |
| Management reporting | All | Volumes, durations, status | Cost, satisfaction, root cause | None | Not simulated |
| Quality appraisal | issues_snapshot_sample.xlsx | Manager scores, 360 tickets | Scores for other tickets | None | No |
