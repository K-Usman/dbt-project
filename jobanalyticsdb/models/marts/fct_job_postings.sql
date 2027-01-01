
{{
    config(
        materialized='incremental',
        incremental_strategy='merge',
        unique_key='job_id'
)}}

WITH job_postings AS (
    SELECT * FROM {{ ref('stg_job_postings') }}
)

SELECT
    job_id,
    job_title,
    search_term,
    company_name,
    job_location,
    source_platform,
    schedule_type,
    search_date,
    salary_min,
    salary_max,
    salary_period,
    salary_currency,
    health_insurance,
    dental_coverage,
    paid_time_off,
    qualifications
FROM job_postings
-- the following snippet filters only those rows that are 
-- new using search date. it restricts the incoming query 
-- to rows whose search_date is strictly newer than the highest 
-- search_date already stored in the target table.
{% if is_incremental() %}
WHERE search_date > (SELECT Max(search_date) FROM {{this}} )
{% endif %}
QUALIFY ROW_NUMBER() OVER(
    PARTITION BY job_id
    ORDER BY search_date DESC
)=1