WITH source as (
    SELECT * 
    FROM {{source('jobs_raw','raw_job_postings')}}
    WHERE error IS NOT TRUE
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
        job_schedule_type,
        job_work_from_home,
        FROM_JSON(job_detected_extensions_raw,'map<string, string>') AS extensions_map,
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