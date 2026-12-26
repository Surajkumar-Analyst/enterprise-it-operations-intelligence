# Dataset Inventory (Phase 1)

**Source:** Mohammad Abdellatif, *Help Desk Tickets*, Mendeley Data, v3, https://doi.org/10.17632/btm76zndnt.3, listed as CC BY 4.0 (checked online; the ZIP itself has no licence text, and I did not compare file hashes with the published ones).

Original files were only read, never modified. `null` = empty values; `unique` excludes nulls.

## All files in the ZIP

| File | Bytes | SHA-256 (first 16) |
|---|---|---|
| EXAMPLE.md | 27,503 | `71de05944e1f1a32` |
| FEATURES.md | 14,794 | `e9443bffac536232` |
| db.png | 475,669 | `44fce9a0449d706f` |
| holidays_by_country.csv | 67,198 | `f97e9df840ea5ec7` |
| issues.csv | 20,586,538 | `eab3b8857bc19bd9` |
| issues_change_history.csv | 18,912,269 | `93f6d99893bac6eb` |
| issues_snapshot.csv | 28,488,246 | `89975cd7e0868408` |
| issues_snapshot_sample.xlsx | 105,863 | `f9b4d947e231ad51` |
| process-flow.png | 47,767 | `e2961ba10b7b86d5` |
| sample_utterances.csv | 3,380,477 | `6486067634164a8d` |

## issues.csv

- Rows: 66,691; columns: 58; exact duplicate rows: 0
- Primary/candidate key: `id`
- Foreign key candidates: `issue_reporter`, `issue_assignee`, `issue_proj` (country prefix for external projects)
- Date range `started`: 2007-04-15 to 2023-03-14
- Date range `ended`: 2013-01-07 to 2023-03-14
- Date range `issue_created`: 2007-04-15 to 2023-03-14
- Date range `issue_resolution_date`: 2013-01-07 to 2023-03-14
- Date range `last_change_date`: 2016-04-02 to 2023-03-14

| Column | Type | Null | Unique |
|---|---|---|---|
| `id` | integer | 0 | 66,691 |
| `started` | datetime | 0 | 66,281 |
| `ended` | datetime | 0 | 65,786 |
| `issue_num` | integer | 0 | 3,542 |
| `issue_proj` | text | 0 | 358 |
| `issue_reporter` | text | 0 | 1,114 |
| `issue_assignee` | text | 31,047 | 381 |
| `issue_contr_count` | integer | 0 | 9 |
| `issue_type` | text | 0 | 15 |
| `issue_priority` | text | 0 | 7 |
| `issue_created` | datetime | 0 | 66,281 |
| `issue_resolution_date` | datetime | 853 | 64,938 |
| `issue_resolution` | text | 853 | 4 |
| `issue_status` | text | 0 | 15 |
| `issue_comments_count` | integer | 0 | 198 |
| `last_change_date` | datetime | 1 | 59,651 |
| `wf_in_review` | integer | 66,614 | 61 |
| `wfe_in_review` | integer | 0 | 3 |
| `wf_deployment` | decimal | 66,556 | 105 |
| `wfe_deployment` | integer | 0 | 5 |
| `wf_resolved` | decimal | 38,546 | 17,870 |
| `wfe_resolved` | integer | 0 | 9 |
| `wf_open` | decimal | 78 | 53,083 |
| `wfe_open` | integer | 0 | 8 |
| `wf_monitoring` | decimal | 66,173 | 449 |
| `wfe_monitoring` | integer | 0 | 5 |
| `wf_done` | decimal | 65,831 | 765 |
| `wfe_done` | integer | 0 | 6 |
| `wf_pending_customer_approval` | decimal | 66,437 | 254 |
| `wfe_pending_customer_approval` | integer | 0 | 6 |
| `wf_rejected` | decimal | 66,579 | 110 |
| `wfe_rejected` | integer | 0 | 3 |
| `wf_testing_monitoring` | integer | 66,401 | 287 |
| `wfe_testing_monitoring` | integer | 0 | 5 |
| `wf_in_progress` | decimal | 29,944 | 30,898 |
| `wfe_in_progress` | integer | 0 | 24 |
| `wf_reopened` | decimal | 64,568 | 1,407 |
| `wfe_reopened` | integer | 0 | 7 |
| `wf_to_do` | decimal | 65,906 | 732 |
| `wfe_to_do` | integer | 0 | 6 |
| `wf_validation` | decimal | 63,730 | 2,920 |
| `wfe_validation` | integer | 0 | 11 |
| `wf_resolved_under_monitoring` | decimal | 64,760 | 1,920 |
| `wfe_resolved_under_monitoring` | integer | 0 | 5 |
| `wf_closed` | decimal | 65,096 | 1,381 |
| `wfe_closed` | integer | 0 | 8 |
| `wf_waiting` | decimal | 46,987 | 19,452 |
| `wfe_waiting` | integer | 0 | 20 |
| `wf_cancelled` | decimal | 66,531 | 131 |
| `wfe_cancelled` | integer | 0 | 4 |
| `wf_under_review` | decimal | 64,870 | 1,550 |
| `wfe_under_review` | integer | 0 | 5 |
| `wf_approved` | decimal | 65,061 | 1,539 |
| `wfe_approved` | integer | 0 | 8 |
| `wf_pending_deployment` | decimal | 65,278 | 1,408 |
| `wfe_pending_deployment` | integer | 0 | 7 |
| `wf_total_time` | decimal | 0 | 65,322 |
| `processing_steps` | integer | 0 | 47 |

