# Metric Definitions

**Project:** Enterprise IT Operations Intelligence Platform  
**Document type:** KPI and analytical metric specification  
**Version:** 1.0  
**Prepared:** 26 December 2026  
**Status:** Proposed definitions for implementation and review

---

## 1. Purpose

This document defines the metrics used by the platform so that SQL queries, Python analysis, Power BI measures and management reports use consistent calculations.

The source is the *Help Desk Tickets*, Version 3 dataset by Mohammad Abdellatif. The project also includes synthetic employee, department, agent, team, location and SLA reference data. Any metric that depends on synthetic attributes or simulated SLA rules must be labelled accordingly.

## 2. Measurement principles

1. **Respect the data grain.** `issues.csv` is one row per ticket; `issues_snapshot.csv` is one row per ticket-processing turn; `issues_change_history.csv` is one row per recorded field change; `sample_utterances.csv` is one row per utterance.
2. **Do not count joined rows as tickets.** Use distinct ticket IDs or aggregate each child fact to ticket grain before joining it to ticket-level data.
3. **Keep source facts separate from assumptions.** Original values remain distinguishable from synthetic attributes and calculated values.
4. **Show denominators.** Rates must display their numerator, denominator and excluded population where relevant.
5. **Handle missing values explicitly.** Unknown priority, missing assignee, missing resolution timestamps and unresolved tickets must not be silently imputed.
6. **Use an explicit reporting date.** Backlog and as-of measures must be calculated against a selected date, not simply the current row status.
7. **Do not infer causation.** Category, status, priority and processing patterns can indicate associations or bottlenecks; they do not independently prove root cause.

## 3. Recommended analysis window

- Use **2019 onward** as the preferred window for trend analysis because earlier years have substantially poorer priority and assignee coverage.
- 2019 still contains approximately 5.6% unknown priority.
- Assignee gaps in 2019 onward range approximately from 5% to 14% by year.
- The 2023 source data ends on **14 March 2023**. Exclude March 2023 from monthly training and month-over-month comparisons unless it is explicitly labelled partial-month data.
- For forecasting, use complete historical periods, validate with a time-based holdout, and report forecast error. Do not present the historical forecast as a current operational forecast.

## 4. Core ticket metrics

### 4.1 Total tickets created

**Definition:** Number of distinct source tickets created within the selected date range.

**Formula:**

`COUNT(DISTINCT issues.id)`

**Date field:** `issues.issue_created`  
**Grain:** Ticket  
**Filters:** Apply the selected work-type, priority, project and date filters. Do not automatically exclude tickets with unknown priority.

**Notes:** The ticket fact is the authoritative source for ticket counts. Do not count rows from snapshots, history or utterances as tickets.

### 4.2 Tickets by status

**Definition:** Distinct tickets grouped by the source's current `issue_status` value.

**Formula:** Distinct ticket count grouped by `issues.issue_status`.

**Notes:** Preserve source status values. The source contains values such as `closed`, `done`, `waiting`, `open`, `in_progress`, `resolved`, `reopened` and other workflow states. Do not assume all statuses have identical operational meaning. Create and document a status-group mapping before publishing high-level Open / In Progress / Completed groupings.

### 4.3 Tickets by priority

**Definition:** Distinct tickets grouped by source `issue_priority`.

**Formula:** Distinct ticket count grouped by `issues.issue_priority`.

**Notes:** Keep `unknown` as a visible category. Do not redistribute unknown-priority tickets across known priorities.

### 4.4 Average resolution duration

**Definition:** Average elapsed time between ticket creation and its recorded resolution timestamp, for tickets with valid timestamps.

**Per-ticket formula:**

`DATEDIFF(second, issue_created, issue_resolution_date) / 3600.0`

**Aggregate formula:**

`AVG(valid per-ticket resolution hours)`

**Inclusion:** Require non-null `issue_created` and `issue_resolution_date`, and a non-negative duration. Report the number of tickets included and excluded.

