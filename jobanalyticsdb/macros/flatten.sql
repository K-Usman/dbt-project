{% macro flatten(column) -%}
FROM_JSON({{ column }}, 'map<string, string>')
{%- endmacro %}



{% macro slugify(text) -%}
{{ text | lower | replace(' ', '_') }}
{%- endmacro %}