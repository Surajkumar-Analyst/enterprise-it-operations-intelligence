/*
BRONZE RAW TABLES - EnterpriseITOperationsDB

Purpose:
  - Preserve the source CSV headers and column order.
  - All source columns are NVARCHAR(MAX) so Bronze does not import type conversions or alter source values during ingestion.
  - Load metadata is stored separately in audit.BronzeLoadLog.

IMPORTANT:
This script DROPS and recreates the 17 Bronze tables below.
Existing data in those tables will be deleted.
*/

USE EnterpriseITOperationsDB;
GO

IF SCHEMA_ID('bronze') IS NULL EXEC('CREATE SCHEMA bronze');

GO


IF OBJECT_ID('bronze.issues','U') IS NOT NULL DROP TABLE bronze.issues;
GO
CREATE TABLE bronze.issues
(
    id                            NVARCHAR(MAX) NULL,
    started                       NVARCHAR(MAX) NULL,
    ended                         NVARCHAR(MAX) NULL,
    issue_num                     NVARCHAR(MAX) NULL,
    issue_proj                    NVARCHAR(MAX) NULL,
    issue_reporter                NVARCHAR(MAX) NULL,
    issue_assignee                NVARCHAR(MAX) NULL,
    issue_contr_count             NVARCHAR(MAX) NULL,
    issue_type                    NVARCHAR(MAX) NULL,
    issue_priority                NVARCHAR(MAX) NULL,
    issue_created                 NVARCHAR(MAX) NULL,
    issue_resolution_date         NVARCHAR(MAX) NULL,
    issue_resolution              NVARCHAR(MAX) NULL,
    issue_status                  NVARCHAR(MAX) NULL,
    issue_comments_count          NVARCHAR(MAX) NULL,
    last_change_date              NVARCHAR(MAX) NULL,
    wf_in_review                  NVARCHAR(MAX) NULL,
    wfe_in_review                 NVARCHAR(MAX) NULL,
    wf_deployment                 NVARCHAR(MAX) NULL,
    wfe_deployment                NVARCHAR(MAX) NULL,
    wf_resolved                   NVARCHAR(MAX) NULL,
    wf_open                       NVARCHAR(MAX) NULL,
    wfe_open                      NVARCHAR(MAX) NULL,
    wf_monitoring                 NVARCHAR(MAX) NULL,
    wfe_monitoring                NVARCHAR(MAX) NULL,
    wf_done                       NVARCHAR(MAX) NULL,
    wfe_done                      NVARCHAR(MAX) NULL,
    wf_pending_customer_approval  NVARCHAR(MAX) NULL,
    wfe_pending_customer_approval NVARCHAR(MAX) NULL,
    wf_rejected                   NVARCHAR(MAX) NULL,
    wfe_rejected                  NVARCHAR(MAX) NULL,
    wf_testing_monitoring         NVARCHAR(MAX) NULL,
    wfe_testing_monitoring        NVARCHAR(MAX) NULL,
    wf_in_progress                NVARCHAR(MAX) NULL,
    wfe_in_progress               NVARCHAR(MAX) NULL,
    wf_reopened                   NVARCHAR(MAX) NULL,
    wfe_reopened                  NVARCHAR(MAX) NULL,
    wf_to_do                      NVARCHAR(MAX) NULL,
    wfe_to_do                     NVARCHAR(MAX) NULL,
    wf_validation                 NVARCHAR(MAX) NULL,
    wfe_validation                NVARCHAR(MAX) NULL,
    wf_resolved_under_monitoring  NVARCHAR(MAX) NULL,
    wfe_resolved_under_monitoring NVARCHAR(MAX) NULL,
    wf_closed                     NVARCHAR(MAX) NULL,
    wfe_closed                    NVARCHAR(MAX) NULL,
    wf_waiting                    NVARCHAR(MAX) NULL,
    wfe_waiting                   NVARCHAR(MAX) NULL,
    wf_cancelled                  NVARCHAR(MAX) NULL,
    wfe_cancelled                 NVARCHAR(MAX) NULL,
    wf_under_review               NVARCHAR(MAX) NULL,
    wfe_under_review              NVARCHAR(MAX) NULL,
    wf_approved                   NVARCHAR(MAX) NULL,
    wfe_approved                  NVARCHAR(MAX) NULL,
    wf_pending_deployment         NVARCHAR(MAX) NULL,
    wfe_pending_deployment        NVARCHAR(MAX) NULL,
    wf_total_time                 NVARCHAR(MAX) NULL,
    processing_steps              NVARCHAR(MAX) NULL
);
GO

