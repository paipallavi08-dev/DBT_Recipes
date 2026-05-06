{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}
{% set platforms = [
    'apple_search_ads',
    'criteo',
    'facebook_ads',
    'google_ads',
    'google_ads_youtube',
    'google_sa360',
    'google_cm360',
    'google_dv360',
    'microsoft_ads',
    'tiktok'
] %}
{% set enabled_packages = get_enabled_packages(platforms) %}
{% set is_enabled = check_any_platform_enabled(platforms) %}

/*
google_ads_table and microsoft_ads_table variables are used in the sa360 cte
to avoid any compilation error while using ref() within a conditional block 
in sa360_site_exclusions macro
*/

{% if var('include_google_ads', false) %}
    {% set google_ads_table = ref('dim_google_ads__device') %}
{% else %}
    {% set google_ads_table = none %}
{% endif %}

{% if var('include_microsoft_ads', false) %}
    {% set microsoft_ads_table = ref('dim_microsoft_ads__device') %}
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

            -- Device
            device_id,
            device_category,
            device_category_harmonised,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_google_ads__device") }}

    ),
{% endif %}

{% if var('include_apple_search_ads', false) %}
    apple_search_ads AS (

        SELECT

            -- Device
            device_id,
            device_category,
            device_category_harmonised,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_apple_search_ads__device") }}

    ),
{% endif %}

{% if var('include_facebook_ads', false) %}
    facebook_ads AS (

        SELECT

            -- Device
            device_id,
            device_category,
            device_category_harmonised,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_facebook_ads__device") }}

    ),
{% endif %}

{% if var('include_microsoft_ads', false) %}
    microsoft_ads AS (

        SELECT

            -- Device
            device_id,
            device_category,
            device_category_harmonised,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_microsoft_ads__device") }}

    ),
{% endif %}

{% if var('include_google_cm360', false) %}
    google_cm360 AS (

        SELECT

            -- Device
            device_id,
            device_category,
            device_category_harmonised,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_google_cm360__device") }}

    ),
{% endif %}

{% if var('include_google_dv360', false) %}
    google_dv360 AS (

        SELECT

            -- Device
            device_id,
            device_category,
            device_category_harmonised,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_google_dv360__device") }}

    ),
{% endif %}

{% if var('include_google_ads_youtube', false) %}
    google_ads_youtube AS (

        SELECT

            -- Device
            device_id,
            device_category,
            device_category_harmonised,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_google_ads_youtube__device") }}
        {% if var('include_google_ads', false) %}
        WHERE device_id NOT IN (
            SELECT device_id
            FROM {{ ref("dim_google_ads__device") }}
        )
        {% endif %}

    ),
{% endif %}

{% if var('include_criteo', false) %}
    criteo AS (

        SELECT

            -- Device
            device_id,
            device_category,
            device_category_harmonised,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_criteo__device") }}

    ),
{% endif %}

{% if var('include_google_sa360', false) %}
    google_sa360 AS (

        SELECT

            -- Device
            device_id,
            device_category,
            device_category_harmonised,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_google_sa360__device") }}
        WHERE
            1 = 1
            {{- sa360_site_exclusions(google_ads_table=google_ads_table, microsoft_ads_table=microsoft_ads_table) }}

    ),
{% endif %}

{% if var('include_tiktok', false) %}
    tiktok AS (

        SELECT

            -- Device
            device_id,
            device_category,
            device_category_harmonised,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_tiktok__device") }}

    ),
{% endif %}


unioned AS (

    {{ union_ctes(ctes = enabled_packages) }}

),

default_record AS (
    SELECT
        device_id,
        device_category,
        device_category_harmonised,
        insertion_timestamp
    FROM unioned
    UNION ALL
    SELECT
        'N/A' AS device_id,
        'N/A' AS device_category,
        'N/A' AS device_category_harmonised,
        CURRENT_TIMESTAMP() AS insertion_timestamp
),

dedup AS (
    SELECT
        * EXCEPT (insertion_timestamp),
        ROW_NUMBER() OVER (
            PARTITION BY device_id
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM default_record
    QUALIFY row_num = 1
)

SELECT
    * EXCEPT (row_num),
    CURRENT_TIMESTAMP() AS insertion_timestamp
FROM dedup
