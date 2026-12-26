# Data Dictionary

Supplementary files only. Source columns are described in `original_data/FEATURES.md`, with types and null counts in `DATASET_INVENTORY.md`.

## agents.csv

| Column | Meaning |
|---|---|
| `AgentID` | Surrogate agent key |
| `EmployeeID` | Surrogate person key |
| `SourceAssigneeID` | ORIGINAL assignee ID, unchanged |
| `SyntheticAgentName` | Same invented name as the employee |
| `SyntheticSupportTeamID` | Random team (FK support_teams) |
| `SyntheticSupportLevel` | Level of the assigned team |
| `SyntheticSpecialization` | Name of the assigned team |
| `SyntheticJoiningDate` | Invented date before first observed activity |
| `SyntheticEmploymentStatus` | Active or NotApplicable; not observed |
| `SyntheticManagerAgentID` | Invented manager (FK agents) |
| `AccountType` | AssumedHuman (unverified) or SuspectedAutomation |
| `IncludeInProductivityRanking` | 0 for suspected automation |
| `IsSynthetic` | 1 = row was created for this project |

## assignee_agent_mapping.csv

| Column | Meaning |
|---|---|
| `OriginalSourceAssigneeID` | ORIGINAL assignee ID, unchanged |
| `AgentID` | Surrogate agent key |
| `EmployeeID` | Surrogate person key |
| `MappingType` | OneToOne |
| `IsSynthetic` | 1 = row was created for this project |
| `MappingNotes` | Explanation |

## business_calendar.csv

| Column | Meaning |
|---|---|
| `DayOfWeek` | Weekday |
| `IsWorkingDay` | 1 = Monday to Friday |
| `StartTime` | UTC |
| `EndTime` | UTC |
| `TimeZoneAssumption` | UTC |
| `IsSynthetic` | 1 = row was created for this project |

## category_mapping.csv

| Column | Meaning |
|---|---|
| `OriginalCategory` | ORIGINAL issue_type value |
| `CategoryID` | Work-type key |
| `MappingMethod` | How the mapping was made |
| `MappingConfidence` | 1.0 = exact match (says nothing about IT domain) |
| `MappingNotes` | Explanation |

## departments.csv

| Column | Meaning |
|---|---|
| `DepartmentID` | Department key |
| `SyntheticDepartmentName` | Invented department name |
| `DepartmentCode` | Short code |
| `DepartmentDescription` | Invented description |
| `SyntheticHeadEmployeeID` | Randomly chosen head (FK employees) |
| `LocationID` | Location key |
| `IsActive` | 1 = active (synthetic) |
| `IsSynthetic` | 1 = row was created for this project |

## employees.csv

| Column | Meaning |
|---|---|
| `EmployeeID` | Surrogate person key |
| `EmployeeCode` | Synthetic code |
| `SyntheticEmployeeName` | Invented name, not the real person |
| `SyntheticDepartmentID` | Assigned department (FK departments) |
| `SyntheticJobTitle` | Invented title |
| `SyntheticLocationID` | Random office (FK locations) |
| `SyntheticEmploymentType` | FullTime, Contract, Intern or NotApplicable |
| `SyntheticEmploymentStatus` | Active or NotApplicable; not observed |
| `SyntheticJoiningDate` | Invented date before first observed activity |
| `SyntheticManagerEmployeeID` | Invented manager (FK employees) |
| `AccountType` | AssumedHuman (unverified) or SuspectedAutomation |
| `IsSynthetic` | 1 = row was created for this project |

## locations.csv

| Column | Meaning |
|---|---|
| `LocationID` | Location key |
| `LocationName` | Fictional office name |
| `City` | Fictional city |
| `State` | Fictional state |
| `Country` | Fictional country |
| `TimeZone` | UTC for all offices (assumption) |
| `IsActive` | 1 = active (synthetic) |
| `IsSynthetic` | 1 = row was created for this project |

## reporter_employee_mapping.csv

| Column | Meaning |
|---|---|
| `OriginalSourceReporterID` | ORIGINAL reporter ID, unchanged |
| `EmployeeID` | Surrogate person key |
| `MappingType` | OneToOne |
| `IsSynthetic` | 1 = row was created for this project |
| `MappingNotes` | Explanation |

## service_categories.csv

| Column | Meaning |
|---|---|
| `CategoryID` | Work-type key |
| `CategoryName` | ORIGINAL issue_type value, unchanged |
| `WorkClass` | Project grouping: Support, Defect, Delivery, Administrative |
| `ITServiceDomain` | Always Unclassified |
| `IsSLAEligibleType` | 1 for Ticket, Service, HD Service, Assistance |
| `IsSynthetic` | 1 = row was created for this project |

## sla_rules.csv

| Column | Meaning |
|---|---|
| `SLAID` | SLA rule key |
| `SLAPolicyName` | Labelled SIMULATED |
| `Priority` | Exact source issue_priority value |
| `IssueCategory` | Scope of the rule |
| `ResponseTargetMinutes` | Business minutes; reference only, compliance not calculated |
| `ResolutionTargetMinutes` | Business minutes |
| `BusinessHoursOnly` | 1 = business calendar applies |
| `EscalationLevel` | Synthetic 1-3 |
| `EffectiveFrom` | Applied retroactively for analysis |
| `EffectiveTo` | Blank = open ended |
| `IsActive` | 1 = active (synthetic) |
| `IsSynthetic` | 1 = row was created for this project |

## support_teams.csv

| Column | Meaning |
|---|---|
| `SupportTeamID` | Team key |
| `SyntheticTeamName` | Invented team name |
| `SyntheticManagerAgentID` | Invented manager (FK agents) |
| `SupportLevel` | L1, L2 or L3 (synthetic) |
| `TeamDescription` | Invented description |
| `IsActive` | 1 = active (synthetic) |
| `IsSynthetic` | 1 = row was created for this project |

## ticket_sla_mapping.csv

| Column | Meaning |
|---|---|
| `SourceTicketID` | issues.id as integer |
| `SLAID` | SLA rule key |
| `EligibilityStatus` | Eligible or Excluded |
| `ExclusionReason` | IneligibleWorkType (checked first) or UnknownPriority |
| `AssignmentReason` | Why the rule did or did not apply |
| `MappingMethod` | How the mapping was made |
| `IsSynthetic` | 1 = row was created for this project |
| `ClockMethod` | PauseAdjusted or ElapsedNoPause (resolved eligible only) |
| `PauseValidation` | Result of history reconciliation |
| `ElapsedBusinessMinutes` | Created to resolution |
| `PausedBusinessMinutes` | Time in waiting removed |
| `NetBusinessMinutes` | Elapsed minus paused |
| `ResolutionSLAStatus` | Met, Breached, NotEvaluated_Unresolved or Excluded (simulated) |
| `ExperimentalOpenStateBusinessMinutes` | EXPERIMENTAL: created to first status change. Not first-response time |
