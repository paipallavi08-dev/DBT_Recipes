{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}
{% set platforms = [
    'adform',
    'amazon_dsp',
    'facebook_ads',
    'google_ads',
    'google_sa360',
    'google_cm360',
    'google_dv360',
    'linkedin',
    'microsoft_ads',
    'pinterest',
    'reddit',
    'snapchat',
    'tiktok',
    'twitter_ads',
    'xandr'
] %}
{% set enabled_packages = get_enabled_packages(platforms) %}
{% set is_enabled = check_any_platform_enabled(platforms) %}

/*
google_ads_table and microsoft_ads_table variables are used in the sa360 cte
to avoid any compilation error while using ref() within a conditional block 
in sa360_site_exclusions macro
*/

{% if var('include_google_ads', false) %}
    {% set google_ads_table = ref('dim_google_ads__conversion') %}
{% else %}
    {% set google_ads_table = none %}
{% endif %}

{% if var('include_microsoft_ads', false) %}
    {% set microsoft_ads_table = ref('dim_microsoft_ads__conversion') %}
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

            -- Conversions
            conversion_id,
            conversion_name,
            conversion_name_harmonised,
            conversion_category,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_google_ads__conversion") }}

    ),
{% endif %}

{% if var('include_adform', false) %}
    adform AS (

        SELECT

            -- Conversions
            conversion_id,
            conversion_name,
            conversion_name_harmonised,
            CAST(NULL AS STRING) AS conversion_category,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_adform__conversion") }}

    ),
{% endif %}

{% if var('include_amazon_dsp', false) %}
    amazon_dsp AS (

        SELECT

            -- Conversions
            conversion_id,
            conversion_name,
            conversion_name_harmonised,
            conversion_category,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_amazon_dsp__conversion") }}

    ),
{% endif %}

{% if var('include_facebook_ads', false) %}
    facebook_ads AS (

        SELECT

            -- Conversions
            conversion_id,
            conversion_name,
            conversion_name_harmonised,
            CAST(NULL AS STRING) AS conversion_category,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_facebook_ads__conversion") }}

    ),
{% endif %}

{% if var('include_linkedin', false) %}
    linkedin AS (

        SELECT

            -- Conversions
            conversion_id,
            conversion_name,
            conversion_name_harmonised,
            conversion_category,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_linkedin__conversion") }}

    ),
{% endif %}

{% if var('include_microsoft_ads', false) %}
    microsoft_ads AS (

        SELECT

            -- Conversions
            conversion_id,
            conversion_name,
            conversion_name_harmonised,
            conversion_category,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_microsoft_ads__conversion") }}

    ),
{% endif %}

{% if var('include_pinterest', false) %}
    pinterest AS (

        SELECT

            -- Conversions
            conversion_id,
            conversion_name,
            conversion_name_harmonised,
            conversion_category,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_pinterest__conversion") }}

    ),
{% endif %}

{% if var('include_reddit', false) %}
    reddit AS (

        SELECT

            -- Conversions
            conversion_id,
            conversion_name,
            conversion_name AS conversion_name_harmonised,
            conversion_category,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_reddit__conversion") }}

    ),
{% endif %}

{% if var('include_snapchat', false) %}
    snapchat AS (

        SELECT

            -- Conversions
            conversion_id,
            conversion_name,
            conversion_name_harmonised,
            conversion_category,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_snapchat__conversion") }}

    ),
{% endif %}

{% if var('include_google_cm360', false) %}
    google_cm360 AS (

        SELECT

            -- Conversions
            conversion_id,
            conversion_name,
            conversion_name_harmonised,
            conversion_category,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_google_cm360__conversion") }}

    ),
{% endif %}

{% if var('include_google_dv360', false) %}
    google_dv360 AS (

        SELECT

            -- Conversions
            conversion_id,
            conversion_name,
            conversion_name_harmonised,
            CAST(NULL AS STRING) AS conversion_category,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_google_dv360__conversion") }}

    ),
{% endif %}

{% if var('include_xandr', false) %}
    xandr AS (

        SELECT

            -- Conversions
            conversion_id,
            conversion_name,
            conversion_name_harmonised,
            CAST(NULL AS STRING) AS conversion_category,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_xandr__conversion") }}

    ),
{% endif %}

{% if var('include_google_sa360', false) %}
    google_sa360 AS (

        SELECT

            -- Conversions
            conversion_id,
            conversion_name,
            conversion_name_harmonised,
            conversion_category,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_google_sa360__conversion") }}
        WHERE
            1 = 1
            {{- sa360_site_exclusions(google_ads_table=google_ads_table, microsoft_ads_table=microsoft_ads_table) }}

    ),
{% endif %}

{% if var('include_tiktok', false) %}
    tiktok AS (

        SELECT

            -- Conversions
            conversion_id,
            conversion_name,
            conversion_name_harmonised,
            CAST(NULL AS STRING) AS conversion_category,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_tiktok__conversion") }}

    ),
{% endif %}

{% if var('include_twitter_ads', false) %}
    twitter_ads AS (

        SELECT

            -- Conversions
            conversion_id,
            conversion_name,
            conversion_name_harmonised,
            CAST(NULL AS STRING) AS conversion_category,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_twitter_ads__conversion") }}

    ),
{% endif %}

unioned AS (

    {{ union_ctes(ctes = enabled_packages) }}

),

default_record AS (
    SELECT
        conversion_id,
        conversion_name,
        conversion_name_harmonised,
        conversion_category,
        insertion_timestamp
    FROM unioned
    UNION ALL
    SELECT
        'N/A' AS conversion_id,
        'N/A' AS conversion_name,
        'N/A' AS conversion_name_harmonised,
        'N/A' AS conversion_category,
        CURRENT_TIMESTAMP() AS insertion_timestamp
),

dedup AS (
    SELECT
        * EXCEPT (insertion_timestamp),
        ROW_NUMBER() OVER (
            PARTITION BY conversion_id
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM default_record
    QUALIFY row_num = 1
)

SELECT
    * EXCEPT (row_num),
    CURRENT_TIMESTAMP() AS insertion_timestamp
FROM dedup
