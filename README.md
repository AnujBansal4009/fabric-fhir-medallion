# FHIR API → Medallion Lakehouse on Microsoft Fabric

An end-to-end Microsoft Fabric project that extracts healthcare data from the public **HAPI FHIR R4 API** and processes it through a Medallion Lakehouse architecture, ending with a Power BI report.

### Architecture

```mermaid
flowchart LR
    API[HAPI FHIR API] -->|Incremental, Paginated| RAW[Raw JSON]
    RAW --> BRZ[Bronze]
    BRZ --> SLV[Silver - SCD Type 2]
    SLV --> GLD[Gold Views]
    GLD --> PBI[Power BI]
```

### Key Features

- **API Integration:** Extracts Patient, Encounter, Observation and Condition data.
- **Raw Layer:** Stores API responses as JSON with load date and run ID.
- **Bronze Layer:** Loads raw records into Delta tables with extraction metadata.
- **Silver Layer:** Cleans, flattens and deduplicates data.
- **SCD Type 2:** Maintains historical changes using row hashing and effective dates.
- **Gold Layer:** Creates SQL views following a star schema.
- **Incremental Loading:** Uses FHIR `_lastUpdated` and API pagination.
- **Metadata Tracking:** Logs API calls and pipeline execution details.

### Pipeline Orchestration

- Daily execution using `pl_E2E_fhir`.
- Processes resources sequentially: Patient → Encounter → Observation → Condition.
- Centralized configuration through a config notebook.
- Dynamic load date and run ID parameters.

### Results

- **Data Period:** 19–21 December 2026.
- **API Limit:** Up to 20 pages per resource per day.

### Repository Structure

```text
notebooks/   Configuration and ETL notebooks
pipeline/    Fabric pipeline definition
sql/         Gold layer SQL views
powerbi/     Power BI report and theme
docs/        Screenshots and project evidence
```

### Setup & Execution

1. Create a Microsoft Fabric workspace and Lakehouse with schemas enabled.
2. Import and configure the notebooks.
3. Create and execute the end-to-end pipeline.
4. Create a Warehouse and execute `sql/gold_views.sql`.
5. Build a semantic model using Gold views and connect the Power BI report.

### Notes & Limitations

- Supports JSON responses only; XML extraction is not implemented.
- Uses the public HAPI FHIR test server, so source data may contain inconsistencies.
- API extraction is limited to 20 pages per resource per day; configurable through `max_pages`.
- GitHub files were committed manually due to Fabric Git integration restrictions in the trial environment.