IF OBJECT_ID('bronze.issues_snapshot','U') IS NOT NULL DROP TABLE bronze.issues_snapshot;
GO
CREATE TABLE bronze.issues_snapshot
(
    idx                           NVARCHAR(MAX) NULL,
    id                            NVARCHAR(MAX) NULL,
    started                       NVARCHAR(MAX) NULL,
    ended                         NVARCHAR(MAX) NULL,
    issue_num                     NVARCHAR(MAX) NULL,
    issue_proj                    NVARCHAR(MAX) NULL,
    issue_reporter                NVARCHAR(MAX) NULL,
    issue_assignee                NVARCHAR(MAX) NULL,
    issue_contr_count             NVARCHAR(MAX) NULL,
    issue_type                    NVARCHAR(MAX) NULL,
    issue_priority                NVARCHAR(MAX) NULL,
    issue_created                 NVARCHAR(MAX) NULL,
    issue_resolution_date         NVARCHAR(MAX) NULL,
    issue_resolution              NVARCHAR(MAX) NULL,
    issue_status                  NVARCHAR(MAX) NULL,
    issue_comments_count          NVARCHAR(MAX) NULL,
    last_change_date              NVARCHAR(MAX) NULL,
    wf_in_review                  NVARCHAR(MAX) NULL,
    wfe_in_review                 NVARCHAR(MAX) NULL,
    wf_deployment                 NVARCHAR(MAX) NULL,
    wfe_deployment                NVARCHAR(MAX) NULL,
    wf_resolved                   NVARCHAR(MAX) NULL,
    wfe_resolved                  NVARCHAR(MAX) NULL,
    wf_open                       NVARCHAR(MAX) NULL,
    wfe_open                      NVARCHAR(MAX) NULL,
    wf_monitoring                 NVARCHAR(MAX) NULL,
    wfe_monitoring                NVARCHAR(MAX) NULL,
    wf_done                       NVARCHAR(MAX) NULL,
    wfe_done                      NVARCHAR(MAX) NULL,
    wf_pending_customer_approval  NVARCHAR(MAX) NULL,
    wfe_pending_customer_approval NVARCHAR(MAX) NULL,
    wf_rejected                   NVARCHAR(MAX) NULL,
    wfe_rejected                  NVARCHAR(MAX) NULL,
    wf_testing_monitoring         NVARCHAR(MAX) NULL,
    wfe_testing_monitoring        NVARCHAR(MAX) NULL,
    wf_in_progress                NVARCHAR(MAX) NULL,
    wfe_in_progress               NVARCHAR(MAX) NULL,
    wf_reopened                   NVARCHAR(MAX) NULL,
    wfe_reopened                  NVARCHAR(MAX) NULL,
    wf_to_do                      NVARCHAR(MAX) NULL,
    wfe_to_do                     NVARCHAR(MAX) NULL,
    wf_validation                 NVARCHAR(MAX) NULL,
    wfe_validation                NVARCHAR(MAX) NULL,
    wf_resolved_under_monitoring  NVARCHAR(MAX) NULL,
    wfe_resolved_under_monitoring NVARCHAR(MAX) NULL,
    wf_closed                     NVARCHAR(MAX) NULL,
    wfe_closed                    NVARCHAR(MAX) NULL,
    wf_waiting                    NVARCHAR(MAX) NULL,
    wfe_waiting                   NVARCHAR(MAX) NULL,
    wf_cancelled                  NVARCHAR(MAX) NULL,
    wfe_cancelled                 NVARCHAR(MAX) NULL,
    wf_under_review               NVARCHAR(MAX) NULL,
    wfe_under_review              NVARCHAR(MAX) NULL,
    wf_approved                   NVARCHAR(MAX) NULL,
    wfe_approved                  NVARCHAR(MAX) NULL,
    wf_pending_deployment         NVARCHAR(MAX) NULL,
    wfe_pending_deployment        NVARCHAR(MAX) NULL,
    turn                          NVARCHAR(MAX) NULL,
    wf_total_time                 NVARCHAR(MAX) NULL,
    processing_steps              NVARCHAR(MAX) NULL
);
GO

