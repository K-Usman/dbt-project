

WITH jobs AS(
    SELECT job_id FROM {{ref('fct_job_postings')}}
    {% if var('job_title',none) %}
    where search_term='{{ var("job_title") }}'
    {% endif %}
),
bridge AS(
    SELECT job_id,skill_id FROM {{ref('bridge_job_skills')}}
),
skills AS(
    SELECT * FROM {{ref('dim-skill')}}
)

SELECT display_name,category, COUNT(DISTINCT job_id) as demand_count
FROM skills
INNER JOIN bridge using (skill_id)
INNER JOIN jobs using (job_id)
GROUP BY display_name,category
ORDER BY demand_count DESC


