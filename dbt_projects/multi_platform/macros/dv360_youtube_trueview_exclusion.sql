{% macro dv360_youtube_trueview_exclusion() %}

    {%- if var('include_google_dv360_youtube', true) -%}

       -- Exclude ads where crea
        AND creative_id <> 'Unknown'

 
    {%- endif -%}

{% endmacro %}