IF OBJECT_ID('bronze.issues_change_history','U') IS NOT NULL DROP TABLE bronze.issues_change_history;
GO
CREATE TABLE bronze.issues_change_history
(
    id              NVARCHAR(MAX) NULL,
    issueid         NVARCHAR(MAX) NULL,
    field           NVARCHAR(MAX) NULL,
    value           NVARCHAR(MAX) NULL,
    created         NVARCHAR(MAX) NULL,
    change_group_id NVARCHAR(MAX) NULL
);
GO

IF OBJECT_ID('bronze.sample_utterances','U') IS NOT NULL DROP TABLE bronze.sample_utterances;
GO
CREATE TABLE bronze.sample_utterances
(
    issueid       NVARCHAR(MAX) NULL,
    id            NVARCHAR(MAX) NULL,
    comment_seq   NVARCHAR(MAX) NULL,
    utr_seq       NVARCHAR(MAX) NULL,
    author        NVARCHAR(MAX) NULL,
    created       NVARCHAR(MAX) NULL,
    is_private    NVARCHAR(MAX) NULL,
    actionbody    NVARCHAR(MAX) NULL,
    author_role   NVARCHAR(MAX) NULL
);
GO

IF OBJECT_ID('bronze.holidays_by_country','U') IS NOT NULL DROP TABLE bronze.holidays_by_country;
GO
CREATE TABLE bronze.holidays_by_country
(
    country NVARCHAR(MAX) NULL,
    date    NVARCHAR(MAX) NULL
);
GO

IF OBJECT_ID('bronze.agents','U') IS NOT NULL DROP TABLE bronze.agents;
GO
CREATE TABLE bronze.agents
(
    AgentID                       NVARCHAR(MAX) NULL,
    EmployeeID                    NVARCHAR(MAX) NULL,
    SourceAssigneeID              NVARCHAR(MAX) NULL,
    SyntheticAgentName            NVARCHAR(MAX) NULL,
    SyntheticSupportTeamID        NVARCHAR(MAX) NULL,
    SyntheticSupportLevel         NVARCHAR(MAX) NULL,
    SyntheticSpecialization       NVARCHAR(MAX) NULL,
    SyntheticJoiningDate          NVARCHAR(MAX) NULL,
    SyntheticEmploymentStatus     NVARCHAR(MAX) NULL,
    SyntheticManagerAgentID       NVARCHAR(MAX) NULL,
    AccountType                   NVARCHAR(MAX) NULL,
    IncludeInProductivityRanking  NVARCHAR(MAX) NULL,
    IsSynthetic                   NVARCHAR(MAX) NULL
);
GO

