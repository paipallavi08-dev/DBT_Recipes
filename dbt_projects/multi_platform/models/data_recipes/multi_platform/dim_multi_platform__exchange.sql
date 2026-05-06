{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}
{% set platforms = [
    'google_ads',
    'google_ads_youtube',
    'google_dv360',
    'google_sa360',
    'microsoft_ads'
] %}
{% set enabled_packages = get_enabled_packages(platforms) %}
{% set is_enabled = check_any_platform_enabled(platforms) %}

/*
google_ads_table and microsoft_ads_table variables are used in the sa360 cte
to avoid any compilation error while using ref() within a conditional block 
in sa360_site_exclusions macro
*/

{% if var('include_google_ads', false) %}
    {% set google_ads_table = ref('dim_google_ads__exchange') %}
{% else %}
    {% set google_ads_table = none %}
{% endif %}

{% if var('include_microsoft_ads', false) %}
    {% set microsoft_ads_table = ref('dim_microsoft_ads__exchange') %}
{% else %}
    {% set microsoft_ads_table = none %}
{% endif %}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "multi_platform"] + platforms,
        enabled = is_enabled
    )
}}

WITH

{% if var('include_google_ads', false) %}
    google_ads AS (

        SELECT

            -- Exchange
            exchange_id,
            exchange_name,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_google_ads__exchange") }}

    ),
{% endif %}

{% if var('include_google_ads_youtube', false) %}
    google_ads_youtube AS (

        SELECT

            -- Exchange
            exchange_id,
            exchange_name,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_google_ads_youtube__exchange") }}
        {% if var('include_google_ads', false) %}
        WHERE exchange_id NOT IN (
            SELECT exchange_id
            FROM {{ ref("dim_google_ads__exchange") }}
        )
        {% endif %}

    ),
{% endif %}

{% if var('include_google_dv360', false) %}
    google_dv360 AS (

        SELECT

            -- Exchange
            exchange_id,
            exchange_name,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_google_dv360__exchange") }}

    ),
{% endif %}

{% if var('include_google_sa360', false) %}
    google_sa360 AS (

        SELECT

            -- Exchange
            exchange_id,
            exchange_name,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_google_sa360__exchange") }}
        WHERE
            1 = 1
            {{- sa360_site_exclusions(google_ads_table=google_ads_table, microsoft_ads_table=microsoft_ads_table) }}

    ),
{% endif %}

{% if var('include_microsoft_ads', false) %}
    microsoft_ads AS (

        SELECT

            -- Exchange
            exchange_id,
            exchange_name,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_microsoft_ads__exchange") }}

    ),
{% endif %}

unioned AS (

    {{ union_ctes(ctes = enabled_packages) }}

),

default_record AS (
    SELECT
        exchange_id,
        exchange_name,
        insertion_timestamp
    FROM unioned
    UNION ALL
    SELECT
        'N/A' AS exchange_id,
        'N/A' AS exchange_name,
        CURRENT_TIMESTAMP() AS insertion_timestamp
),

dedup AS (
    SELECT
        * EXCEPT (insertion_timestamp),
        ROW_NUMBER() OVER (
            PARTITION BY exchange_id
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM default_record
    QUALIFY row_num = 1
)

SELECT
    * EXCEPT (row_num),
    CURRENT_TIMESTAMP() AS insertion_timestamp
FROM dedup