## issues_snapshot.csv

- Rows: 90,963; columns: 60; exact duplicate rows: 0
- Primary/candidate key: `(id, turn)`; `idx` is also unique
- Foreign key candidates: `id` → issues.id; `issue_reporter`, `issue_assignee`
- Date range `started`: 2007-04-15 to 2023-03-14
- Date range `ended`: 2013-01-07 to 2023-03-14
- Date range `issue_created`: 2007-04-15 to 2023-03-14
- Date range `issue_resolution_date`: 2013-01-07 to 2023-03-14
- Date range `last_change_date`: 2016-04-02 to 2023-03-14

| Column | Type | Null | Unique |
|---|---|---|---|
| `idx` | integer | 0 | 90,963 |
| `id` | integer | 0 | 66,691 |
| `started` | datetime | 0 | 90,538 |
| `ended` | datetime | 0 | 89,804 |
| `issue_num` | integer | 0 | 3,542 |
| `issue_proj` | text | 0 | 358 |
| `issue_reporter` | text | 0 | 1,114 |
| `issue_assignee` | text | 31,047 | 472 |
| `issue_contr_count` | integer | 0 | 9 |
| `issue_type` | text | 0 | 15 |
| `issue_priority` | text | 0 | 7 |
| `issue_created` | datetime | 0 | 66,281 |
| `issue_resolution_date` | datetime | 1,445 | 64,938 |
| `issue_resolution` | text | 1,445 | 4 |
| `issue_status` | text | 0 | 15 |
| `issue_comments_count` | integer | 0 | 182 |
| `last_change_date` | datetime | 1 | 59,651 |
| `wf_in_review` | integer | 90,877 | 66 |
| `wfe_in_review` | integer | 0 | 3 |
| `wf_deployment` | decimal | 90,814 | 117 |
| `wfe_deployment` | integer | 0 | 4 |
| `wf_resolved` | decimal | 62,250 | 18,218 |
| `wfe_resolved` | integer | 0 | 9 |
| `wf_open` | decimal | 21,357 | 54,476 |
| `wfe_open` | integer | 0 | 5 |
| `wf_monitoring` | decimal | 90,423 | 467 |
| `wfe_monitoring` | integer | 0 | 5 |
| `wf_done` | decimal | 90,078 | 786 |
| `wfe_done` | integer | 0 | 6 |
| `wf_pending_customer_approval` | decimal | 90,692 | 271 |
| `wfe_pending_customer_approval` | integer | 0 | 6 |
| `wf_rejected` | decimal | 90,850 | 111 |
| `wfe_rejected` | integer | 0 | 3 |
| `wf_testing_monitoring` | integer | 90,658 | 302 |
| `wfe_testing_monitoring` | integer | 0 | 4 |
| `wf_in_progress` | decimal | 35,953 | 40,843 |
| `wfe_in_progress` | integer | 0 | 20 |
| `wf_reopened` | decimal | 88,790 | 1,440 |
| `wfe_reopened` | integer | 0 | 6 |
| `wf_to_do` | decimal | 90,124 | 781 |
| `wfe_to_do` | integer | 0 | 6 |
| `wf_validation` | decimal | 87,514 | 3,395 |
| `wfe_validation` | integer | 0 | 9 |
| `wf_resolved_under_monitoring` | decimal | 88,949 | 2,002 |
| `wfe_resolved_under_monitoring` | integer | 0 | 4 |
| `wf_closed` | decimal | 89,314 | 1,423 |
| `wfe_closed` | integer | 0 | 7 |
| `wf_waiting` | decimal | 68,298 | 22,218 |
| `wfe_waiting` | integer | 0 | 15 |
| `wf_cancelled` | decimal | 90,802 | 132 |
| `wfe_cancelled` | integer | 0 | 3 |
| `wf_under_review` | decimal | 89,090 | 1,600 |
| `wfe_under_review` | integer | 0 | 4 |
| `wf_approved` | decimal | 89,162 | 1,701 |
| `wfe_approved` | integer | 0 | 6 |
| `wf_pending_deployment` | decimal | 89,439 | 1,518 |
| `wfe_pending_deployment` | integer | 0 | 6 |
| `turn` | integer | 0 | 15 |
| `wf_total_time` | decimal | 0 | 80,682 |
| `processing_steps` | integer | 0 | 42 |

