{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}
{% set platforms = [
    'amazon_dsp',
    'facebook_ads',
    'google_ads',
    'google_cm360',
    'google_dv360',
    'google_sa360',
    'linkedin',
    'microsoft_ads',
    'reddit',
    'sklik',
    'snapchat',
    'teads',
    'tiktok',
    'double_verify',
    'gemius'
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

{% if var('include_amazon_dsp', false) %}
    amazon_dsp AS (

        SELECT

            entity_hierarchy_id,

            -- Platform
            dim_platform.platform_id,
            dim_platform.platform,

            -- Advertisers
            advertiser_id,
            advertiser_name,

            -- Campaign
            campaign_id,
            campaign_name,

            -- Media Buy
            media_buy_id,
            media_buy_name,

            -- Creative
            creative_id,
            creative_name,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_amazon_dsp__entity_hierarchy") }}

        INNER JOIN dim_platform
            ON dim_platform.platform = 'Amazon DSP'

    ),
{% endif %}

{% if var('include_facebook_ads', false) %}
    facebook_ads AS (

        SELECT

            entity_hierarchy_id,

            -- Platform
            dim_platform.platform_id,
            dim_platform.platform,

            -- Advertisers
            advertiser_id,
            advertiser_name,

            -- Campaign
            campaign_id,
            campaign_name,

            -- Media Buy
            media_buy_id,
            media_buy_name,

            -- Creative
            creative_id,
            creative_name,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_facebook_ads__entity_hierarchy") }}

        INNER JOIN dim_platform
            ON dim_platform.platform = 'Facebook Ads'

    ),
{% endif %}

{% if var('include_google_ads', false) %}
    google_ads AS (

        SELECT

            entity_hierarchy_id,

            -- Platform
            dim_platform.platform_id,
            dim_platform.platform,

            -- Advertisers
            advertiser_id,
            advertiser_name,

            -- Campaign
            campaign_id,
            campaign_name,

            -- Media Buy
            media_buy_id,
            media_buy_name,

            -- Creative
            creative_id,
            creative_name,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_google_ads__entity_hierarchy") }}

        INNER JOIN dim_platform
            ON dim_platform.platform = 'Google Ads'

    ),
{% endif %}

{% if var('include_google_cm360', false) %}
    google_cm360 AS (

        SELECT

            entity_hierarchy_id,

            -- Platform
            dim_platform.platform_id,
            dim_platform.platform,

            -- Advertisers
            advertiser_id,
            advertiser_name,

            -- Campaign
            campaign_id,
            campaign_name,

            -- Media Buy
            media_buy_id,
            media_buy_name,

            -- Creative
            creative_id,
            creative_name,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_google_cm360__entity_hierarchy") }}

        INNER JOIN dim_platform
            ON dim_platform.platform = 'Google CM360'

    ),
{% endif %}

{% if var('include_google_dv360', false) %}
    google_dv360 AS (

        SELECT

            entity_hierarchy_id,

            -- Platform
            dim_platform.platform_id,
            dim_platform.platform,

            -- Advertisers
            advertiser_id,
            advertiser_name,

            -- Campaign
            campaign_id,
            campaign_name,

            -- Media Buy
            media_buy_id,
            media_buy_name,

            -- Creative
            creative_id,
            creative_name,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_google_dv360__entity_hierarchy") }}

        INNER JOIN dim_platform
            ON dim_platform.platform = 'Google DV360'

    ),
{% endif %}

{% if var('include_google_sa360', false) %}
    google_sa360 AS (

        SELECT

            entity_hierarchy_id,

            -- Platform
            dim_platform.platform_id,
            dim_platform.platform,

            -- Advertisers
            advertiser_id,
            advertiser_name,

            -- Campaign
            campaign_id,
            campaign_name,

            -- Media Buy
            media_buy_id,
            media_buy_name,

            -- Creative
            creative_id,
            creative_name,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_google_sa360__entity_hierarchy") }}

        INNER JOIN dim_platform
            ON dim_platform.platform = 'Google SA360'

    ),
{% endif %}

{% if var('include_linkedin', false) %}
    linkedin AS (

        SELECT

            entity_hierarchy_id,

            -- Platform
            dim_platform.platform_id,
            dim_platform.platform,

            -- Advertisers
            advertiser_id,
            advertiser_name,

            -- Campaign
            campaign_id,
            campaign_name,

            -- Media Buy
            media_buy_id,
            media_buy_name,

            -- Creative
            creative_id,
            creative_name,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_linkedin__entity_hierarchy") }}

        INNER JOIN dim_platform
            ON dim_platform.platform = 'LinkedIn'

    ),
{% endif %}

{% if var('include_microsoft_ads', false) %}
    microsoft_ads AS (

        SELECT

            entity_hierarchy_id,

            -- Platform
            dim_platform.platform_id,
            dim_platform.platform,

            -- Advertisers
            advertiser_id,
            advertiser_name,

            -- Campaign
            campaign_id,
            campaign_name,

            -- Media Buy
            media_buy_id,
            media_buy_name,

            -- Creative
            creative_id,
            creative_name,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_microsoft_ads__entity_hierarchy") }}

        INNER JOIN dim_platform
            ON dim_platform.platform = 'Microsoft Ads'

    ),
{% endif %}

{% if var('include_reddit', false) %}
    reddit AS (

        SELECT

            entity_hierarchy_id,

            -- Platform
            dim_platform.platform_id,
            dim_platform.platform,

            -- Advertisers
            advertiser_id,
            advertiser_name,

            -- Campaign
            campaign_id,
            campaign_name,

            -- Media Buy
            media_buy_id,
            media_buy_name,

            -- Creative
            creative_id,
            creative_name,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_reddit__entity_hierarchy") }}

        INNER JOIN dim_platform
            ON dim_platform.platform = 'Reddit'

    ),
{% endif %}

{% if var('include_sklik', false) %}
    sklik AS (

        SELECT

            entity_hierarchy_id,

            -- Platform
            dim_platform.platform_id,
            dim_platform.platform,

            -- Advertisers
            advertiser_id,
            advertiser_name,

            -- Campaign
            campaign_id,
            campaign_name,

            -- Media Buy
            media_buy_id,
            media_buy_name,

            -- Creative
            creative_id,
            creative_name,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_sklik__entity_hierarchy") }}

        INNER JOIN dim_platform
            ON dim_platform.platform = 'Sklik'

    ),
{% endif %}

{% if var('include_snapchat', false) %}
    snapchat AS (

        SELECT

            entity_hierarchy_id,

            -- Platform
            dim_platform.platform_id,
            dim_platform.platform,

            -- Advertisers
            advertiser_id,
            advertiser_name,

            -- Campaign
            campaign_id,
            campaign_name,

            -- Media Buy
            media_buy_id,
            media_buy_name,

            -- Creative
            creative_id,
            creative_name,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_snapchat__entity_hierarchy") }}

        INNER JOIN dim_platform
            ON dim_platform.platform = 'Snapchat'

    ),
{% endif %}

{% if var('include_tiktok', false) %}
    tiktok AS (

        SELECT

            entity_hierarchy_id,

            -- Platform
            dim_platform.platform_id,
            dim_platform.platform,

            -- Advertisers
            advertiser_id,
            advertiser_name,

            -- Campaign
            campaign_id,
            campaign_name,

            -- Media Buy
            media_buy_id,
            media_buy_name,

            -- Creative
            creative_id,
            creative_name,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_tiktok__entity_hierarchy") }}

        INNER JOIN dim_platform
            ON dim_platform.platform = 'TikTok'

    ),
{% endif %}

{% if var('include_teads', false) %}
    teads AS (

        SELECT

            entity_hierarchy_id,

            -- Platform
            dim_platform.platform_id,
            dim_platform.platform,

            -- Advertisers
            advertiser_id,
            advertiser_name,

            -- Campaign
            campaign_id,
            campaign_name,

            -- Media Buy
            media_buy_id,
            media_buy_name,

            -- Creative
            creative_id,
            creative_name,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_teads__entity_hierarchy") }}

        INNER JOIN dim_platform
            ON dim_platform.platform = 'Teads'

    ),
{% endif %}

{% if var('include_double_verify', false) %}
    double_verify AS (

        SELECT

            entity_hierarchy_id,

            -- Platform
            dim_platform.platform_id,
            dim_platform.platform,

            -- Advertisers
            advertiser_id,
            advertiser_name,

            -- Campaign
            campaign_id,
            campaign_name,

            -- Media Buy
            media_buy_id,
            media_buy_name,

            -- Creative
            creative_id,
            creative_name,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_double_verify__entity_hierarchy") }}

        INNER JOIN dim_platform
            ON dim_platform.platform = 'Double Verify'

    ),
{% endif %}

{% if var('include_gemius', false) %}
    gemius AS (

        SELECT

            entity_hierarchy_id,

            -- Platform
            dim_platform.platform_id,
            dim_platform.platform,

            -- Advertisers
            advertiser_id,
            advertiser_name,

            -- Campaign
            campaign_id,
            campaign_name,

            -- Media Buy
            media_buy_id,
            media_buy_name,

            -- Creative
            creative_id,
            creative_name,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_gemius__entity_hierarchy") }}

        INNER JOIN dim_platform
            ON dim_platform.platform = 'Gemius'

    ),
{% endif %}

unioned AS (

    {{ union_ctes(ctes = enabled_packages) }}

),

dedup AS (
    SELECT
        * EXCEPT (insertion_timestamp),
        ROW_NUMBER() OVER (
            PARTITION BY entity_hierarchy_id
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM unioned
    QUALIFY row_num = 1
)

SELECT
    * EXCEPT (row_num),
    CURRENT_TIMESTAMP() AS insertion_timestamp
FROM dedup
