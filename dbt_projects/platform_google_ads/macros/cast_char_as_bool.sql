{% macro cast_char_as_bool(field) %}
    
    {%- set sql -%}
        CASE
            WHEN {{field}} IN ('True','true') THEN true
            ELSE false
        END
    {%- endset -%}

    {{ return(sql) }}

{% endmacro %}
