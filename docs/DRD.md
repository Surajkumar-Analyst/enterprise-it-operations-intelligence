# Data Requirements Document (DRD)

**Project:** Enterprise IT Operations Intelligence Platform  
**Document type:** Data Requirements Document  
**Version:** 1.0  
**Prepared:** 26 December 2026  
**Status:** Proposed logical design — physical SQL implementation to follow source validation

---

## 1. Purpose

This document defines the data requirements, source data, table grains, logical warehouse structure, relationships, quality controls and loading approach for the Enterprise IT Operations Intelligence Platform.

The platform is an analytical layer over an existing ticketing / IT service management (ITSM) system. It does not replace the source ticketing application and does not create or manage operational tickets.

The design uses the original *Help Desk Tickets*, Version 3 dataset and its supplementary synthetic reference and mapping files. The design must preserve the difference between original source facts, synthetic reference attributes and calculated analytical outputs.

## 2. Data design objectives

The data platform must:

1. Preserve the original source files and source values without destructive modification.
2. Support ticket-level service analysis without double-counting tickets.
3. Support agent assignment-turn and workload analysis at the processing-turn grain.
4. Retain status and assignee change events for lifecycle and reassignment analysis.
5. Support limited conversation analysis while preserving the sample's limited coverage.
6. Store simulated SLA eligibility, clock calculations and outcomes separately from source facts.
7. Support reproducible ETL, validation, audit logging and reprocessing.
8. Supply a stable SQL Server model for Python analysis and Power BI reporting.
9. Make synthetic fields and assumptions identifiable throughout the data flow.

## 3. Scope

### 3.1 In scope

- Original ticket, snapshot, change-history, utterance and holiday data.
- Supplementary employee, department, agent, team, location, work-type, mapping, SLA and business-calendar data.
- SQL Server raw/staging and analytical warehouse layers.
- Data validation, key mapping, incremental/full reload strategy and audit logging.
- Power BI-ready facts, dimensions and views.
- Historical descriptive, diagnostic and validated forecasting analysis.

### 3.2 Out of scope / unsupported by current data

- Replacing the ITSM ticketing system.
- Live ticket creation, assignment or resolution.
- Verified real-company employee or department reporting.
- Actual company SLA policy or first-response SLA compliance.
- Verified IT service domains and root-cause labels.
- Actual agent productivity, staffed hours, shift capacity or utilization.
- Customer satisfaction across the full ticket population.
- Current/live demand forecasting.

## 4. Source inventory and grain

| Source file | Approx. rows | Grain | Candidate key | Purpose |
|---|---:|---|---|---|
| `issues.csv` | 66,691 | One row per ticket | `id` | Ticket master/current attributes and workflow duration fields |
| `issues_snapshot.csv` | 90,963 | One row per ticket processing turn | `(id, turn)`; `idx` unique | Agent/assignee turns and turn-level timing |
| `issues_change_history.csv` | 257,508 | One row per field-change event | `id` | Assignee and status changes over time |
| `sample_utterances.csv` | 30,104 | One row per utterance | `(id, utr_seq)` candidate | Text from a subset of ticket comments |
| `holidays_by_country.csv` | 4,479 | One row per country/date | `(country, date)` | Source holiday reference; country codes are masked |
| `issues_snapshot_sample.xlsx` | 747 | One row per sampled turn | `(id, turn_no)` after filling issue-level IDs | Small manager-appraisal sample; not a full-population performance source |

Supplementary CSVs:

| Supplementary file | Approx. rows | Grain / key |
|---|---:|---|
| `employees.csv` | 1,237 | One synthetic employee per mapped person; `EmployeeID` |
| `agents.csv` | 472 | One synthetic agent record per source assignee; `AgentID` |
| `departments.csv` | 15 | One synthetic department; `DepartmentID` |
| `support_teams.csv` | 6 | One synthetic support team; `SupportTeamID` |
| `locations.csv` | 6 | One synthetic location; `LocationID` |
| `reporter_employee_mapping.csv` | 1,114 | One source reporter ID to employee mapping |
| `assignee_agent_mapping.csv` | 472 | One source assignee ID to agent/employee mapping |
| `service_categories.csv` | 15 | One source work-type member; `CategoryID` |
| `category_mapping.csv` | 15 | One source work type to category mapping |
| `sla_rules.csv` | 6 | One simulated SLA rule; `SLAID` |
| `business_calendar.csv` | 7 | One row per day of week; `DayOfWeek` |
| `ticket_sla_mapping.csv` | 66,691 | One row per source ticket; `SourceTicketID` |

