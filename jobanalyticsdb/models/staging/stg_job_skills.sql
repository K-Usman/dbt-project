WITH source AS(
    SELECT * 
    FROM {{source('jobs_raw','raw_job_skills')}}
),
cleaned AS(
    SELECT 
        job_id,
        skill_id,
        TRIM(skill_keyword) as skill_keyword
    FROM source
)

SELECT * FROM cleaned