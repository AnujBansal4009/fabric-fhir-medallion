-- =============================================================
-- Gold layer views for wh_fhir_gold
-- =============================================================

CREATE SCHEMA gold;

-- Patient dimension: current version of each patient
CREATE VIEW gold.dim_patient AS
SELECT patient_id,
       CONCAT_WS(' ', given_name, family_name) AS patient_name,
       gender,
       birth_date,
       DATEDIFF(year, birth_date, CAST(GETDATE() AS date)) AS age_years,
       CASE WHEN birth_date IS NULL THEN 'Unknown'
            WHEN DATEDIFF(year, birth_date, GETDATE()) < 18 THEN '0-17'
            WHEN DATEDIFF(year, birth_date, GETDATE()) < 40 THEN '18-39'
            WHEN DATEDIFF(year, birth_date, GETDATE()) < 65 THEN '40-64'
            ELSE '65+' END AS age_band,
       city, country, is_active,
       effective_from AS valid_since
FROM lh_fhir.silver.patient
WHERE is_current = 1;

-- Encounter facts: current version of each encounter
CREATE VIEW gold.fact_encounter AS
SELECT encounter_id, patient_id, status, class_code, type_display,
       period_start, period_end,
       CAST(period_start AS date) AS encounter_date,
       DATEDIFF(minute, period_start, period_end) AS duration_minutes
FROM lh_fhir.silver.encounter
WHERE is_current = 1;

-- Observation facts: current version of each observation
CREATE VIEW gold.fact_observation AS
SELECT observation_id, patient_id, encounter_id, status,
       code, code_display, value_num, value_unit,
       effective_at, CAST(effective_at AS date) AS observation_date
FROM lh_fhir.silver.observation
WHERE is_current = 1;

-- Condition facts: current version of each condition
CREATE VIEW gold.fact_condition AS
SELECT condition_id, patient_id, encounter_id, clinical_status,
       code, code_display, onset_at, CAST(onset_at AS date) AS onset_date
FROM lh_fhir.silver.condition
WHERE is_current = 1;

-- One row per patient with activity counts
CREATE VIEW gold.vw_patient_summary AS
SELECT p.patient_id, p.patient_name, p.gender, p.age_band, p.city,
       (SELECT COUNT(*) FROM gold.fact_encounter e   WHERE e.patient_id = p.patient_id) AS encounters,
       (SELECT COUNT(*) FROM gold.fact_observation o WHERE o.patient_id = p.patient_id) AS observations,
       (SELECT COUNT(*) FROM gold.fact_condition c   WHERE c.patient_id = p.patient_id) AS conditions
FROM gold.dim_patient p;

-- All patient versions (SCD Type 2 history), for audit and demo
CREATE VIEW gold.vw_patient_history AS
SELECT patient_id, gender, city, country, fhir_version_id,
       effective_from, effective_to, is_current, run_id
FROM lh_fhir.silver.patient;