**Critical grain rule:** Never directly join ticket, turn, change-event and utterance facts and then aggregate ticket counts. Aggregate each fact to the required reporting grain first or use separate fact tables and measures.

## 5. Data source classification

| Classification | Examples | Treatment |
|---|---|---|
| Original source facts | Ticket IDs, source work type, priority, status, timestamps, history, utterances | Preserve source values and lineage |
| Synthetic reference data | Employee names, departments, teams, locations, managers, titles and levels | Mark synthetic; use for model demonstration only |
| Derived / simulated data | SLA eligibility, business-clock minutes, simulated SLA result | Store separately, label simulated and retain calculation audit fields |
| Unavailable information | Verified root cause, real department, actual first response, true capacity | Do not fabricate; report as unavailable |

The synthetic assumptions and licence/attribution details are maintained in `SYNTHETIC_DATA_ASSUMPTIONS.md` and `DATASET_SOURCE_ATTRIBUTION.md`.

## 6. Recommended SQL Server architecture

Use three logical layers.

### 6.1 Raw / landing layer

Purpose: preserve each ingested file as received.

Recommended schemas and tables:
- `raw.Issues`
- `raw.IssueSnapshot`
- `raw.IssueChangeHistory`
- `raw.SampleUtterances`
- `raw.HolidaysByCountry`
- `raw.Employees`
- `raw.Agents`
- `raw.Departments`
- `raw.SupportTeams`
- `raw.Locations`
- `raw.ReporterEmployeeMapping`
- `raw.AssigneeAgentMapping`
- `raw.ServiceCategories`
- `raw.CategoryMapping`
- `raw.SLARules`
- `raw.BusinessCalendar`
- `raw.TicketSLAMapping`

Requirements:
- Retain source file name, load batch ID, load timestamp and row number where practical.
- Import external person/account identifiers as `NVARCHAR`; source IDs may contain letters, punctuation or spaces.
- Preserve original source column names in the raw layer.
- Do not silently replace blanks, `unknown`, nulls or source status values.
- Use a controlled type-conversion step into staging.

### 6.2 Staging / standardized layer

Purpose: validate and standardize data without losing source lineage.

Recommended schema: `stg`.

Responsibilities:
- Trim and normalize IDs consistently while retaining original raw ID values.
- Convert source ticket IDs and numeric measures only after validation.
- Parse dates/timestamps using a documented timezone interpretation; do not invent local time zones.
- Standardize null handling while preserving meaningful source strings such as `unknown`.
- Validate candidate primary keys and foreign-key candidates.
- Identify negative or invalid durations, duplicate keys, missing references and timestamp ordering problems.
- Apply the fixed-seed synthetic mapping tables exactly as generated.
- Record rejected rows and reasons rather than silently dropping them.

### 6.3 Analytical warehouse layer

Recommended schema: `dw`.

The following is the proposed logical star/snowflake model. Physical column types, indexes and constraints should be finalized during SQL implementation after profiling the actual files.

## 7. Proposed fact tables

### 7.1 `dw.FactTicket`

**Grain:** One row per source ticket (`issues.id`).

**Purpose:** Ticket volume, status, priority, work type, resolution duration and ticket-level analysis.

Suggested attributes/measures:
- `TicketKey` — warehouse surrogate primary key.
- `SourceTicketID` — original ticket ID, unique business key.
- `CreatedDateKey`, `ResolutionDateKey`, `LastChangeDateKey`.
- `ReporterEmployeeKey` — role-playing employee dimension key.
- `FinalAssigneeAgentKey` — nullable role-playing agent key from the ticket-level source assignment.
- `WorkTypeKey`, `PriorityKey`, `StatusKey`, `ResolutionKey`.
- `ProjectCode` / source project reference.
- `ContributorCount`, `CommentCount`, `ProcessingSteps`.
- `WorkflowTotalTime` — retain source unit/definition from data dictionary.
- `SourceStartedAt`, `SourceEndedAt`, `IssueCreatedAt`, `ResolutionAt`, `LastChangedAt`.
- `SourceIssueType`, `SourcePriority`, `SourceStatus`, `SourceResolution` where needed for traceability.

**Rules:**
- `SourceTicketID` must be unique in this fact.
- Do not replace null final assignee with a randomly selected agent.
- Do not store multiple processing turns in this ticket-grain row.
- Do not store the full history or utterance text in this fact.

