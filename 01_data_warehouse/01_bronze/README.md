# Bronze Layer — Raw Data Ingestion

## Purpose
The Bronze Layer is the initial storage layer of the Enterprise IT Operations Intelligence Platform. It preserves source data in its original form before cleaning, standardization, or business transformations.

## Responsibilities
- Create the SQL Server database and required schemas.
- Create raw staging tables for original and supplementary datasets.
- Load CSV files using SQL Server bulk ingestion.
- Maintain ingestion metadata and load tracking.
- Validate source row counts, candidate keys, and initial data integrity.

## Data Sources
- Original Help Desk Tickets dataset.
- Supplementary synthetic organizational datasets.

## Design Principles
- Preserve source values.
- Avoid destructive transformations.
- Maintain traceability to source files.
- Record ingestion failures.
- Make ingestion repeatable and auditable.

## Expected Output
Raw source tables stored in the `bronze` schema, ready for Silver-layer processing.