**Date basis:** Use `issue_created` for cohort/trend analysis. Use `issue_resolution_date` when grouping by resolution period.

**Important:** This is elapsed calendar time, not staffed effort, agent working time or the simulated business-hours SLA clock. Do not substitute `wf_total_time` without separately validating its meaning and units.

### 4.5 Median resolution duration

**Definition:** Median of the same valid per-ticket elapsed resolution durations used in 4.4.

**Formula:** `PERCENTILE_CONT(0.5)` or an equivalent median calculation over valid durations.

**Reason:** Resolution durations are often skewed; median provides a useful companion to the average.

### 4.6 Unresolved tickets

**Definition:** Tickets without a recorded `issue_resolution_date` at the source's observed endpoint.

**Formula:** Distinct tickets where `issue_resolution_date IS NULL`.

**Notes:** This is a source-data unresolved proxy, not a historical as-of backlog calculation. Review status values and timestamp inconsistencies before treating it as a definitive operational state.

### 4.7 Backlog as of a reporting date

**Definition:** Tickets created on or before the selected reporting date that had not reached a qualifying resolved state by that date.

**Required logic:** Reconstruct status as of the selected date from `issues_change_history` where possible, using the ordered status-change events and a documented initial-state rule. If reliable reconstruction is not possible, show only a clearly labelled **current unresolved snapshot** based on available source fields.

**Do not:** Use today's `issue_status` to claim historical backlog for a past date.

**Ageing:** For unresolved tickets, calculate `reporting date - issue_created`; group into transparent age bands such as 0–2, 3–7, 8–14, 15–30 and over 30 days. These are reporting bands, not source-defined SLA thresholds.

### 4.8 Reopened tickets and reopen rate

**Definition:** A ticket is considered reopened if its status history contains a transition to the source status `reopened`.

**Formula:**

`Distinct tickets with at least one status change to 'reopened' / distinct tickets in the selected eligible population * 100`

**Notes:** Count each ticket once in the numerator even if it was reopened multiple times. A separate reopen-event count may be reported from history. State the denominator used. Do not rely only on the current status because a ticket may have been reopened and later closed.

### 4.9 Reassignment rate

**Definition:** Percentage of tickets with more than one distinct non-null assignee recorded across processing turns or assignee-change history.

**Formula:**

`Tickets with >1 distinct non-null assignee / tickets with at least one known non-null assignee * 100`

**Primary source:** `issues_snapshot.issue_assignee`, cross-checked against `issues_change_history` where `field = 'assignee'`.

**Notes:** Normalize source IDs consistently before comparing. Do not count blank assignments as people. Distinguish the number of tickets reassigned from the total number of reassignment events.

## 5. Agent and team activity metrics

### 5.1 Processing turns

**Definition:** Number of assignment/processing-turn records in `issues_snapshot`.

**Formula:** Count of snapshot rows, grouped by the mapped source assignee / AgentID.

**Grain:** One row per ticket and turn (candidate key `(id, turn)`).

**Notes:** This measures recorded processing activity, not productivity or effort quality.

### 5.2 Distinct tickets handled

**Definition:** Number of distinct tickets with at least one snapshot turn assigned to the agent.

**Formula:** `COUNT(DISTINCT issues_snapshot.id)` by mapped assignee.

**Notes:** A ticket handled by multiple agents contributes once to each agent's handled-ticket count. Therefore, agent counts are not additive to the overall ticket count.

### 5.3 Recorded turn duration

**Definition:** Elapsed duration between `issues_snapshot.started` and `issues_snapshot.ended` for a processing turn.

**Formula:**

`DATEDIFF(second, started, ended) / 3600.0`

**Inclusion:** Valid non-null timestamps and non-negative duration.

**Notes:** This is elapsed assignment-turn duration, not verified active work time. It may include waiting or idle time. Do not call it hours worked.

### 5.4 Agent workload distribution

