{% set job_titles = dbt_utils.get_column_values(table=ref('stg_job_postings'), column='search_term') %}

{% for title in job_titles %}
SELECT '{{ title }}' AS job_title
{% if not loop.last %}UNION ALL{% endif %}
{% endfor %}