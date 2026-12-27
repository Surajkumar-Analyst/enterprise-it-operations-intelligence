/*
=====================================================
DDL Script: Create Bronze Tables
=====================================================

Script Purpose:
    This script creates tables in the 'bronze' schema, dropping existing
    tables if they already exist.
    Run this script to redefine the DDL structure of the 'bronze' schema.

Warning:
    Running this script will permanently delete existing data in the
    Bronze tables before recreating them.
=====================================================
*/

USE EnterpriseITOperationsDB;
GO

IF OBJECT_ID('bronze.issues', 'U') IS NOT NULL
    DROP TABLE bronze.issues;
GO

CREATE TABLE bronze.issues
(
    issue_id                    INT,
    issue_num                   INT,
    issue_proj                  NVARCHAR(50),

    issue_reporter              NVARCHAR(50),
    issue_assignee              NVARCHAR(50),

    issue_type                  NVARCHAR(50),
    issue_priority              NVARCHAR(50),
    issue_status                NVARCHAR(50),
    issue_resolution            NVARCHAR(100),

    issue_created               DATETIMEOFFSET(0),
    issue_resolution_date       DATETIMEOFFSET(0),
    issue_last_change_date      DATETIMEOFFSET(0),

    issue_comments_count        INT,
    processing_steps            INT,

    LoadBatchID                 BIGINT,
    SourceFileName              NVARCHAR(255),
    IngestedAt                  DATETIME2 DEFAULT GETDATE()
);
GO

IF OBJECT_ID('bronze.holidays_by_country', 'U') IS NOT NULL
    DROP TABLE bronze.holidays_by_country;
GO

CREATE TABLE bronze.holidays_by_country
(
    country             NVARCHAR(50),
    holiday_date        DATE,

    LoadBatchID         BIGINT,
    SourceFileName      NVARCHAR(255),
    IngestedAt          DATETIME2 DEFAULT GETDATE()
);
GO

IF OBJECT_ID('bronze.issue_change_history', 'U') IS NOT NULL
    DROP TABLE bronze.issue_change_history;
GO

CREATE TABLE bronze.issue_change_history(
    id              INT,
    issue_id        INT,
    change_group_id INT,

    create_date     DATETIMEOFFSET(0),

    field           NVARCHAR(50),
    issue_values    NVARCHAR(50),
);
GO

IF OBJECT_ID('bronze.issues_snapshot', 'U') IS NOT NULL
    DROP TABLE bronze.issues_snapshot;
GO

CREATE TABLE bronze.issues_snapshot
(
    idx                         BIGINT,
    issue_id                    INT,
    turn                        INT,

    issue_num                   INT,
    issue_proj                  NVARCHAR(50),
    issue_reporter              NVARCHAR(50),
    issue_assignee              NVARCHAR(50),

    issue_type                  NVARCHAR(50),
    issue_priority              NVARCHAR(50),
    issue_status                NVARCHAR(50),
    issue_resolution            NVARCHAR(100),

    issue_created               DATETIMEOFFSET(0),
    issue_resolution_date       DATETIMEOFFSET(0),
    last_change_date            DATETIMEOFFSET(0),

    issue_comments_count        INT,
    processing_steps            INT,

    LoadBatchID                 BIGINT,
    SourceFileName              NVARCHAR(255),
    IngestedAt                  DATETIME2 DEFAULT GETDATE()
);
GO


IF OBJECT_ID('bronze.sample_utterances', 'U') IS NOT NULL
    DROP TABLE bronze.sample_utterances;
GO

CREATE TABLE bronze.sample_utterances(
    issue_id            BIGINT,
    id                  INT,
    comment_seq         INT,
    utr_seq             INT,
    is_private          INT,

    create_date         DATETIMEOFFSET(0),

    author              NVARCHAR(50),
    actionbody          NVARCHAR(50),
    author_role         NVARCHAR(50)
)


IF OBJECT_ID('bronze.agents', 'U') IS NOT NULL
    DROP TABLE bronze.agents;
GO