**Definition:** Distribution of processing turns, distinct tickets handled and recorded turn duration across mapped agents.

**Recommended presentation:** Show all three measures together, plus missing/unassigned coverage. Exclude the `4ggo` account from agent ranking visuals as documented in the synthetic-data assumptions, while retaining its source records for audit and separate automation-account reporting.

**Important:** The synthetic team, support level, specialization, manager and employment attributes are randomly assigned. Do not use them to claim real team/level performance differences.

### 5.5 Agent resolution association

**Definition:** Number of tickets resolved where the agent appears in the ticket's processing history.

**Caution:** A ticket may have multiple agents. Do not attribute the entire resolution outcome exclusively to the last assignee or to every agent without stating the attribution rule. Prefer reporting last-assignee association separately from all-agent participation.

**Prohibited interpretation:** Do not label these activity metrics as definitive individual productivity scores or employee performance ratings.

## 6. Simulated SLA metrics

All SLA results in this project are **simulated analytical outputs**, not actual company SLA performance.

### 6.1 SLA eligibility

A ticket is eligible only when its source work type is one of:

- `Ticket`
- `Service`
- `HD Service`
- `Assistance`

and its source priority is known (not `unknown`).

The authoritative eligibility and exclusion fields are in `ticket_sla_mapping`.

### 6.2 Evaluated resolved tickets

**Definition:** Eligible tickets with a valid resolution result that the simulated SLA process evaluated.

Use `ticket_sla_mapping.ResolutionSLAStatus` and include only `Met` and `Breached`.

Current reported counts in the supplied documentation:

- Met: 14,843
- Breached: 7,539
- Evaluated: 22,382
- Eligible but unresolved / not evaluated: 718
- Excluded: 43,591

### 6.3 Simulated resolution SLA compliance rate

**Formula:**

`Met / (Met + Breached) * 100`

Using the supplied counts:

`14,843 / 22,382 * 100 = approximately 66.3%`

**Label in every report:** `Simulated Resolution SLA Compliance`

**Denominator:** Eligible, resolved tickets evaluated by the simulated SLA process. Do not include excluded or unresolved tickets in this denominator.

### 6.4 Simulated SLA breach rate

**Formula:**

`Breached / (Met + Breached) * 100`

This is the complement of the simulated compliance rate for the same evaluated population.

### 6.5 Simulated resolution clock

Use `ticket_sla_mapping.NetBusinessMinutes` when the row's clock method and pause validation permit the adjusted calculation. The generated rules assume Monday–Friday, 09:00–17:00 UTC; no holidays, local time zones or daylight saving adjustments are applied.

Where pause validation did not pass, the generated mapping may use elapsed business minutes without pause adjustment. Retain `ClockMethod` and `PauseValidation` as audit fields and expose them in validation summaries.

### 6.6 Response target

`ResponseTargetMinutes` is a simulated reference target only. The dataset does not provide a reliable first-response timestamp. Therefore:

- Do not calculate or publish first-response SLA compliance.
- Do not treat `ExperimentalOpenStateBusinessMinutes` as first-response time.
- Do not present a response SLA breach rate.

### 6.7 Resolution outcomes

The source includes `Done`, `Won't Do`, `Duplicate` and `Cannot Reproduce`. The generated SLA evaluation includes resolved tickets across these outcomes. If a report is intended to cover only completed work, apply an explicit `issue_resolution = 'Done'` filter and label it accordingly.

## 7. Department, location and team metrics

The supplementary department, location, team, title, level and manager attributes are synthetic. They were generated for relational modelling and demonstration.

Permitted:
- Demonstrate that the warehouse can join tickets to employee and organizational dimensions.
- Show clearly labelled sample visuals using synthetic organizational attributes.
- Demonstrate slicers, drill-through and role-playing dimensions.

Not permitted:
- Claim that one real department raises more tickets than another.
- Claim that one real team or support level resolves tickets faster.
- Infer actual office, manager, staffing, department or team performance.
- Make staffing or resource-allocation recommendations from randomly assigned synthetic attributes.

