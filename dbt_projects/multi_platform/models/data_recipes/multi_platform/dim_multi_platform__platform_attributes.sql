{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}
{% set platforms = [
    'facebook_ads',
    'tiktok',
    'google_ads',
    'google_ads_youtube',
    'google_dv360_youtube',
    'google_sa360',
    'snapchat',
    'microsoft_ads',
    'twitter_ads'
] %}
{% set enabled_packages = get_enabled_packages(platforms) %}
{% set is_enabled = check_any_platform_enabled(platforms) %}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "multi_platform"] + platforms,
        enabled = is_enabled
    )
}}

WITH

{% if var('include_facebook_ads', false) %}
    facebook_ads AS (

        SELECT

            -- Platform Attributes
            platform_attributes_id,
            publisher_platform,
            device_platform,
            platform_position,
            age,
            gender,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_facebook_ads__platform_attributes") }}

    ),
{% endif %}

{% if var('include_tiktok', false) %}
    tiktok AS (

        SELECT

            -- Platform Attributes
            platform_attributes_id,
            CAST(NULL AS STRING) AS publisher_platform,
            CAST(NULL AS STRING) AS device_platform,
            CAST(NULL AS STRING) AS platform_position,
            age,
            gender,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_tiktok__platform_attributes") }}

    ),
{% endif %}

{% if var('include_google_ads', false) %}
    google_ads AS (

        SELECT

            -- Platform Attributes
            platform_attributes_id,
            CAST(NULL AS STRING) AS publisher_platform,
            CAST(NULL AS STRING) AS device_platform,
            CAST(NULL AS STRING) AS platform_position,
            age,
            gender,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_google_ads__platform_attributes") }}

    ),
{% endif %}

{% if var('include_google_ads_youtube', false) %}
    google_ads_youtube AS (

        SELECT

            -- Platform Attributes
            platform_attributes_id,
            CAST(NULL AS STRING) AS publisher_platform,
            CAST(NULL AS STRING) AS device_platform,
            CAST(NULL AS STRING) AS platform_position,
            age,
            gender,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_google_ads_youtube__platform_attributes") }}

    ),
{% endif %}

{% if var('include_google_dv360_youtube', false) %}
    google_dv360_youtube AS (

        SELECT

            -- Platform Attributes
            platform_attributes_id,
            CAST(NULL AS STRING) AS publisher_platform,
            CAST(NULL AS STRING) AS device_platform,
            CAST(NULL AS STRING) AS platform_position,
            age,
            gender,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_google_dv360_youtube__platform_attributes") }}

    ),
{% endif %}

{% if var('include_google_sa360', false) %}
    google_sa360 AS (

        SELECT

            -- Platform Attributes
            platform_attributes_id,
            CAST(NULL AS STRING) AS publisher_platform,
            CAST(NULL AS STRING) AS device_platform,
            CAST(NULL AS STRING) AS platform_position,
            age,
            gender,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_google_sa360__platform_attributes") }}

    ),
{% endif %}

{% if var('include_snapchat', false) %}
    snapchat AS (

        SELECT

            -- Platform Attributes
            platform_attributes_id,
            CAST(NULL AS STRING) AS publisher_platform,
            CAST(NULL AS STRING) AS device_platform,
            CAST(NULL AS STRING) AS platform_position,
            age,
            gender,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_snapchat__platform_attributes") }}

    ),
{% endif %}

{% if var('include_microsoft_ads', false) %}
    microsoft_ads AS (

        SELECT

            -- Platform Attributes
            platform_attributes_id,
            CAST(NULL AS STRING) AS publisher_platform,
            CAST(NULL AS STRING) AS device_platform,
            CAST(NULL AS STRING) AS platform_position,
            age,
            gender,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_microsoft_ads__platform_attributes") }}

    ),
{% endif %}

{% if var('include_twitter_ads', false) %}
    twitter_ads AS (

        SELECT

            -- Platform Attributes
            platform_attributes_id,
            CAST(NULL AS STRING) AS publisher_platform,
            CAST(NULL AS STRING) AS device_platform,
            CAST(NULL AS STRING) AS platform_position,
            age,
            gender,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_twitter_ads__platform_attributes") }}

    ),
{% endif %}

unioned AS (

    {{ union_ctes(ctes = enabled_packages) }}

),

default_record AS (
    SELECT
        platform_attributes_id,
        publisher_platform,
        device_platform,
        platform_position,
        age,
        gender,
        insertion_timestamp
    FROM unioned
    UNION ALL
    SELECT
        'N/A' AS platform_attributes_id,
        'N/A' AS publisher_platform,
        'N/A' AS device_platform,
        'N/A' AS platform_position,
        'N/A' AS age,
        'N/A' AS gender,
        CURRENT_TIMESTAMP() AS insertion_timestamp
),

dedup AS (
    SELECT
        * EXCEPT (insertion_timestamp),
        ROW_NUMBER() OVER (
            PARTITION BY platform_attributes_id
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM default_record
    QUALIFY row_num = 1
)

SELECT
    * EXCEPT (row_num),
    CURRENT_TIMESTAMP() AS insertion_timestamp
FROM dedup
