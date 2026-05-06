{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}
{% set platforms = [
    'criteo',
    'facebook_ads',
    'flashtalking',
    'google_cm360',
    'google_dv360',
    'linkedin',
    'pinterest',
    'snapchat',
    'tiktok',
    'twitter_ads',
    'xandr',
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

dim_platform AS (
    SELECT
        platform_id,
        platform,
        medium
    FROM {{ ref("dim_multi_platform__platform") }}
),

{% if var('include_facebook_ads', false) %}
    facebook_ads AS (

        SELECT

            -- Platform
            dim_platform.platform_id,

            -- Advertiser
            advertiser_id,

            -- Campaign
            campaign_id,

            -- Search Metrics
            reach,
            frequency,
            impressions,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("fct_facebook_ads__campaign__reach_lifetime") }}

        INNER JOIN dim_platform
            ON dim_platform.platform = 'Meta Ads'

    ),
{% endif %}

{% if var('include_google_cm360', false) %}
    google_cm360 AS (

        SELECT

            -- Platform
            dim_platform.platform_id,

            -- Advertiser
            advertiser_id,

            -- Campaign
            campaign_id,

            -- Search Metrics
            reach,
            frequency,
            impressions,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("fct_google_cm360__campaign__reach_lifetime") }}

        INNER JOIN dim_platform
            ON dim_platform.platform = 'Google CM360'

    ),
{% endif %}

{% if var('include_xandr', false) %}
    xandr AS (
        SELECT
            -- Platform
            dim_platform.platform_id,

            -- Advertiser
            'N/A' AS advertiser_id,

            -- Campaign
            CAST(insertion_order_id AS STRING) AS campaign_id,

            -- Search Metrics
            reach,
            frequency,
            impressions,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("fct_xandr__insertion_order__reach_lifetime") }}
        INNER JOIN dim_platform
            ON dim_platform.platform = 'Xandr'
    ),
{% endif %}

{% if var('include_google_dv360', false) %}
    google_dv360 AS (
        SELECT
            -- Platform
            dim_platform.platform_id,

            -- Advertiser
            advertiser_id,

            -- Campaign
            campaign_id,

            -- Search Metrics
            reach,
            frequency,
            impressions,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("fct_google_dv360__campaign__reach_lifetime") }}
        INNER JOIN dim_platform
            ON dim_platform.platform = 'Google DV360'
    ),
{% endif %}

{% if var('include_tiktok', false) %}
    tiktok AS (
        SELECT
            -- Platform
            dim_platform.platform_id,

            -- Advertiser
            advertiser_id,

            -- Campaign
            campaign_id,

            -- Search Metrics
            reach,
            frequency,
            impressions,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("fct_tiktok__campaign__reach_lifetime") }}
        INNER JOIN dim_platform
            ON dim_platform.platform = 'TikTok'
    ),
{% endif %}

{% if var('include_criteo', false) %}
    criteo AS (

        SELECT

            -- Platform
            dim_platform.platform_id,

            -- Advertiser
            advertiser_id,

            -- Campaign
            campaign_id,

            -- Search Metrics
            reach,
            frequency,
            impressions,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("fct_criteo__campaign__reach_lifetime") }}

        INNER JOIN dim_platform
            ON dim_platform.platform = 'Criteo'

    ),
{% endif %}

{% if var('include_flashtalking', false) %}
    flashtalking AS (

        SELECT

            -- Platform
            dim_platform.platform_id,

            -- Advertiser
            advertiser_id,

            -- Campaign
            campaign_id,

            -- Search Metrics
            reach,
            frequency,
            impressions,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("fct_flashtalking__campaign__reach_lifetime") }}

        INNER JOIN dim_platform
            ON dim_platform.platform = 'Flashtalking'

    ),
{% endif %}

{% if var('include_linkedin', false) %}
    linkedin AS (

        SELECT 

            -- Platform
            dim_platform.platform_id,

            -- Advertiser
            advertiser_id,

            -- Campaign
            campaign_id,

            -- Search Metrics
            reach,
            frequency,
            impressions,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("fct_linkedin__campaign__reach_lifetime") }}

        INNER JOIN dim_platform
            ON dim_platform.platform = 'LinkedIn'
    ),
{% endif %}

{% if var('include_twitter_ads', false) %}
    twitter_ads AS (

        SELECT

            -- Platform
            dim_platform.platform_id,

            -- Advertiser
            advertiser_id,

            -- Campaign
            campaign_id,

            -- Search Metrics
            reach,
            frequency,
            CAST(NULL AS INTEGER) AS impressions,        

            -- Metadata
            insertion_timestamp

        FROM {{ ref("fct_twitter_ads__campaign__reach_lifetime") }}

        INNER JOIN dim_platform
            ON dim_platform.platform = 'Twitter Ads'

    ),
{% endif %}

{% if var('include_pinterest', false) %}
    pinterest AS (

        SELECT

            -- Platform
            dim_platform.platform_id,

            -- Advertiser
            advertiser_id,

            -- Campaign
            campaign_id,


            -- Search Metrics
            reach,
            frequency,
            paid_impressions AS impressions,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("fct_pinterest__campaign__reach_lifetime") }}

        INNER JOIN dim_platform
            ON dim_platform.platform = 'Pinterest'

    ),
{% endif %}

{% if var('include_snapchat', false) %}
    snapchat AS (

        SELECT 

            -- Platform
            dim_platform.platform_id,

            -- Advertiser
            advertiser_id,

            -- Campaign
            campaign_id,

            -- Search Metrics
            reach,
            frequency,
            impressions,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("fct_snapchat__campaign__reach_lifetime") }}

        INNER JOIN dim_platform
            ON dim_platform.platform = 'Snapchat'

    ),
{% endif %}

unioned AS (

    {{ union_ctes(ctes = enabled_packages) }}

)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
        'platform_id',
        'advertiser_id',
        'campaign_id'
    ]) }} AS unique_identifier_key,
    *
FROM unioned