### 7.2 `dw.FactTicketTurn`

**Grain:** One row per ticket processing turn (`issues_snapshot` candidate key `(id, turn)`; source `idx` is also unique).

**Purpose:** Assignment activity, distinct tickets handled, turn counts and recorded turn durations.

Suggested attributes/measures:
- `TicketTurnKey` — surrogate primary key.
- `TicketKey` — FK to `FactTicket` or ticket dimension, depending final implementation.
- `SourceSnapshotIndex` (`idx`).
- `TurnNumber` (`turn`).
- `AssigneeAgentKey` — nullable.
- `ReporterEmployeeKey` if needed for analysis.
- `StartedAt`, `EndedAt`.
- `TurnElapsedMinutes` — derived from started/ended after validation.
- `WorkflowTotalTime`, `ProcessingSteps`, `ContributorCount`, `CommentCount` if retained at turn grain.
- Source status/priority/work type snapshot values if needed for historical context.

**Rules:**
- Preserve one row per source turn.
- Do not assume turn duration is active work time.
- Agent workload measures should primarily use this fact, not only the ticket's final assignee.
- Null assignee stays null / unknown.

### 7.3 `dw.FactTicketChange`

**Grain:** One row per source change-history event (`issues_change_history.id`).

**Purpose:** Status lifecycle, assignee changes, reopen events and historical state reconstruction.

Suggested attributes/measures:
- `TicketChangeKey` — surrogate primary key.
- `SourceChangeID` — unique source history ID.
- `TicketKey`.
- `ChangedDateKey`, `ChangedAt`.
- `ChangedField` (`status` or `assignee` in source).
- `NewValue`.
- `NewAssigneeAgentKey` — nullable, populated only for assignee changes that map successfully.
- `ChangeGroupID`.

**Rules:**
- Preserve event order using timestamp and source event ID as deterministic tie-breakers.
- Do not assume every change group represents a separate user action.
- Use status events for as-of state reconstruction only after defining the initial-state and same-timestamp rules.

### 7.4 `dw.FactTicketUtterance`

**Grain:** One row per utterance (`sample_utterances` candidate key `(id, utr_seq)`).

**Purpose:** Limited conversation/text analysis.

Suggested attributes/measures:
- `UtteranceKey` — surrogate primary key.
- `TicketKey`.
- `SourceCommentID`, `CommentSequence`, `UtteranceSequence`.
- `AuthorSourceID`, `AuthorEmployeeKey` nullable.
- `CreatedAt`, `IsPrivate`, `AuthorRole`, `ActionBody`.

**Rules:**
- This source covers only 360 tickets.
- Preserve private/public indicator and apply access controls before exposing comment text.
- Preserve masked placeholders. Do not attempt to infer removed identities or technical details.

### 7.5 `dw.FactTicketSLA`

**Grain:** One row per source ticket (`ticket_sla_mapping.SourceTicketID`).

**Purpose:** Store simulated SLA eligibility, calculated business-clock values and simulated resolution outcome.

Suggested attributes/measures:
- `TicketSLAKey` — surrogate primary key.
- `TicketKey`.
- `SLAKey`.
- `EligibilityStatus`, `ExclusionReason`, `AssignmentReason`.
- `ClockMethod`, `PauseValidation`.
- `ElapsedBusinessMinutes`, `PausedBusinessMinutes`, `NetBusinessMinutes`.
- `ResolutionSLAStatus`.
- `ExperimentalOpenStateBusinessMinutes`.

**Rules:**
- `SourceTicketID` is one-to-one with source ticket ID.
- `SLAKey` is nullable for excluded tickets.
- Label all results as simulated.
- Do not calculate response compliance from the experimental open-state proxy.
- Keep unresolved eligible tickets as not evaluated, not breached.

## 8. Proposed dimensions and reference tables

### 8.1 `dw.DimEmployee`

**Grain:** One row per synthetic employee (`EmployeeID`).

Suggested columns:
- `EmployeeKey` — surrogate primary key.
- `EmployeeID` — unique synthetic business key.
- `EmployeeCode`, `SyntheticEmployeeName`.
- `DepartmentKey`, `LocationKey`.
- `SyntheticJobTitle`, `SyntheticEmploymentType`, `SyntheticEmploymentStatus`.
- `SyntheticJoiningDate`, `SyntheticManagerEmployeeID`.
- `AccountType`, `IsSynthetic`.