If shown, label visuals prominently: **Synthetic organizational assignments — illustrative only**.

## 8. Work type and root-cause analysis

`issue_type` values are source work types (for example Ticket, Service, Story, Task, Vacation and Bug), not verified IT service domains.

`service_categories.ITServiceDomain` is `Unclassified`. Do not relabel work types as network, hardware, access, application or other IT service domains unless reliable source evidence is added and documented.

The dataset does not contain a verified root-cause field. Use wording such as **recurring patterns**, **associated factors** or **candidate investigation areas**. Do not report causal conclusions as established facts.

## 9. Conversation and appraisal data

- `sample_utterances.csv` covers only a subset of 360 issues. Any text analysis must state this limited coverage and consider private comments and masked placeholders.
- The manager-appraisal workbook is a sample of 747 rows, with issue-level fields blank on continuation rows and some scores/notes missing. Do not generalize sample appraisal scores to all agents or all tickets.
- Do not create missing ratings or infer customer satisfaction.

## 10. Data quality and coverage measures

Recommended operational data-quality metrics:

| Metric | Definition |
|---|---|
| Missing priority rate | Tickets with `issue_priority = 'unknown'` / all tickets |
| Missing assignee rate | Tickets with null `issue_assignee` / all tickets |
| Missing resolution timestamp rate | Tickets with null `issue_resolution_date` / all tickets |
| Invalid resolution duration count | Tickets with resolution timestamp earlier than creation timestamp |
| Snapshot ticket coverage | Distinct snapshot ticket IDs / distinct issue ticket IDs |
| Orphan child-record count | Snapshot/history/utterance rows whose ticket ID has no matching issue |
| Mapping coverage | Source reporter/assignee IDs successfully mapped / distinct non-null source IDs in the relevant source scope |

Always show the population and date window alongside a data-quality rate.

## 11. Forecasting metrics

Forecast only on complete monthly periods, preferably 2019 through February 2023 for the available source period. March 2023 is partial and must be excluded from monthly training and standard month-over-month comparisons.

Recommended evaluation metrics:
- **MAE:** Mean Absolute Error, in tickets.
- **RMSE:** Root Mean Squared Error, in tickets; penalizes larger errors.
- **WAPE:** Sum of absolute errors divided by sum of actual values, expressed as a percentage; define handling when the denominator is zero.

Use chronological train/validation/test splits. Compare against a simple baseline (for example, prior-period or seasonal-naive volume). Do not use random train/test splitting for time series.

Forecasts describe historical patterns in this dataset. They do not represent live company demand.

## 12. Metric implementation register

| Metric | Primary source | Grain | Important limitation |
|---|---|---|---|
| Ticket volume | `issues.csv` | Ticket | Count distinct `id` |
| Status / priority mix | `issues.csv` | Ticket | Preserve source values |
| Resolution duration | `issues.csv` | Ticket | Calendar elapsed time |
| Backlog | History + issues | Ticket as of date | Requires status reconstruction |
| Reopen rate | Change history | Ticket / event | Count distinct tickets in rate |
| Reassignment rate | Snapshot + history | Ticket / assignee | Ignore blank assignees |
| Agent activity | Snapshot | Ticket-turn | Not verified productivity |
| Simulated SLA compliance | `ticket_sla_mapping.csv` | Ticket | Simulated policy and calendar |
| Conversation analysis | Utterances | Utterance | Only 360 issues |
| Department analysis | Synthetic mappings | Ticket / employee | Illustrative only |
| Forecasting | Ticket creation dates | Month | Historical, partial final month |

## 13. Change control

If a metric formula, denominator, date field, status mapping, SLA rule or exclusion changes:
1. Update this document.
2. Update the corresponding SQL view or stored procedure.
3. Update Power BI measures and report labels.
4. Record the reason and effective version.
5. Reconcile headline totals against the documented source population.

---
**End of document**
