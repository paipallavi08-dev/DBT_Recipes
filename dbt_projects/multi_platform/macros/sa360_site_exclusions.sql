{%- macro sa360_site_exclusions(google_ads_table=None, microsoft_ads_table=None) -%}

    {%- set excluded_sites = [] -%}

    {%- if google_ads_table is not none and execute -%}
        {% set google_ads_count_query %}
            select count(1) as cnt from {{ google_ads_table }}
        {% endset %}
        {% set google_ads_count = run_query(google_ads_count_query).columns[0].values()[0] | int %}
        {% if google_ads_count > 0 %}
            {% do excluded_sites.append("'55fcffad0c7b56f4d70b9561fa2c1a4c'") %}
        {% endif %}
    {%- endif -%}

    {%- if microsoft_ads_table is not none and execute -%}
        {% set microsoft_ads_count_query %}
            select count(1) as cnt from {{ microsoft_ads_table }}
        {% endset %}
        {% set microsoft_ads_count = run_query(microsoft_ads_count_query).columns[0].values()[0] | int %}
        {% if microsoft_ads_count > 0 %}
            {% do excluded_sites.append("'6ef686b32faf3c870b16770ecf4de086'") %}
        {% endif %}
    {%- endif -%}

    {%- if excluded_sites %}
        -- site_id is a surrogate key generated using a hash of the site_name.
        -- GOOGLE_ADS = 55fcffad0c7b56f4d70b9561fa2c1a4c
        -- MICROSOFT = 6ef686b32faf3c870b16770ecf4de086
        AND site_id NOT IN ({{ excluded_sites | join(', ') }})
    {% endif -%}

{%- endmacro -%}