CREATE TABLE bronze.agents
(
    AgentID                             NVARCHAR(50),
    EmployeeID                          NVARCHAR(50),
    SourceAssigneeID                    NVARCHAR(100),
    SyntheticAgentName                  NVARCHAR(150),
    SyntheticSupportTeamID              NVARCHAR(50),
    SyntheticSupportLevel               NVARCHAR(50),
    SyntheticSpecialization             NVARCHAR(100),
    SyntheticJoiningDate                DATE,
    SyntheticEmploymentStatus           NVARCHAR(50),
    SyntheticManagerAgentID             NVARCHAR(50),
    AccountType                         NVARCHAR(50),
    IncludeInProductivityRanking        BIT,
    IsSynthetic                         BIT,

    LoadBatchID                         BIGINT,
    SourceFileName                      NVARCHAR(255),
    IngestedAt                          DATETIME2 DEFAULT GETDATE()
);
GO

IF OBJECT_ID('bronze.assignee_agent_mapping', 'U') IS NOT NULL
    DROP TABLE bronze.assignee_agent_mapping;
GO

CREATE TABLE bronze.assignee_agent_mapping
(
    OriginalSourceAssigneeID        NVARCHAR(100),
    AgentID                         NVARCHAR(50),
    EmployeeID                      NVARCHAR(50),
    MappingType                     NVARCHAR(50),
    IsSynthetic                     BIT,
    MappingNotes                    NVARCHAR(MAX),

    LoadBatchID                     BIGINT,
    SourceFileName                  NVARCHAR(255),
    IngestedAt                      DATETIME2 DEFAULT GETDATE()
);
GO

IF OBJECT_ID('bronze.business_calendar', 'U') IS NOT NULL
    DROP TABLE bronze.business_calendar;
GO

CREATE TABLE bronze.business_calendar
(
    DayOfWeek               NVARCHAR(20),
    IsWorkingDay            BIT,
    StartTime               TIME(0),
    EndTime                 TIME(0),
    TimeZoneAssumption      NVARCHAR(100),
    IsSynthetic             BIT,

    LoadBatchID             BIGINT,
    SourceFileName          NVARCHAR(255),
    IngestedAt              DATETIME2 DEFAULT GETDATE()
);
GO

IF OBJECT_ID('bronze.category_mapping', 'U') IS NOT NULL
    DROP TABLE bronze.category_mapping;
GO

CREATE TABLE bronze.category_mapping
(
    OriginalCategory        NVARCHAR(100),
    CategoryID              NVARCHAR(50),
    MappingMethod           NVARCHAR(100),
    MappingConfidence       DECIMAL(5,4),
    MappingNotes            NVARCHAR(MAX),

    LoadBatchID             BIGINT,
    SourceFileName          NVARCHAR(255),
    IngestedAt              DATETIME2 DEFAULT GETDATE()
);
GO


IF OBJECT_ID('bronze.departments', 'U') IS NOT NULL
    DROP TABLE bronze.departments;
GO

CREATE TABLE bronze.departments
(
    DepartmentID                    NVARCHAR(50),
    SyntheticDepartmentName         NVARCHAR(150),
    DepartmentCode                  NVARCHAR(50),
    DepartmentDescription           NVARCHAR(500),
    SyntheticHeadEmployeeID         NVARCHAR(50),
    LocationID                      NVARCHAR(50),
    IsActive                        BIT,
    IsSynthetic                     BIT,

    LoadBatchID                     BIGINT,
    SourceFileName                  NVARCHAR(255),
    IngestedAt                      DATETIME2 DEFAULT GETDATE()
);
GO


IF OBJECT_ID('bronze.employees', 'U') IS NOT NULL
    DROP TABLE bronze.employees;
GO

CREATE TABLE bronze.employees
(
    EmployeeID                      NVARCHAR(50),
    EmployeeCode                    NVARCHAR(50),
    SyntheticEmployeeName           NVARCHAR(150),
    SyntheticDepartmentID           NVARCHAR(50),
    SyntheticJobTitle               NVARCHAR(100),
    SyntheticLocationID             NVARCHAR(50),
    SyntheticEmploymentType         NVARCHAR(50),
    SyntheticEmploymentStatus       NVARCHAR(50),
    SyntheticJoiningDate            DATE,
    SyntheticManagerEmployeeID      NVARCHAR(50),
    AccountType                     NVARCHAR(50),
    IsSynthetic                     BIT,

    LoadBatchID                     BIGINT,
    SourceFileName                  NVARCHAR(255),
    IngestedAt                      DATETIME2 DEFAULT GETDATE()
);
GO


IF OBJECT_ID('bronze.locations', 'U') IS NOT NULL
    DROP TABLE bronze.locations;
GO

