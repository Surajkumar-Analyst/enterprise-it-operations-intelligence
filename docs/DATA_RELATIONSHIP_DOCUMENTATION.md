# Data Relationships

"Source" below means an original file. IDs ending in `.0` in source CSVs are integers stored as decimals: cast before joining.

| From | To | Cardinality |
|---|---|---|
| source issues.id | ticket_sla_mapping.SourceTicketID | 1:1 |
| source issues.issue_reporter | reporter_employee_mapping.OriginalSourceReporterID | many:1 |
| source snapshot.issue_assignee | assignee_agent_mapping.OriginalSourceAssigneeID | many:0..1 (blank = unassigned) |
| source issues.issue_type | category_mapping.OriginalCategory | many:1 |
| reporter/assignee mapping.EmployeeID | employees.EmployeeID | 1:1 |
| assignee_agent_mapping.AgentID | agents.AgentID | 1:1 |
| agents.EmployeeID | employees.EmployeeID | 1:1 |
| agents.SyntheticSupportTeamID | support_teams.SupportTeamID | many:1 |
| employees.SyntheticDepartmentID | departments.DepartmentID | many:1 |
| ticket_sla_mapping.SLAID | sla_rules.SLAID | many:0..1 |
| category_mapping.CategoryID | service_categories.CategoryID | many:1 |

`business_calendar` is a standalone rule table.

## SQL Server and Power BI
- Circular references (department head, team manager, employee manager): load all tables first, then add those foreign keys.
- Import source IDs as `NVARCHAR`. Some contain dots, underscores or spaces.
- Agent workload comes from `issues_snapshot` (every turn), not only `issues.issue_assignee` (last assignee).
- In Power BI, use separate reporter and assignee role tables to avoid ambiguous paths.