**Caution:** Names, department, title, location, employment and manager attributes are synthetic.

### 8.2 `dw.DimAgent`

**Grain:** One row per mapped source assignee (`AgentID`).

Suggested columns:
- `AgentKey` — surrogate primary key.
- `AgentID` — unique synthetic business key.
- `EmployeeKey`.
- `SourceAssigneeID` — preserve as `NVARCHAR`.
- `SyntheticAgentName`, `SupportTeamKey`, `SyntheticSupportLevel`, `SyntheticSpecialization`.
- `SyntheticJoiningDate`, `SyntheticEmploymentStatus`, `SyntheticManagerAgentID`.
- `AccountType`, `IncludeInProductivityRanking`, `IsSynthetic`.

**Caution:** Treat this as an agent mapping/activity dimension. `AssumedHuman` is not verified human identity. The `4ggo` account is marked suspected automation and excluded from ranking visuals by the supplied assumptions.

### 8.3 Other dimensions

| Dimension | Grain | Key attributes |
|---|---|---|
| `dw.DimDepartment` | One synthetic department | Department ID, name, code, description, location, synthetic head |
| `dw.DimSupportTeam` | One synthetic team | Team ID, name, support level, synthetic manager |
| `dw.DimLocation` | One synthetic location | Location ID, city, state, country, timezone |
| `dw.DimWorkType` | One original `issue_type` member | Category ID, original category, WorkClass, ITServiceDomain, SLA eligibility flag |
| `dw.DimPriority` | One source priority member | Original priority, including `unknown` |
| `dw.DimStatus` | One source status member | Original status and approved reporting group |
| `dw.DimResolution` | One source resolution member | Original resolution value |
| `dw.DimSLA` | One simulated SLA rule | SLA ID, policy name, priority, work-type scope, targets, effective dates, synthetic flag |
| `dw.DimDate` | One calendar date | Date key, date, month, quarter, year, weekday attributes |

`DimDate` can be generated in SQL because it is a standard calendar dimension; its existence does not imply source business-calendar or holiday truth.

### 8.4 Standalone reference

`business_calendar.csv` has one row per weekday and is a simulated rule table. It may be loaded as `ref.BusinessCalendar` rather than a dimensional table. Its assumed calendar is Monday–Friday, 09:00–17:00 UTC, without holiday, local-time-zone or daylight-saving adjustments.

`holidays_by_country.csv` is a separate original source reference with masked country codes. Do not join it to synthetic locations as if those codes represented known real countries.

## 9. Mapping and relationship requirements

### 9.1 Source mappings

- `reporter_employee_mapping`: original reporter ID → EmployeeID.
- `assignee_agent_mapping`: original assignee ID → AgentID and EmployeeID.
- `category_mapping`: original `issue_type` → CategoryID.
- `ticket_sla_mapping`: source ticket ID → optional SLAID and simulated evaluation fields.

Source person/account IDs must be stored as `NVARCHAR` and normalized consistently. Some source IDs may include punctuation or spaces. The source documentation also notes that some numeric-looking IDs may appear with a `.0` suffix; apply a documented normalization rule only after confirming the source representation, and retain the raw value for audit.

### 9.2 Core relationship cardinalities

| From | To | Cardinality |
|---|---|---|
| `issues.id` | `ticket_sla_mapping.SourceTicketID` | 1:1 |
| `issues.issue_reporter` | `reporter_employee_mapping.OriginalSourceReporterID` | many:1 |
| `issues_snapshot.issue_assignee` | `assignee_agent_mapping.OriginalSourceAssigneeID` | many:0..1 |
| `issues.issue_type` | `category_mapping.OriginalCategory` | many:1 |
| Mapping `EmployeeID` | `employees.EmployeeID` | many:1 across mappings |
| `agents.EmployeeID` | `employees.EmployeeID` | 1:1 in supplied mapping |
| `agents.SyntheticSupportTeamID` | `support_teams.SupportTeamID` | many:1 |
| `employees.SyntheticDepartmentID` | `departments.DepartmentID` | many:1 |
| `ticket_sla_mapping.SLAID` | `sla_rules.SLAID` | many:0..1 |
| `category_mapping.CategoryID` | `service_categories.CategoryID` | many:1 |
| `issues_snapshot.id` | `issues.id` | many:1 |
| `issues_change_history.issueid` | `issues.id` | many:1 |
| `sample_utterances.issueid` | `issues.id` | many:1 |

