{# -- {% set roles = ['data analyst','data engineer','data scientist'] -%}
-- {% for role in roles -%}
-- SELECT
--     search_term,
--     COUNT(*) AS postings
-- FROM {{ref('stg_job_postings')}}
-- WHERE search_term='{{role | title}}'
-- GROUP BY search_term
-- {{"UNION ALL" if not loop.last}}
-- {% endfor %}

-- {% set col={
--     "dental_coverage": true, 
--     "health_insurance": true, 
--     "paid_time_off": true, 
--     "posted_at": "10 hours ago", 
--     "qualifications": "No degree mentioned", 
--     "schedule_type": "Full-time"}
-- %}


SELECT
{% for key,value in source.job_detected_extensions_raw.items() -%}
    '{{value }}' as {{key}}{{',' if not loop.last}}
{% endfor %} #}


WITH source AS (
    SELECT  FROM_JSON(job_detected_extensions_raw,'map<string, string>') AS extensions_map
    FROM {{ ref('stg_job_postings') }}
)

SELECT
    extensions_map,
    extensions_map['dental_coverage'] AS dental_coverage_raw
FROM source