IF OBJECT_ID('bronze.assignee_agent_mapping','U') IS NOT NULL DROP TABLE bronze.assignee_agent_mapping;
GO
CREATE TABLE bronze.assignee_agent_mapping
(
    OriginalSourceAssigneeID NVARCHAR(MAX) NULL,
    AgentID                  NVARCHAR(MAX) NULL,
    EmployeeID               NVARCHAR(MAX) NULL,
    MappingType              NVARCHAR(MAX) NULL,
    IsSynthetic              NVARCHAR(MAX) NULL,
    MappingNotes             NVARCHAR(MAX) NULL
);
GO

IF OBJECT_ID('bronze.business_calendar','U') IS NOT NULL DROP TABLE bronze.business_calendar;
GO
CREATE TABLE bronze.business_calendar
(
    DayOfWeek          NVARCHAR(MAX) NULL,
    IsWorkingDay       NVARCHAR(MAX) NULL,
    StartTime          NVARCHAR(MAX) NULL,
    EndTime            NVARCHAR(MAX) NULL,
    TimeZoneAssumption NVARCHAR(MAX) NULL,
    IsSynthetic        NVARCHAR(MAX) NULL
);
GO

IF OBJECT_ID('bronze.category_mapping','U') IS NOT NULL DROP TABLE bronze.category_mapping;
GO
CREATE TABLE bronze.category_mapping
(
    OriginalCategory   NVARCHAR(MAX) NULL,
    CategoryID         NVARCHAR(MAX) NULL,
    MappingMethod      NVARCHAR(MAX) NULL,
    MappingConfidence  NVARCHAR(MAX) NULL,
    MappingNotes       NVARCHAR(MAX) NULL
);
GO

IF OBJECT_ID('bronze.departments','U') IS NOT NULL DROP TABLE bronze.departments;
GO
CREATE TABLE bronze.departments
(
    DepartmentID             NVARCHAR(MAX) NULL,
    SyntheticDepartmentName  NVARCHAR(MAX) NULL,
    DepartmentCode           NVARCHAR(MAX) NULL,
    DepartmentDescription    NVARCHAR(MAX) NULL,
    SyntheticHeadEmployeeID  NVARCHAR(MAX) NULL,
    LocationID               NVARCHAR(MAX) NULL,
    IsActive                 NVARCHAR(MAX) NULL,
    IsSynthetic              NVARCHAR(MAX) NULL
);
GO

IF OBJECT_ID('bronze.employees','U') IS NOT NULL DROP TABLE bronze.employees;
GO
CREATE TABLE bronze.employees
(
    EmployeeID                 NVARCHAR(MAX) NULL,
    EmployeeCode               NVARCHAR(MAX) NULL,
    SyntheticEmployeeName      NVARCHAR(MAX) NULL,
    SyntheticDepartmentID      NVARCHAR(MAX) NULL,
    SyntheticJobTitle          NVARCHAR(MAX) NULL,
    SyntheticLocationID        NVARCHAR(MAX) NULL,
    SyntheticEmploymentType    NVARCHAR(MAX) NULL,
    SyntheticEmploymentStatus  NVARCHAR(MAX) NULL,
    SyntheticJoiningDate       NVARCHAR(MAX) NULL,
    SyntheticManagerEmployeeID NVARCHAR(MAX) NULL,
    AccountType                NVARCHAR(MAX) NULL,
    IsSynthetic                NVARCHAR(MAX) NULL
);
GO

IF OBJECT_ID('bronze.locations','U') IS NOT NULL DROP TABLE bronze.locations;
GO
CREATE TABLE bronze.locations
(
    LocationID    NVARCHAR(MAX) NULL,
    LocationName  NVARCHAR(MAX) NULL,
    City          NVARCHAR(MAX) NULL,
    State         NVARCHAR(MAX) NULL,
    Country       NVARCHAR(MAX) NULL,
    TimeZone      NVARCHAR(MAX) NULL,
    IsActive      NVARCHAR(MAX) NULL,
    IsSynthetic   NVARCHAR(MAX) NULL
);
GO