## issues_change_history.csv

- Rows: 257,508; columns: 6; exact duplicate rows: 0
- Primary/candidate key: `id`
- Foreign key candidates: `issueid` → issues.id (0 orphans); `value` = assignee ID when `field`=assignee
- Date range `created`: 2015-08-12 to 2023-03-14

| Column | Type | Null | Unique |
|---|---|---|---|
| `id` | integer | 0 | 257,508 |
| `issueid` | integer | 0 | 66,650 |
| `field` | text | 0 | 2 |
| `value` | text | 1,840 | 492 |
| `created` | datetime | 0 | 255,685 |
| `change_group_id` | integer | 0 | 257,502 |

## sample_utterances.csv

- Rows: 30,104; columns: 9; exact duplicate rows: 0
- Primary/candidate key: `(id, utr_seq)`; `id` is the comment ID
- Foreign key candidates: `issueid` → issues.id (360 issues); `author` → user ID (3 authors match no reporter or assignee)
- Date range `created`: 2022-01-02 to 2023-03-07

| Column | Type | Null | Unique |
|---|---|---|---|
| `issueid` | integer | 0 | 360 |
| `id` | integer | 0 | 7,286 |
| `comment_seq` | integer | 0 | 196 |
| `utr_seq` | integer | 0 | 134 |
| `author` | text | 0 | 265 |
| `created` | datetime | 0 | 7,272 |
| `is_private` | integer | 0 | 2 |
| `actionbody` | text | 23 | 8,365 |
| `author_role` | text | 0 | 3 |

## holidays_by_country.csv

- Rows: 4,479; columns: 2; exact duplicate rows: 0
- Primary/candidate key: `(country, date)`
- Foreign key candidates: `country` → first 3 characters of external `issue_proj` (C00–C17)
- Date range `date`: 2007-01-01 to 2023-12-31

| Column | Type | Null | Unique |
|---|---|---|---|
| `country` | text | 0 | 18 |
| `date` | datetime | 0 | 1,742 |

## issues_snapshot_sample.xlsx

- Rows: 747; columns: 19; exact duplicate rows: 0
- Primary/candidate key: `(id, turn_no)` after forward-filling `id`
- Foreign key candidates: `(id, turn_no)` → snapshot `(id, turn)`, 747/747 matched
- Date range `started`: 2022-01-02 to 2023-01-19
- Date range `ended`: 2022-01-05 to 2023-03-09

| Column | Type | Null | Unique |
|---|---|---|---|
| `id` | integer | 387 | 360 |
| `no` | integer | 387 | 301 |
| `project` | text | 387 | 119 |
| `reporter` | text | 387 | 143 |
| `type` | text | 387 | 3 |
| `priority` | text | 387 | 5 |
| `contributors` | integer | 387 | 6 |
| `turn_no` | integer | 0 | 7 |
| `assignee` | text | 19 | 103 |
| `started` | datetime | 0 | 747 |
| `ended` | datetime | 0 | 747 |
| `spent hours` | decimal | 0 | 558 |
| `steps` | integer | 0 | 18 |
| `comments count` | integer | 0 | 65 |
| `valid` | boolean | 0 | 1 |
| `Q1` | integer | 0 | 6 |
| `Q2` | integer | 0 | 6 |
| `Q3` | integer | 0 | 6 |
| `Notes` | text | 255 | 177 |

## Known data issues

- `FEATURES.md` says issues start in January 2016, but `issue_created` starts in April 2007.
- `issue_priority` is `unknown` for 33,965 of 66,691 issues (all of 2007–2014).
- `issue_assignee` is null for 31,047 issues.
- There is no IT service category, department, team or SLA field. `issue_type` is a work-item type and includes Vacation, Epic, Story, Retrospective and Sprint Summary.
- 349 of the 472 assignee IDs also appear as reporter IDs. There are 1,237 distinct reporter or assignee IDs.
- 61 `(issue_proj, issue_num)` pairs repeat, so that pair is not a key.
- 41 issues have no change history; 85 history rows repeat on `(issueid, field, value, created)`; 1,840 assignee changes have a null value.
- Negative durations in `issues.csv`: `wf_done` 47, `wf_to_do` 5, `wf_in_progress` 2, `wf_under_review` 1.
- The Excel sample leaves issue-level columns blank on 387 rows (turns after the first). Its assignee differs from the snapshot on 2 rows, not counting 19 where both are null.
- 23 utterances have no text.
- `db.png` shows the original helpdesk database (e.g. `hdissue`, `component`), not the schema of these CSVs.

## File relationships

```
issues.id  1 ── *  issues_snapshot.id
issues.id  1 ── *  issues_change_history.issueid
issues.id  1 ── *  sample_utterances.issueid        (360 issues only)
issues_snapshot.(id,turn)  1 ── 0..1  sample.(id,turn_no)
issues.issue_proj[0:3]  * ── *  holidays.country    (external projects only)
```
