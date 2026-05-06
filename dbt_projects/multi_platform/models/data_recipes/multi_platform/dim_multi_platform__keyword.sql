{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}
{% set platforms = [
    'apple_search_ads',
    'google_ads',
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
    {% set google_ads_table = ref('dim_google_ads__keyword') %}
{% else %}
    {% set google_ads_table = none %}
{% endif %}

{% if var('include_microsoft_ads', false) %}
    {% set microsoft_ads_table = ref('dim_microsoft_ads__keyword') %}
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

{% if var('include_apple_search_ads', false) %}
    apple_search_ads AS (

        SELECT

            -- Keywords
            keyword_id,
            keyword_name,
            keyword_status,
            CAST(NULL AS STRING) AS keyword_type,
            CAST(NULL AS STRING) AS keyword_quality_score,
            keyword_match_type,
            CAST(NULL AS STRING) AS landing_page_experience,
            CAST(NULL AS STRING) AS keyword_final_urls,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_apple_search_ads__keyword") }}

    ),
{% endif %}

{% if var('include_google_ads', false) %}
    google_ads AS (

        SELECT

            -- Keywords
            keyword_id,
            keyword_name,
            keyword_status,
            keyword_type,
            keyword_quality_score,
            keyword_match_type,
            landing_page_experience,
            CAST(NULL AS STRING) AS keyword_final_urls,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_google_ads__keyword") }}

    ),
{% endif %}

{% if var('include_microsoft_ads', false) %}
    microsoft_ads AS (

        SELECT

            -- Keywords
            keyword_id,
            keyword_name,
            keyword_status,
            CAST(NULL AS STRING) AS keyword_type,
            CAST(NULL AS STRING) AS keyword_quality_score,
            CAST(NULL AS STRING) AS keyword_match_type,
            CAST(NULL AS STRING) AS landing_page_experience,
            CAST(NULL AS STRING) AS keyword_final_urls,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_microsoft_ads__keyword") }}

    ),
{% endif %}

{% if var('include_google_sa360', false) %}
    google_sa360 AS (

        SELECT

            -- Keywords
            keyword_id,
            keyword_name,
            keyword_status,
            CAST(NULL AS STRING) AS keyword_type,
            keyword_quality_score,
            keyword_match_type,
            CAST(NULL AS STRING) AS landing_page_experience,
            keyword_final_urls,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_google_sa360__keyword") }}
        WHERE
            1 = 1
            {{- sa360_site_exclusions(google_ads_table=google_ads_table, microsoft_ads_table=microsoft_ads_table) }}

    ),
{% endif %}

unioned AS (

    {{ union_ctes(ctes = enabled_packages) }}

),

default_record AS (
    SELECT
        keyword_id,
        keyword_name,
        keyword_status,
        keyword_type,
        keyword_quality_score,
        keyword_match_type,
        landing_page_experience,
        keyword_final_urls,
        insertion_timestamp
    FROM unioned
    -- UNION ALL
    -- SELECT
    --     'N/A' AS keyword_id,
    --     'N/A' AS keyword_name,
    --     'N/A' AS keyword_status,
    --     'N/A' AS keyword_type,
    --     'N/A' AS keyword_quality_score,
    --     'N/A' AS keyword_match_type,
    --     'N/A' AS landing_page_experience,
    --     'N/A' AS keyword_final_urls,
    --     CURRENT_TIMESTAMP() AS insertion_timestamp
),


dedup AS (
    SELECT
        * EXCEPT (insertion_timestamp),
        ROW_NUMBER() OVER (
            PARTITION BY keyword_id
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM default_record
    QUALIFY row_num = 1
)

SELECT
    * EXCEPT (row_num),
    CURRENT_TIMESTAMP() AS insertion_timestamp
FROM dedup