The supplied source mapping reports 1,114 reporter IDs and 472 snapshot assignee IDs. The ticket-level `issues.issue_assignee` column has fewer distinct non-null assignee IDs; the snapshot is the broader assignee scope. Missing assignments must remain missing.

### 9.3 Role-playing dimensions in Power BI

A ticket can reference an employee as reporter and an agent as assignee. Use separate role-playing relationships or explicit role-specific views/measures to avoid ambiguous filter paths.

Recommended semantic model:
- Ticket → Reporter Employee
- Ticket → Final Assignee Agent
- Ticket Turn → Turn Assignee Agent
- Ticket → Work Type / Priority / Status / Resolution / Date
- Ticket SLA → SLA
- Ticket Change → Ticket and change date
- Utterance → Ticket and created date

Avoid multiple active filter paths that allow the same employee dimension to filter a fact in conflicting roles.

## 10. Referential integrity and circular foreign keys

The supplementary data contains self-referencing or mutually dependent manager/head references:
- Department → synthetic department head employee.
- Support team → synthetic manager agent.
- Employee → synthetic manager employee.
- Agent → synthetic manager agent.

Recommended load sequence:
1. Load base reference rows without circular manager/head foreign keys.
2. Load employees and agents with manager/head columns initially nullable or held in staging.
3. Load departments and support teams.
4. Validate that each referenced manager/head key exists.
5. Add or populate the manager/head references.
6. Add the corresponding self-referencing foreign-key constraints after all rows are present.

Do not disable constraints permanently. Record any intentionally null top-level manager/head values.

## 11. Data quality and validation requirements

Run validations at every load.

### 11.1 Key checks
- `issues.id` unique and non-null.
- Snapshot `(id, turn)` unique; `idx` unique.
- Change-history `id` unique.
- Utterance `(id, utr_seq)` validated as candidate key.
- Each supplementary primary key unique and non-null.
- `ticket_sla_mapping.SourceTicketID` unique and covers the source ticket population.

### 11.2 Relationship checks
- Snapshot, history and utterance ticket IDs must resolve to `issues.id`.
- Reporter and assignee mappings must resolve to employees/agents as specified.
- Category mappings must resolve to service categories.
- SLA mapping must resolve to an SLA rule only when `SLAID` is populated.
- Department, team, employee and agent relationships must resolve.
- Null source assignees must not be force-mapped.

### 11.3 Value and date checks
- Preserve `unknown` priority.
- Check creation timestamp is not later than resolution timestamp.
- Check snapshot start/end ordering and negative durations.
- Validate status and resolution values against observed source domains.
- Check mapping consistency for IDs that appear as both reporter and assignee.
- Check SLA eligibility, exclusions, clock method and evaluation status for consistency.

### 11.4 Audit and reprocessing
Maintain:
- `etl.LoadBatch` — batch ID, source, start/end, status, rows read/inserted/updated/rejected.
- `etl.DataQualityIssue` — table, key, rule, severity, offending value, batch ID.
- `etl.LoadError` — source file, row/key, error message, batch ID.
- `etl.Watermark` — last successful extraction point for incremental sources.

These are recommended operational control tables, not part of the original dataset.

## 12. Data loading sequence

### Phase A — Raw landing
1. Create database and schemas (`raw`, `stg`, `dw`, `ref`, `etl`).
2. Load original CSVs unchanged into raw tables.
3. Load all supplementary CSVs into raw tables.
4. Record file name, load batch, timestamp and row counts.

### Phase B — Standardization
5. Validate encodings, delimiters, headers and row counts.
6. Standardize source IDs without losing raw values.
7. Convert date/time and numeric fields.
8. Validate candidate keys and relationships.
9. Load rejected records and quality results into audit tables.

### Phase C — Reference dimensions
10. Load locations, departments, employees, support teams and agents.
11. Load work types, category mappings, SLA rules and business calendar.
12. Add circular manager/head references after validation.
13. Load date dimension.

### Phase D — Facts
14. Load `FactTicket`.
15. Load `FactTicketTurn`.
16. Load `FactTicketChange`.
17. Load `FactTicketUtterance`.
18. Load `FactTicketSLA`.

### Phase E — Semantic layer
19. Create reporting views for ticket, turn, status history, SLA and data quality.
20. Validate reconciliations and row counts.
21. Build Power BI relationships and measures from the metric definitions.
22. Test that ticket counts do not multiply when combining dimensions or facts.