CREATE TABLE bronze.locations
(
    LocationID              NVARCHAR(50),
    LocationName            NVARCHAR(150),
    City                    NVARCHAR(100),
    State                   NVARCHAR(100),
    Country                 NVARCHAR(100),
    TimeZone                NVARCHAR(100),
    IsActive                BIT,
    IsSynthetic             BIT,

    LoadBatchID             BIGINT,
    SourceFileName          NVARCHAR(255),
    IngestedAt              DATETIME2 DEFAULT GETDATE()
);
GO


IF OBJECT_ID('bronze.reporter_employee_mapping', 'U') IS NOT NULL
    DROP TABLE bronze.reporter_employee_mapping;
GO

CREATE TABLE bronze.reporter_employee_mapping
(
    OriginalSourceReporterID        NVARCHAR(100),
    EmployeeID                      NVARCHAR(50),
    MappingType                     NVARCHAR(50),
    IsSynthetic                     BIT,
    MappingNotes                    NVARCHAR(MAX),

    LoadBatchID                     BIGINT,
    SourceFileName                  NVARCHAR(255),
    IngestedAt                      DATETIME2 DEFAULT GETDATE()
);
GO


IF OBJECT_ID('bronze.service_categories', 'U') IS NOT NULL
    DROP TABLE bronze.service_categories;
GO

CREATE TABLE bronze.service_categories
(
    CategoryID              NVARCHAR(50),
    CategoryName            NVARCHAR(100),
    WorkClass               NVARCHAR(100),
    ITServiceDomain         NVARCHAR(150),
    IsSLAEligibleType       BIT,
    IsSynthetic             BIT,

    LoadBatchID             BIGINT,
    SourceFileName          NVARCHAR(255),
    IngestedAt              DATETIME2 DEFAULT GETDATE()
);
GO


IF OBJECT_ID('bronze.sla_rules', 'U') IS NOT NULL
    DROP TABLE bronze.sla_rules;
GO

CREATE TABLE bronze.sla_rules
(
    SLAID                           NVARCHAR(50),
    SLAPolicyName                   NVARCHAR(150),
    Priority                        NVARCHAR(50),
    IssueCategory                   NVARCHAR(100),
    ResponseTargetMinutes           INT,
    ResolutionTargetMinutes         INT,
    BusinessHoursOnly               BIT,
    EscalationLevel                 NVARCHAR(50),
    EffectiveFrom                   DATE,
    EffectiveTo                     DATE,
    IsActive                        BIT,
    IsSynthetic                     BIT,

    LoadBatchID                     BIGINT,
    SourceFileName                  NVARCHAR(255),
    IngestedAt                      DATETIME2 DEFAULT GETDATE()
);
GO


IF OBJECT_ID('bronze.support_teams', 'U') IS NOT NULL
    DROP TABLE bronze.support_teams;
GO

CREATE TABLE bronze.support_teams
(
    SupportTeamID                   NVARCHAR(50),
    SyntheticTeamName               NVARCHAR(150),
    SyntheticManagerAgentID         NVARCHAR(50),
    SupportLevel                    NVARCHAR(50),
    TeamDescription                 NVARCHAR(500),
    IsActive                        BIT,
    IsSynthetic                     BIT,

    LoadBatchID                     BIGINT,
    SourceFileName                  NVARCHAR(255),
    IngestedAt                      DATETIME2 DEFAULT GETDATE()
);
GO


IF OBJECT_ID('bronze.ticket_sla_mapping', 'U') IS NOT NULL
    DROP TABLE bronze.ticket_sla_mapping;
GO

CREATE TABLE bronze.ticket_sla_mapping
(
    SourceTicketID                                  NVARCHAR(100),
    SLAID                                           NVARCHAR(50),
    EligibilityStatus                               NVARCHAR(50),
    ExclusionReason                                 NVARCHAR(255),
    AssignmentReason                                NVARCHAR(255),
    MappingMethod                                   NVARCHAR(100),
    IsSynthetic                                     BIT,
    ClockMethod                                     NVARCHAR(100),
    PauseValidation                                 NVARCHAR(100),
    ElapsedBusinessMinutes                          DECIMAL(18,2),
    PausedBusinessMinutes                           DECIMAL(18,2),
    NetBusinessMinutes                              DECIMAL(18,2),
    ResolutionSLAStatus                             NVARCHAR(50),
    ExperimentalOpenStateBusinessMinutes            DECIMAL(18,2),

    LoadBatchID                                     BIGINT,
    SourceFileName                                  NVARCHAR(255),
    IngestedAt                                      DATETIME2 DEFAULT GETDATE()
);
GO
