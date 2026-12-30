WITH source as (
    SELECT * 
    FROM {{source('jobs_raw','raw_job_postings')}}
    WHERE error IS NOT TRUE
    AND job_id IS NOT NULL
),
extension_flat as(
    SELECT
        job_id,
        job_title,
        company_name,
        job_location,
        job_via,
        job_posted_at,
        job_salary,
        -- lower bound: the number before the en-dash, times its K or M suffix
        {{parse_salary('min')}} AS salary_min,
        -- upper bound: the same parse on the LAST segment, so a single value is its own range
        {{parse_salary('max')}} AS salary_max,
        -- pay period, read off the end of the text: 'a year', 'an hour'
        NULLIF(REGEXP_EXTRACT(job_salary, 'an? (year|hour|month|day|week)$', 1), '') AS salary_period,
        -- currency marker; a salaried row with no marker is stamped USD on purpose
        CASE
            WHEN job_salary IS NOT NULL
            THEN COALESCE(NULLIF(TRIM(REGEXP_EXTRACT(job_salary, '^([^0-9]+)', 1)), ''), 'USD')
        END AS salary_currency,
        job_schedule_type,
        job_work_from_home,
        {{flatten('job_detected_extensions_raw')}} AS extensions_map,
        search_time,
        search_date,
        search_term,
        search_location 
    FROM source
),
cleaned AS (
    SELECT 
        job_id,
        job_title,
        TRIM(company_name) as company_name,
        job_location,
        REGEXP_REPLACE(job_via,'^via','') as source_platform,
        job_posted_at,
        job_salary,
        salary_min,
        salary_max,
        salary_period,
        salary_currency,
        job_schedule_type,
        job_work_from_home,
        extensions_map['dental_coverage'] AS dental_coverage,
        extensions_map['health_insurance'] as health_insurance,
        extensions_map['paid_time_off'] as paid_time_off,
        extensions_map['posted_at'] as posted_at,
        extensions_map['qualifications'] as qualifications,
        extensions_map['schedule_type'] as schedule_type,
        search_time as searched_at,
        search_date,
        search_term,
        search_location
    FROM extension_flat
)

SELECT * from cleaned