IF OBJECT_ID('bronze.reporter_employee_mapping','U') IS NOT NULL DROP TABLE bronze.reporter_employee_mapping;
GO
CREATE TABLE bronze.reporter_employee_mapping
(
    OriginalSourceReporterID NVARCHAR(MAX) NULL,
    EmployeeID               NVARCHAR(MAX) NULL,
    MappingType              NVARCHAR(MAX) NULL,
    IsSynthetic              NVARCHAR(MAX) NULL,
    MappingNotes             NVARCHAR(MAX) NULL
);
GO

IF OBJECT_ID('bronze.service_categories','U') IS NOT NULL DROP TABLE bronze.service_categories;
GO
CREATE TABLE bronze.service_categories
(
    CategoryID         NVARCHAR(MAX) NULL,
    CategoryName       NVARCHAR(MAX) NULL,
    WorkClass          NVARCHAR(MAX) NULL,
    ITServiceDomain    NVARCHAR(MAX) NULL,
    IsSLAEligibleType  NVARCHAR(MAX) NULL,
    IsSynthetic        NVARCHAR(MAX) NULL
);
GO

IF OBJECT_ID('bronze.sla_rules','U') IS NOT NULL DROP TABLE bronze.sla_rules;
GO
CREATE TABLE bronze.sla_rules
(
    SLAID                  NVARCHAR(MAX) NULL,
    SLAPolicyName          NVARCHAR(MAX) NULL,
    Priority               NVARCHAR(MAX) NULL,
    IssueCategory          NVARCHAR(MAX) NULL,
    ResponseTargetMinutes NVARCHAR(MAX) NULL,
    ResolutionTargetMinutes NVARCHAR(MAX) NULL,
    BusinessHoursOnly      NVARCHAR(MAX) NULL,
    EscalationLevel        NVARCHAR(MAX) NULL,
    EffectiveFrom          NVARCHAR(MAX) NULL,
    EffectiveTo            NVARCHAR(MAX) NULL,
    IsActive               NVARCHAR(MAX) NULL,
    IsSynthetic            NVARCHAR(MAX) NULL
);
GO

IF OBJECT_ID('bronze.support_teams','U') IS NOT NULL DROP TABLE bronze.support_teams;
GO
CREATE TABLE bronze.support_teams
(
    SupportTeamID             NVARCHAR(MAX) NULL,
    SyntheticTeamName         NVARCHAR(MAX) NULL,
    SyntheticManagerAgentID   NVARCHAR(MAX) NULL,
    SupportLevel              NVARCHAR(MAX) NULL,
    TeamDescription           NVARCHAR(MAX) NULL,
    IsActive                  NVARCHAR(MAX) NULL,
    IsSynthetic               NVARCHAR(MAX) NULL
);
GO

IF OBJECT_ID('bronze.ticket_sla_mapping','U') IS NOT NULL DROP TABLE bronze.ticket_sla_mapping;
GO
CREATE TABLE bronze.ticket_sla_mapping
(
    SourceTicketID                    NVARCHAR(MAX) NULL,
    SLAID                              NVARCHAR(MAX) NULL,
    EligibilityStatus                  NVARCHAR(MAX) NULL,
    ExclusionReason                    NVARCHAR(MAX) NULL,
    AssignmentReason                   NVARCHAR(MAX) NULL,
    MappingMethod                      NVARCHAR(MAX) NULL,
    IsSynthetic                        NVARCHAR(MAX) NULL,
    ClockMethod                        NVARCHAR(MAX) NULL,
    PauseValidation                    NVARCHAR(MAX) NULL,
    ElapsedBusinessMinutes             NVARCHAR(MAX) NULL,
    PausedBusinessMinutes              NVARCHAR(MAX) NULL,
    NetBusinessMinutes                 NVARCHAR(MAX) NULL,
    ResolutionSLAStatus                NVARCHAR(MAX) NULL,
    ExperimentalOpenStateBusinessMinutes NVARCHAR(MAX) NULL
);
GO



