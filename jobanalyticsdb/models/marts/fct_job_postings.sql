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
QUALIFY ROW_NUMBER() OVER(
    PARTITION BY job_id
    ORDER BY search_date DESC
)=1