For the first build, a controlled full load is recommended. Add incremental loading only after source update behavior and reliable watermarks are confirmed.

## 13. SQL Server implementation conventions

Recommended:
- Use schemas to separate raw, staging, warehouse, reference and ETL objects.
- Use surrogate integer keys in warehouse dimensions/facts.
- Retain original business/source IDs as alternate keys.
- Use `NVARCHAR` for source reporter/assignee/account identifiers.
- Use `DATETIME2` for timestamps after parsing and timezone assumptions are documented.
- Use `DECIMAL` for durations/quantities where fractional precision is needed.
- Use explicit `NULL` for unknown or unavailable values; do not use fabricated identifiers.
- Add primary keys, unique constraints, foreign keys and indexes after profiling and load-order decisions.
- Keep original source tables immutable; transformations belong in staging/warehouse objects.

## 14. Power BI semantic model requirements

- Use a star-oriented semantic model with facts at their natural grains.
- Avoid directly relating multiple fact tables to one another.
- Use one-to-many, single-direction dimension-to-fact relationships by default.
- Use role-playing date and employee/agent dimensions where required.
- Create measures using documented definitions in `METRIC_DEFINITIONS.md`.
- Keep simulated SLA measures and synthetic organizational attributes visibly labelled.
- Provide coverage cards for unknown priority, unassigned tickets and missing timestamps.
- Keep the utterance text model separate or access-controlled due to private-comment indicators.
- Do not enable department/team performance claims from randomly assigned synthetic attributes.

## 15. Security, privacy and governance

- Treat source IDs as pseudonymous identifiers, not verified personal identities.
- Do not attempt to re-identify source users.
- Restrict access to comment text, particularly rows marked private.
- Keep source and synthetic data lineage visible.
- Attribute the original dataset under the stated CC BY 4.0 terms as documented in `DATASET_SOURCE_ATTRIBUTION.md`.
- The synthetic additions and simulated SLA rules must not be represented as endorsed or supplied by the dataset creator.

## 16. Assumptions and limitations

1. All supplementary people and organizational attributes are synthetic.
2. The 1,237 employee records represent distinct source reporter/assignee IDs under a one-ID-per-person assumption; shared accounts cannot be ruled out.
3. All assignees are assigned to synthetic IT organization structures; these structures are not observed in the source.
4. `4ggo` is heuristically marked suspected automation and excluded from rankings; this is not definitive proof of automation.
5. Work types are source `issue_type` values, not verified IT service domains.
6. SLA targets and business calendar are simulated; the calendar assumes weekdays 09:00–17:00 UTC and does not apply holidays, local time zones or daylight saving.
7. First-response timestamps, verified root causes, actual capacity, shifts, effort hours and full-population appraisal scores are unavailable.
8. The utterance dataset is limited to 360 issues.
9. March 2023 is partial and should not be treated as a complete monthly period.
10. Internal consistency checks do not prove that synthetic attributes are realistic or that simulated SLA outcomes represent actual organizational performance.

## 17. Acceptance criteria

The data layer is ready for analytical development when:

- All original and supplementary files load with recorded row counts.
- Source facts remain unchanged and traceable to their input files.
- All defined primary/candidate keys pass validation or have documented exceptions.
- All expected foreign-key relationships pass, with legitimate nulls retained.
- Ticket, turn, change and utterance facts retain their correct grains.
- Ticket counts reconcile to the source ticket population.
- No direct multi-fact join inflates ticket counts.
- Simulated SLA eligibility and results reconcile to the supplied mapping.
- Synthetic attributes and unsupported metrics are clearly labelled.
- Power BI measures reconcile to the definitions in `METRIC_DEFINITIONS.md`.

## 18. Related project documents

- `BRD.md` — Business Requirements Document
- `METRIC_DEFINITIONS.md` — KPI definitions and calculation rules
- `DATASET_INVENTORY.md` — Source files, sizes, row counts and profiling
- `DATA_DICTIONARY.md` — Column-level descriptions
- `DATA_QUALITY_REPORT.md` — Validation results
- `GAP_ANALYSIS.md` — Missing business information and limitations
- `SYNTHETIC_DATA_ASSUMPTIONS.md` — Synthetic data and simulated SLA rules
- `DATA_RELATIONSHIP_DOCUMENTATION.md` — Source-level relationship details
- `DATASET_SOURCE_ATTRIBUTION.md` — Dataset attribution and licence information

---
**End of document**
