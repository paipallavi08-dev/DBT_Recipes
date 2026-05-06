{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}
{% set platforms = [
    'adform',
    'amazon_dsp',
    'facebook_ads',
    'google_ads',
    'google_ads_youtube',
    'google_cm360',
    'google_dv360',
    'google_dv360_youtube',
    'google_sa360',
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
    {% set google_ads_table = ref('fct_google_ads__ad_conversion') %}
{% else %}
    {% set google_ads_table = none %}
{% endif %}

{% if var('include_microsoft_ads', false) %}
    {% set microsoft_ads_table = ref('fct_microsoft_ads__ad_conversion') %}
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

dim_platform AS (
    SELECT
        platform_id,
        platform,
        medium
    FROM {{ ref("dim_multi_platform__platform") }}
),

{% if var('include_google_ads', false) %}
    google_ads AS (

        SELECT

            -- Platform
            dim_platform.platform_id,

            CAST(NULL AS BOOLEAN) AS is_direct_buy,

            -- Date
            event_date,

            -- Entity Hierarchy
            entity_hierarchy_id,

            -- Advertiser
            advertiser_id,

            -- Campaign
            campaign_id,

            -- Media Buy
            media_buy_id,

            -- Creative
            creative_id,

            -- Site
            'N/A' AS site_id,

            -- Device
            device_id,

            -- Conversion
            conversion_id,

            -- Currency
            currency,

            -- Exchange
            exchange_id,

            -- Platform Attributes
            'N/A' AS platform_attributes_id,

            -- Conversion Metrics
            conversions,
            conversions_value,
            CAST(NULL AS INTEGER) AS actions,
            all_conversions,
            all_conversions_value,
            cross_device_conversions,
            CAST(NULL AS NUMERIC) AS cross_device_conversions_value,
            post_impression_conversions,
            CAST(NULL AS INTEGER) AS post_click_conversions,
            CAST(NULL AS INTEGER) AS segment_add_to_cart,
            CAST(NULL AS INTEGER) AS segment_purchase,
            CAST(NULL AS INTEGER) AS segment_view_content,
            CAST(NULL AS INTEGER) AS segment_omni_purchase,
            CAST(NULL AS INTEGER) AS segment_omni_add_to_cart,
            CAST(NULL AS NUMERIC) AS segment_add_to_cart_value,
            CAST(NULL AS NUMERIC) AS segment_purchase_value,
            CAST(NULL AS NUMERIC) AS segment_view_content_value,
            CAST(NULL AS NUMERIC) AS segment_omni_purchase_value,
            CAST(NULL AS NUMERIC) AS segment_omni_add_to_cart_value,
            CAST(NULL AS INTEGER) AS engaged_views,

            -- Revenue Metrics
            revenue,
            CAST(NULL AS NUMERIC) AS post_click_revenue,
            CAST(NULL AS NUMERIC) AS post_impression_revenue,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("fct_google_ads__ad_conversion") }} AS google_ads

        INNER JOIN dim_platform
            ON dim_platform.platform = 'Google Ads'

        WHERE
            1 = 1
            {{ google_ads_exclude_google_ads_youtube() }}

    ),
{% endif %}

{% if var('include_google_ads', false) %}
    google_ads_youtube AS (

        SELECT

            -- Platform
            dim_platform.platform_id,

            CAST(NULL AS BOOLEAN) AS is_direct_buy,

            -- Date
            event_date,

            -- Entity Hierarchy
            CAST(NULL AS STRING) AS entity_hierarchy_id,

            -- Advertiser
            advertiser_id,

            -- Campaign
            campaign_id,

            -- Media Buy
            media_buy_id,

            -- Creative
            creative_id,

            -- Site
            'N/A' AS site_id,

            -- Device
            device_id,

            -- Conversion
            conversion_id,

            -- Currency
            currency,

            -- Exchange
            exchange_id,

            -- Platform Attributes
            'N/A' AS platform_attributes_id,

            -- Conversion Metrics
            conversions,
            conversions_value,
            CAST(NULL AS INTEGER) AS actions,
            all_conversions,
            all_conversions_value,
            cross_device_conversions,
            CAST(NULL AS NUMERIC) AS cross_device_conversions_value,
            post_impression_conversions,
            CAST(NULL AS INTEGER) AS post_click_conversions,
            CAST(NULL AS INTEGER) AS segment_add_to_cart,
            CAST(NULL AS INTEGER) AS segment_purchase,
            CAST(NULL AS INTEGER) AS segment_view_content,
            CAST(NULL AS INTEGER) AS segment_omni_purchase,
            CAST(NULL AS INTEGER) AS segment_omni_add_to_cart,
            CAST(NULL AS NUMERIC) AS segment_add_to_cart_value,
            CAST(NULL AS NUMERIC) AS segment_purchase_value,
            CAST(NULL AS NUMERIC) AS segment_view_content_value,
            CAST(NULL AS NUMERIC) AS segment_omni_purchase_value,
            CAST(NULL AS NUMERIC) AS segment_omni_add_to_cart_value,
            CAST(NULL AS INTEGER) AS engaged_views,

            -- Revenue Metrics
            revenue,
            CAST(NULL AS NUMERIC) AS post_click_revenue,
            CAST(NULL AS NUMERIC) AS post_impression_revenue,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("fct_google_ads__ad_conversion") }} AS google_ads

        INNER JOIN dim_platform
            ON dim_platform.platform = 'YouTube Google Ads'

        WHERE
            1 = 1
            {{ google_ads_extract_google_ads_youtube() }}

    ),
{% endif %}

{% if var('include_adform', false) %}
    adform AS (

        SELECT

            -- Platform
            dim_platform.platform_id,

            {{ is_direct_buy_logic(medium = 'dim_platform.medium', site_name = 'adform_site_names.site_name') }} AS is_direct_buy,

            -- Date
            event_date,

            -- Entity Hierarchy
            CAST(NULL AS STRING) AS entity_hierarchy_id,

            -- Advertiser
            advertiser_id,

            -- Campaign
            campaign_id,

            -- Media Buy
            media_buy_id,

            -- Creative
            creative_id,

            -- Site
            CAST(adform__ad.site_id AS STRING) AS site_id,

            -- Device
            'N/A' AS device_id,

            -- Conversion
            conversion_id,

            -- Currency
            currency,

            -- Exchange
            'N/A' AS exchange_id,

            -- Platform Attributes
            'N/A' AS platform_attributes_id,

            -- Conversion Metrics
            SUM(conversions) AS conversions,
            CAST(NULL AS NUMERIC) AS conversions_value,
            CAST(NULL AS INTEGER) AS actions,
            CAST(NULL AS NUMERIC) AS all_conversions,
            CAST(NULL AS NUMERIC) AS all_conversions_value,
            CAST(NULL AS NUMERIC) AS cross_device_conversions,
            CAST(NULL AS NUMERIC) AS cross_device_conversions_value,
            SUM(post_impression_conversions) AS post_impression_conversions,
            SUM(post_click_conversions) AS post_click_conversions,
            CAST(NULL AS INTEGER) AS segment_add_to_cart,
            CAST(NULL AS INTEGER) AS segment_purchase,
            CAST(NULL AS INTEGER) AS segment_view_content,
            CAST(NULL AS INTEGER) AS segment_omni_purchase,
            CAST(NULL AS INTEGER) AS segment_omni_add_to_cart,
            CAST(NULL AS NUMERIC) AS segment_add_to_cart_value,
            CAST(NULL AS NUMERIC) AS segment_purchase_value,
            CAST(NULL AS NUMERIC) AS segment_view_content_value,
            CAST(NULL AS NUMERIC) AS segment_omni_purchase_value,
            CAST(NULL AS NUMERIC) AS segment_omni_add_to_cart_value,
            CAST(NULL AS INTEGER) AS engaged_views,

            -- Revenue Metrics
            SUM(revenue) AS revenue,
            SUM(post_click_revenue) AS post_click_revenue,
            SUM(post_impression_revenue) AS post_impression_revenue,

            -- Metadata
            MAX(adform__ad.insertion_timestamp) AS insertion_timestamp

        FROM {{ ref("fct_adform__ad_conversion") }} as adform__ad

        INNER JOIN dim_platform
            ON dim_platform.platform = 'Adform'

        LEFT JOIN {{ ref("dim_adform__site") }} AS adform_site_names
            ON adform__ad.site_id = adform_site_names.site_id

        {{ dbt_measure_utils.group_by (n = 14) }}

    ),
{% endif %}

{% if var('include_amazon_dsp', false) %}
    amazon_dsp AS (

        SELECT

            -- Platform
            dim_platform.platform_id,

            CAST(NULL AS BOOLEAN) AS is_direct_buy,

            -- Date
            event_date,

            -- Entity Hierarchy
            entity_hierarchy_id,

            -- Advertiser
            advertiser_id,

            -- Campaign
            campaign_id,

            -- Media Buy
            media_buy_id,

            -- Creative
            creative_id,

            -- Site
            'N/A' AS site_id,

            -- Device
            'N/A' AS device_id,

            -- Conversion
            conversion_id,

            -- Currency
            CAST(NULL AS STRING) AS currency,

            -- Exchange
            'N/A' AS exchange_id,

            -- Platform Attributes
            'N/A' AS platform_attributes_id,

            -- Conversion Metrics
            conversions,
            CAST(NULL AS NUMERIC) AS conversions_value,
            CAST(NULL AS INTEGER) AS actions,
            CAST(NULL AS NUMERIC) AS all_conversions,
            CAST(NULL AS NUMERIC) AS all_conversions_value,
            CAST(NULL AS NUMERIC) AS cross_device_conversions,
            CAST(NULL AS NUMERIC) AS cross_device_conversions_value,
            post_impression_conversions,
            post_click_conversions,
            CAST(NULL AS INTEGER) AS segment_add_to_cart,
            CAST(NULL AS INTEGER) AS segment_purchase,
            CAST(NULL AS INTEGER) AS segment_view_content,
            CAST(NULL AS INTEGER) AS segment_omni_purchase,
            CAST(NULL AS INTEGER) AS segment_omni_add_to_cart,
            CAST(NULL AS NUMERIC) AS segment_add_to_cart_value,
            CAST(NULL AS NUMERIC) AS segment_purchase_value,
            CAST(NULL AS NUMERIC) AS segment_view_content_value,
            CAST(NULL AS NUMERIC) AS segment_omni_purchase_value,
            CAST(NULL AS NUMERIC) AS segment_omni_add_to_cart_value,
            CAST(NULL AS INTEGER) AS engaged_views,

            -- Revenue Metrics
            CAST(NULL AS NUMERIC) AS revenue,
            CAST(NULL AS NUMERIC) AS post_click_revenue,
            CAST(NULL AS NUMERIC) AS post_impression_revenue,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("fct_amazon_dsp__ad_conversion") }}

        INNER JOIN dim_platform
            ON dim_platform.platform = 'Amazon DSP'



    ),
{% endif %}

{% if var('include_facebook_ads', false) %}
    facebook_ads AS (

        SELECT

            -- Platform
            dim_platform.platform_id,

            CAST(NULL AS BOOLEAN) AS is_direct_buy,

            -- Date
            event_date,

            -- Entity Hierarchy
            entity_hierarchy_id,

            -- Advertiser
            advertiser_id,

            -- Campaign
            campaign_id,

            -- Media Buy
            media_buy_id,

            -- Creative
            creative_id,

            -- Site
            'N/A' AS site_id,

            -- Device
            device_id,

            -- Conversion
            conversion_id,

            -- Currency
            currency,

            -- Exchange
            'N/A' AS exchange_id,

            -- Platform Attributes
            platform_attributes_id,

            -- Conversion Metrics
            SUM(conversions) AS conversions,
            CAST(NULL AS NUMERIC) AS conversions_value,
            SUM(actions) AS actions,
            CAST(NULL AS NUMERIC) AS all_conversions,
            CAST(NULL AS NUMERIC) AS all_conversions_value,
            CAST(NULL AS NUMERIC) AS cross_device_conversions,
            CAST(NULL AS NUMERIC) AS cross_device_conversions_value,
            SUM(post_impression_conversions) AS post_impression_conversions,
            CAST(NULL AS INTEGER) AS post_click_conversions,
            SUM(segment_add_to_cart) AS segment_add_to_cart,
            SUM(segment_purchase) AS segment_purchase,
            SUM(segment_view_content) AS segment_view_content,
            SUM(segment_omni_purchase) AS segment_omni_purchase,
            SUM(segment_omni_add_to_cart) AS segment_omni_add_to_cart,
            SUM(segment_add_to_cart_value) AS segment_add_to_cart_value,
            SUM(segment_purchase_value) AS segment_purchase_value,
            SUM(segment_view_content_value) AS segment_view_content_value,
            SUM(segment_omni_purchase_value) AS segment_omni_purchase_value,
            SUM(segment_omni_add_to_cart_value) AS segment_omni_add_to_cart_value,
            CAST(NULL AS INTEGER) AS engaged_views,

            -- Revenue Metrics
            SUM(revenue) AS revenue,
            CAST(NULL AS NUMERIC) AS post_click_revenue,
            CAST(NULL AS NUMERIC) AS post_impression_revenue,

            -- Metadata
            MAX(insertion_timestamp) AS insertion_timestamp

        FROM {{ ref("fct_facebook_ads__ad_conversion__device") }}

        INNER JOIN dim_platform
            ON dim_platform.platform = 'Meta Ads'

        {{ dbt_measure_utils.group_by (n = 14) }}

    ),
{% endif %}

{% if var('include_linkedin', false) %}
    linkedin AS (

        SELECT

            -- Platform
            dim_platform.platform_id,

            CAST(NULL AS BOOLEAN) AS is_direct_buy,

            -- Date
            event_date,

            -- Entity Hierarchy
            entity_hierarchy_id,

            -- Advertiser
            advertiser_id,

            -- Campaign
            campaign_id,

            -- Media Buy
            media_buy_id,

            -- Creative
            creative_id,

            -- Site
            'N/A' AS site_id,

            -- Device
            'N/A' AS device_id,

            -- Conversion
            conversion_id,

            -- Currency
            currency,

            -- Exchange
            'N/A' AS exchange_id,

            -- Platform Attributes
            'N/A' AS platform_attributes_id,

            -- Conversion Metrics
            conversions,
            CAST(NULL AS NUMERIC) AS conversions_value,
            CAST(NULL AS INTEGER) AS actions,
            CAST(NULL AS NUMERIC) AS all_conversions,
            CAST(NULL AS NUMERIC) AS all_conversions_value,
            CAST(NULL AS NUMERIC) AS cross_device_conversions,
            CAST(NULL AS NUMERIC) AS cross_device_conversions_value,
            post_impression_conversions,
            post_click_conversions,
            CAST(NULL AS INTEGER) AS segment_add_to_cart,
            CAST(NULL AS INTEGER) AS segment_purchase,
            CAST(NULL AS INTEGER) AS segment_view_content,
            CAST(NULL AS INTEGER) AS segment_omni_purchase,
            CAST(NULL AS INTEGER) AS segment_omni_add_to_cart,
            CAST(NULL AS NUMERIC) AS segment_add_to_cart_value,
            CAST(NULL AS NUMERIC) AS segment_purchase_value,
            CAST(NULL AS NUMERIC) AS segment_view_content_value,
            CAST(NULL AS NUMERIC) AS segment_omni_purchase_value,
            CAST(NULL AS NUMERIC) AS segment_omni_add_to_cart_value,
            CAST(NULL AS INTEGER) AS engaged_views,

            -- Revenue Metrics
            revenue,
            CAST(NULL AS NUMERIC) AS post_click_revenue,
            CAST(NULL AS NUMERIC) AS post_impression_revenue,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("fct_linkedin__ad_conversion") }}

        INNER JOIN dim_platform
            ON dim_platform.platform = 'LinkedIn'

    ),
{% endif %}

{% if var('include_microsoft_ads', false) %}
    microsoft_ads AS (

        SELECT

            -- Platform
            dim_platform.platform_id,

            CAST(NULL AS BOOLEAN) AS is_direct_buy,

            -- Date
            event_date,

            -- Entity Hierarchy
            entity_hierarchy_id,

            -- Advertiser
            advertiser_id,

            -- Campaign
            campaign_id,

            -- Media Buy
            media_buy_id,

            -- Creative
            creative_id,

            -- Site
            'N/A' AS site_id,

            -- Device
            device_id,

            -- Conversion
            conversion_id,

            -- Currency
            currency,

            -- Exchange
            exchange_id,

            -- Platform Attributes
            'N/A' AS platform_attributes_id,

            -- Conversion Metrics
            conversions,
            CAST(NULL AS NUMERIC) AS conversions_value,
            CAST(NULL AS INTEGER) AS actions,
            CAST(NULL AS NUMERIC) AS all_conversions,
            CAST(NULL AS NUMERIC) AS all_conversions_value,
            CAST(NULL AS NUMERIC) AS cross_device_conversions,
            CAST(NULL AS NUMERIC) AS cross_device_conversions_value,
            CAST(NULL AS INTEGER) AS post_impression_conversions,
            CAST(NULL AS INTEGER) AS post_click_conversions,
            CAST(NULL AS INTEGER) AS segment_add_to_cart,
            CAST(NULL AS INTEGER) AS segment_purchase,
            CAST(NULL AS INTEGER) AS segment_view_content,
            CAST(NULL AS INTEGER) AS segment_omni_purchase,
            CAST(NULL AS INTEGER) AS segment_omni_add_to_cart,
            CAST(NULL AS NUMERIC) AS segment_add_to_cart_value,
            CAST(NULL AS NUMERIC) AS segment_purchase_value,
            CAST(NULL AS NUMERIC) AS segment_view_content_value,
            CAST(NULL AS NUMERIC) AS segment_omni_purchase_value,
            CAST(NULL AS NUMERIC) AS segment_omni_add_to_cart_value,
            CAST(NULL AS INTEGER) AS engaged_views,

            -- Revenue Metrics
            revenue,
            CAST(NULL AS NUMERIC) AS post_click_revenue,
            CAST(NULL AS NUMERIC) AS post_impression_revenue,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("fct_microsoft_ads__ad_conversion") }}

        INNER JOIN dim_platform
            ON dim_platform.platform = 'Microsoft Ads'

    ),
{% endif %}

{% if var('include_pinterest', false) %}
    pinterest AS (

        SELECT

            -- Platform
            dim_platform.platform_id,

            CAST(NULL AS BOOLEAN) AS is_direct_buy,

            -- Date
            event_date,

            -- Entity Hierarchy
            CAST(NULL AS STRING) AS entity_hierarchy_id,

            -- Advertiser
            advertiser_id,

            -- Campaign
            campaign_id,

            -- Media Buy
            media_buy_id,

            -- Creative
            creative_id,

            -- Site
            'N/A' AS site_id,

            -- Device
            'N/A' AS device_id,

            -- Conversion
            conversion_id,

            -- Currency
            CAST(NULL AS STRING) AS currency,

            -- Exchange
            'N/A' AS exchange_id,

            -- Platform Attributes
            'N/A' AS platform_attributes_id,

            -- Conversion Metrics
            conversions,
            CAST(NULL AS NUMERIC) AS conversions_value,
            CAST(NULL AS INTEGER) AS actions,
            CAST(NULL AS NUMERIC) AS all_conversions,
            CAST(NULL AS NUMERIC) AS all_conversions_value,
            CAST(NULL AS NUMERIC) AS cross_device_conversions,
            CAST(NULL AS NUMERIC) AS cross_device_conversions_value,
            post_view_conversions AS post_impression_conversions,
            post_click_conversions,
            CAST(NULL AS INTEGER) AS segment_add_to_cart,
            CAST(NULL AS INTEGER) AS segment_purchase,
            CAST(NULL AS INTEGER) AS segment_view_content,
            CAST(NULL AS INTEGER) AS segment_omni_purchase,
            CAST(NULL AS INTEGER) AS segment_omni_add_to_cart,
            CAST(NULL AS NUMERIC) AS segment_add_to_cart_value,
            CAST(NULL AS NUMERIC) AS segment_purchase_value,
            CAST(NULL AS NUMERIC) AS segment_view_content_value,
            CAST(NULL AS NUMERIC) AS segment_omni_purchase_value,
            CAST(NULL AS NUMERIC) AS segment_omni_add_to_cart_value,
            CAST(NULL AS INTEGER) AS engaged_views,

            -- Revenue Metrics
            revenue,
            post_click_revenue,
            post_view_revenue AS post_impression_revenue,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("fct_pinterest__ad_conversion") }}

        INNER JOIN dim_platform
            ON dim_platform.platform = 'Pinterest'

    ),
{% endif %}

{% if var('include_reddit', false) %}
    reddit AS (

        SELECT

            -- Platform
            dim_platform.platform_id,

            CAST(NULL AS BOOLEAN) AS is_direct_buy,

            -- Date
            event_date,

            -- Entity Hierarchy
            CAST(NULL AS STRING) AS entity_hierarchy_id,

            -- Advertiser
            advertiser_id,

            -- Campaign
            campaign_id,

            -- Media Buy
            media_buy_id,

            -- Creative
            creative_id,

            -- Site
            'N/A' AS site_id,

            -- Device
            'N/A' AS device_id,

            -- Conversion
            conversion_id,

            -- Currency
            currency,

            -- Exchange
            'N/A' AS exchange_id,

            -- Platform Attributes
            'N/A' AS platform_attributes_id,

            -- Conversion Metrics
            conversions,
            CAST(NULL AS NUMERIC) AS conversions_value,
            CAST(NULL AS INTEGER) AS actions,
            CAST(NULL AS NUMERIC) AS all_conversions,
            CAST(NULL AS NUMERIC) AS all_conversions_value,
            CAST(NULL AS NUMERIC) AS cross_device_conversions,
            CAST(NULL AS NUMERIC) AS cross_device_conversions_value,
            CAST(NULL AS NUMERIC) AS post_impression_conversions,
            CAST(NULL AS NUMERIC) AS post_click_conversions,
            CAST(NULL AS INTEGER) AS segment_add_to_cart,
            CAST(NULL AS INTEGER) AS segment_purchase,
            CAST(NULL AS INTEGER) AS segment_view_content,
            CAST(NULL AS INTEGER) AS segment_omni_purchase,
            CAST(NULL AS INTEGER) AS segment_omni_add_to_cart,
            CAST(NULL AS NUMERIC) AS segment_add_to_cart_value,
            CAST(NULL AS NUMERIC) AS segment_purchase_value,
            CAST(NULL AS NUMERIC) AS segment_view_content_value,
            CAST(NULL AS NUMERIC) AS segment_omni_purchase_value,
            CAST(NULL AS NUMERIC) AS segment_omni_add_to_cart_value,
            CAST(NULL AS INTEGER) AS engaged_views,

            -- Revenue Metrics
            CAST(NULL AS NUMERIC) AS revenue,
            CAST(NULL AS NUMERIC) AS post_click_revenue,
            CAST(NULL AS NUMERIC) AS post_impression_revenue,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("fct_reddit__ad_conversion") }}

        INNER JOIN dim_platform
            ON dim_platform.platform = 'Reddit'
    ),
{% endif %}

{% if var('include_snapchat', false) %}
    snapchat AS (

        SELECT

            -- Platform
            dim_platform.platform_id,

            CAST(NULL AS BOOLEAN) AS is_direct_buy,

            -- Date
            event_date,

            -- Entity Hierarchy
            entity_hierarchy_id,

            -- Advertiser
            advertiser_id,

            -- Campaign
            campaign_id,

            -- Media Buy
            media_buy_id,

            -- Creative
            creative_id,

            -- Site
            'N/A' AS site_id,

            -- Device
            'N/A' AS device_id,

            -- Conversion
            conversion_id,

            -- Currency
            CAST(NULL AS STRING) AS currency,

            -- Exchange
            'N/A' AS exchange_id,

            -- Platform Attributes
            'N/A' AS platform_attributes_id,

            -- Conversion Metrics
            conversions,
            CAST(NULL AS NUMERIC) AS conversions_value,
            CAST(NULL AS INTEGER) AS actions,
            CAST(NULL AS NUMERIC) AS all_conversions,
            CAST(NULL AS NUMERIC) AS all_conversions_value,
            CAST(NULL AS NUMERIC) AS cross_device_conversions,
            CAST(NULL AS NUMERIC) AS cross_device_conversions_value,
            post_impression_conversions,
            post_click_conversions,
            CAST(NULL AS INTEGER) AS segment_add_to_cart,
            CAST(NULL AS INTEGER) AS segment_purchase,
            CAST(NULL AS INTEGER) AS segment_view_content,
            CAST(NULL AS INTEGER) AS segment_omni_purchase,
            CAST(NULL AS INTEGER) AS segment_omni_add_to_cart,
            CAST(NULL AS NUMERIC) AS segment_add_to_cart_value,
            CAST(NULL AS NUMERIC) AS segment_purchase_value,
            CAST(NULL AS NUMERIC) AS segment_view_content_value,
            CAST(NULL AS NUMERIC) AS segment_omni_purchase_value,
            CAST(NULL AS NUMERIC) AS segment_omni_add_to_cart_value,
            CAST(NULL AS INTEGER) AS engaged_views,

            -- Revenue Metrics
            CAST(NULL AS NUMERIC) AS revenue,
            CAST(NULL AS NUMERIC) AS post_click_revenue,
            CAST(NULL AS NUMERIC) AS post_impression_revenue,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("fct_snapchat__ad_conversion") }}

        INNER JOIN dim_platform
            ON dim_platform.platform = 'Snapchat'


    ),
{% endif %}

{% if var('include_google_cm360', false) %}
    google_cm360 AS (

        SELECT

            -- Platform
            dim_platform.platform_id,

            {{ is_direct_buy_logic(medium = 'dim_platform.medium', site_name = 'cm360_site_names.site_name') }} AS is_direct_buy,

            -- Date
            google_cm360__ad.event_date,

            -- Entity Hierarchy
            entity_hierarchy_id,

            -- Advertiser
            google_cm360__ad.advertiser_id,

            -- Campaign
            campaign_id,

            -- Media Buy
            google_cm360__ad.media_buy_id,

            -- Creative
            google_cm360__ad.creative_id,

            -- Site
            CAST(google_cm360__ad.site_id AS STRING) AS site_id,

            -- Device
            google_cm360__ad.device_id,

            -- Conversion
            google_cm360__ad.conversion_id,

            -- Currency
            google_cm360__ad.currency,

            -- Exchange
            'N/A' AS exchange_id,

            -- Platform Attributes
            'N/A' AS platform_attributes_id,

            -- Conversion Metrics
            google_cm360__ad.conversions,
            CAST(NULL AS NUMERIC) AS conversions_value,
            CAST(NULL AS INTEGER) AS actions,
            CAST(NULL AS NUMERIC) AS all_conversions,
            CAST(NULL AS NUMERIC) AS all_conversions_value,
            CAST(NULL AS NUMERIC) AS cross_device_conversions,
            CAST(NULL AS NUMERIC) AS cross_device_conversions_value,
            google_cm360__ad.post_impression_conversions,
            google_cm360__ad.post_click_conversions,
            CAST(NULL AS INTEGER) AS segment_add_to_cart,
            CAST(NULL AS INTEGER) AS segment_purchase,
            CAST(NULL AS INTEGER) AS segment_view_content,
            CAST(NULL AS INTEGER) AS segment_omni_purchase,
            CAST(NULL AS INTEGER) AS segment_omni_add_to_cart,
            CAST(NULL AS NUMERIC) AS segment_add_to_cart_value,
            CAST(NULL AS NUMERIC) AS segment_purchase_value,
            CAST(NULL AS NUMERIC) AS segment_view_content_value,
            CAST(NULL AS NUMERIC) AS segment_omni_purchase_value,
            CAST(NULL AS NUMERIC) AS segment_omni_add_to_cart_value,
            CAST(NULL AS INTEGER) AS engaged_views,

            -- Revenue Metrics
            google_cm360__ad.revenue,
            google_cm360__ad.post_click_revenue,
            google_cm360__ad.post_impression_revenue,

            -- Metadata
            google_cm360__ad.insertion_timestamp

        FROM {{ ref("fct_google_cm360__ad_conversion") }} google_cm360__ad

        INNER JOIN dim_platform
            ON dim_platform.platform = 'Google CM360'

        LEFT JOIN {{ ref("dim_google_cm360__site") }} cm360_site_names
            ON google_cm360__ad.site_id = cm360_site_names.site_id

    ),
{% endif %}

{% if var('include_google_dv360', false) %}
    google_dv360 AS (

        SELECT

            -- Platform
            dim_platform.platform_id,

            CAST(NULL AS BOOLEAN) AS is_direct_buy,

            -- Date
            event_date,

            -- Entity Hierarchy
            entity_hierarchy_id,

            -- Advertiser
            advertiser_id,

            -- Campaign
            campaign_id,

            -- Media Buy
            media_buy_id,

            -- Creative
            creative_id,

            -- Site
            'N/A' AS site_id,

            -- Device
            device_id,

            -- Conversion
            conversion_id,

            -- Currency
            currency,

            -- Exchange
            exchange_id,

            -- Platform Attributes
            'N/A' AS platform_attributes_id,

            -- Conversion Metrics
            SUM(conversions) AS conversions,
            CAST(NULL AS NUMERIC) AS conversions_value,
            CAST(NULL AS INTEGER) AS actions,
            CAST(NULL AS NUMERIC) AS all_conversions,
            CAST(NULL AS NUMERIC) AS all_conversions_value,
            CAST(NULL AS NUMERIC) AS cross_device_conversions,
            CAST(NULL AS NUMERIC) AS cross_device_conversions_value,
            SUM(post_impression_conversions) AS post_impression_conversions,
            SUM(post_click_conversions) AS post_click_conversions,
            CAST(NULL AS INTEGER) AS segment_add_to_cart,
            CAST(NULL AS INTEGER) AS segment_purchase,
            CAST(NULL AS INTEGER) AS segment_view_content,
            CAST(NULL AS INTEGER) AS segment_omni_purchase,
            CAST(NULL AS INTEGER) AS segment_omni_add_to_cart,
            CAST(NULL AS NUMERIC) AS segment_add_to_cart_value,
            CAST(NULL AS NUMERIC) AS segment_purchase_value,
            CAST(NULL AS NUMERIC) AS segment_view_content_value,
            CAST(NULL AS NUMERIC) AS segment_omni_purchase_value,
            CAST(NULL AS NUMERIC) AS segment_omni_add_to_cart_value,
            CAST(NULL AS INTEGER) AS engaged_views,

            -- Revenue Metrics
            SUM(revenue) AS revenue,
            CAST(NULL AS NUMERIC) AS post_click_revenue,
            CAST(NULL AS NUMERIC) AS post_impression_revenue,

            -- Metadata
            MAX(insertion_timestamp) AS insertion_timestamp

        FROM {{ ref("fct_google_dv360__ad_conversion") }}

        INNER JOIN dim_platform
            ON dim_platform.platform = 'Google DV360'

        WHERE
            1 = 1

        {{- dv360_youtube_trueview_exclusion() }}

        {{ dbt_measure_utils.group_by (n = 14) }}

    ),
{% endif %}

{% if var('include_google_dv360_youtube', false) %}
    google_dv360_youtube AS (

        SELECT

            -- Platform
            dim_platform.platform_id,

            CAST(NULL AS BOOLEAN) AS is_direct_buy,

            -- Date
            event_date,

            -- Entity Hierarchy
            CAST(NULL AS STRING) AS entity_hierarchy_id,

            -- Advertiser
            advertiser_id,

            -- Campaign
            campaign_id,

            -- Media Buy
            media_buy_id,

            -- Creative
            video_id AS creative_id,

            -- Site
            'N/A' AS site_id,

            -- Device
            'N/A' AS device_id,

            -- Conversion
            'N/A' AS conversion_id,

            -- Currency
            currency,

            -- Exchange
            'N/A' AS exchange_id,

            -- Platform Attributes
            'N/A' AS platform_attributes_id,

            -- Conversion Metrics
            SUM(conversions) AS conversions,
            CAST(NULL AS NUMERIC) AS conversions_value,
            CAST(NULL AS INTEGER) AS actions,
            CAST(NULL AS NUMERIC) AS all_conversions,
            CAST(NULL AS NUMERIC) AS all_conversions_value,
            CAST(NULL AS NUMERIC) AS cross_device_conversions,
            CAST(NULL AS NUMERIC) AS cross_device_conversions_value,
            SUM(post_impression_conversions) AS post_impression_conversions,
            CAST(NULL AS INTEGER) AS post_click_conversions,
            CAST(NULL AS INTEGER) AS segment_add_to_cart,
            CAST(NULL AS INTEGER) AS segment_purchase,
            CAST(NULL AS INTEGER) AS segment_view_content,
            CAST(NULL AS INTEGER) AS segment_omni_purchase,
            CAST(NULL AS INTEGER) AS segment_omni_add_to_cart,
            CAST(NULL AS NUMERIC) AS segment_add_to_cart_value,
            CAST(NULL AS NUMERIC) AS segment_purchase_value,
            CAST(NULL AS NUMERIC) AS segment_view_content_value,
            CAST(NULL AS NUMERIC) AS segment_omni_purchase_value,
            CAST(NULL AS NUMERIC) AS segment_omni_add_to_cart_value,
            CAST(NULL AS INTEGER) AS engaged_views,

            -- Revenue Metrics
            CAST(NULL AS NUMERIC) AS revenue,
            CAST(NULL AS NUMERIC) AS post_click_revenue,
            CAST(NULL AS NUMERIC) AS post_impression_revenue,

            -- Metadata
            MAX(insertion_timestamp) AS insertion_timestamp

        FROM {{ ref("fct_google_dv360_youtube__adgroup") }}

        INNER JOIN dim_platform
            ON dim_platform.platform = 'YouTube DV360'

        {{ dbt_measure_utils.group_by (n = 14) }}

    ),
{% endif %}

{% if var('include_google_sa360', false) %}
    google_sa360 AS (

        SELECT

            -- Platform
            dim_platform.platform_id,

            CAST(NULL AS BOOLEAN) AS is_direct_buy,

            -- Date
            event_date,

            -- Entity Hierarchy
            entity_hierarchy_id,

            -- Advertiser
            advertiser_id,

            -- Campaign
            campaign_id,

            -- Media Buy
            media_buy_id,

            -- Creative
            creative_id,

            -- Site
            site_id,

            -- Device
            device_id,

            -- Conversion
            conversion_id,

            -- Currency
            currency,

            -- Exchange
            'N/A' AS exchange_id,

            -- Platform Attributes
            'N/A' AS platform_attributes_id,

            -- Conversion Metrics
            CAST(NULL AS NUMERIC) AS conversions,
            CAST(NULL AS NUMERIC) AS conversions_value,
            CAST(NULL AS INTEGER) AS actions,
            all_conversions,
            CAST(NULL AS NUMERIC) AS all_conversions_value,
            cross_device_conversions,
            cross_device_conversions_value,
            post_impression_conversions,
            CAST(NULL AS INTEGER) AS post_click_conversions,
            CAST(NULL AS INTEGER) AS segment_add_to_cart,
            CAST(NULL AS INTEGER) AS segment_purchase,
            CAST(NULL AS INTEGER) AS segment_view_content,
            CAST(NULL AS INTEGER) AS segment_omni_purchase,
            CAST(NULL AS INTEGER) AS segment_omni_add_to_cart,
            CAST(NULL AS NUMERIC) AS segment_add_to_cart_value,
            CAST(NULL AS NUMERIC) AS segment_purchase_value,
            CAST(NULL AS NUMERIC) AS segment_view_content_value,
            CAST(NULL AS NUMERIC) AS segment_omni_purchase_value,
            CAST(NULL AS NUMERIC) AS segment_omni_add_to_cart_value,
            CAST(NULL AS INTEGER) AS engaged_views,

            -- Revenue Metrics
            revenue,
            CAST(NULL AS NUMERIC) AS post_click_revenue,
            CAST(NULL AS NUMERIC) AS post_impression_revenue,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("fct_google_sa360__ad_conversion") }}

        INNER JOIN dim_platform
            ON dim_platform.platform = 'Google SA360'
        WHERE
            1 = 1
            {{- sa360_site_exclusions(google_ads_table=google_ads_table, microsoft_ads_table=microsoft_ads_table) }}
    ),
{% endif %}

{% if var('include_xandr', false) %}
    xandr AS (

        SELECT

            -- Platform
            dim_platform.platform_id,

            CAST(NULL AS BOOLEAN) AS is_direct_buy,

            -- Date
            event_date,

            -- Entity Hierarchy
            CAST(NULL AS STRING) AS entity_hierarchy_id,

            -- Advertiser
            advertiser_id,

            -- Campaign
            campaign_id,

            -- Media Buy
            media_buy_id,

            -- Creative
            creative_id,

            -- Site
            'N/A' AS site_id,

            -- Device
            'N/A' AS device_id,

            -- Conversion
            conversion_id,

            -- Currency
            currency,

            -- Exchange
            'N/A' AS exchange_id,

            -- Platform Attributes
            'N/A' AS platform_attributes_id,

            -- Conversion Metrics
            SUM(conversions) AS conversions,
            CAST(NULL AS NUMERIC) AS conversions_value,
            CAST(NULL AS INTEGER) AS actions,
            CAST(NULL AS NUMERIC) AS all_conversions,
            CAST(NULL AS NUMERIC) AS all_conversions_value,
            CAST(NULL AS NUMERIC) AS cross_device_conversions,
            CAST(NULL AS NUMERIC) AS cross_device_conversions_value,
            SUM(post_impression_conversions) AS post_impression_conversions,
            SUM(post_click_conversions) AS post_click_conversions,
            CAST(NULL AS INTEGER) AS segment_add_to_cart,
            CAST(NULL AS INTEGER) AS segment_purchase,
            CAST(NULL AS INTEGER) AS segment_view_content,
            CAST(NULL AS INTEGER) AS segment_omni_purchase,
            CAST(NULL AS INTEGER) AS segment_omni_add_to_cart,
            CAST(NULL AS NUMERIC) AS segment_add_to_cart_value,
            CAST(NULL AS NUMERIC) AS segment_purchase_value,
            CAST(NULL AS NUMERIC) AS segment_view_content_value,
            CAST(NULL AS NUMERIC) AS segment_omni_purchase_value,
            CAST(NULL AS NUMERIC) AS segment_omni_add_to_cart_value,
            CAST(NULL AS INTEGER) AS engaged_views,

            -- Revenue Metrics
            SUM(revenue) AS revenue,
            SUM(post_click_revenue) AS post_click_revenue,
            SUM(post_impression_revenue) AS post_impression_revenue,

            -- Metadata
            MAX(insertion_timestamp) AS insertion_timestamp

        FROM {{ ref("fct_xandr__ad_conversion") }}

        INNER JOIN dim_platform
            ON dim_platform.platform = 'Xandr'

        {{ dbt_measure_utils.group_by (n = 14) }}

    ),
{% endif %}

{% if var('include_tiktok', false) %}
    tiktok AS (

        SELECT

            -- Platform
            dim_platform.platform_id,

            CAST(NULL AS BOOLEAN) AS is_direct_buy,

            -- Date
            event_date,

            -- Entity Hierarchy
            entity_hierarchy_id,

            -- Advertiser
            advertiser_id,

            -- Campaign
            campaign_id,

            -- Media Buy
            media_buy_id,

            -- Creative
            creative_id,

            -- Site
            'N/A' AS site_id,

            -- Device
            device_id,

            -- Conversion
            conversion_id,

            -- Currency
            currency,

            -- Exchange
            'N/A' AS exchange_id,

            -- Platform Attributes
            'N/A' AS platform_attributes_id,

            -- Conversion Metrics
            SUM(conversions) AS conversions,
            CAST(NULL AS NUMERIC) AS conversions_value,
            CAST(NULL AS INTEGER) AS actions,
            CAST(NULL AS NUMERIC) AS all_conversions,
            CAST(NULL AS NUMERIC) AS all_conversions_value,
            CAST(NULL AS NUMERIC) AS cross_device_conversions,
            CAST(NULL AS NUMERIC) AS cross_device_conversions_value,
            CAST(NULL AS INTEGER) AS post_impression_conversions,
            CAST(NULL AS INTEGER) AS post_click_conversions,
            CAST(NULL AS INTEGER) AS segment_add_to_cart,
            CAST(NULL AS INTEGER) AS segment_purchase,
            CAST(NULL AS INTEGER) AS segment_view_content,
            CAST(NULL AS INTEGER) AS segment_omni_purchase,
            CAST(NULL AS INTEGER) AS segment_omni_add_to_cart,
            CAST(NULL AS NUMERIC) AS segment_add_to_cart_value,
            CAST(NULL AS NUMERIC) AS segment_purchase_value,
            CAST(NULL AS NUMERIC) AS segment_view_content_value,
            CAST(NULL AS NUMERIC) AS segment_omni_purchase_value,
            CAST(NULL AS NUMERIC) AS segment_omni_add_to_cart_value,
            SUM(engaged_views) AS engaged_views,

            -- Revenue Metrics
            SUM(revenue) AS revenue,
            CAST(NULL AS NUMERIC) AS post_click_revenue,
            CAST(NULL AS NUMERIC) AS post_impression_revenue,

            -- Metadata
            MAX(insertion_timestamp) AS insertion_timestamp

        FROM {{ ref("fct_tiktok__ad_conversion") }}

        INNER JOIN dim_platform
            ON dim_platform.platform = 'TikTok'

        {{ dbt_measure_utils.group_by (n = 14) }}

    ),
{% endif %}

{% if var('include_twitter_ads', false) %}
    twitter_ads AS (

        SELECT

            -- Platform
            dim_platform.platform_id,

            CAST(NULL AS BOOLEAN) AS is_direct_buy,

            -- Date
            event_date,

            -- Entity Hierarchy
            CAST(NULL AS STRING) AS entity_hierarchy_id,

            -- Advertiser
            advertiser_id,

            -- Campaign
            campaign_id,

            -- Media Buy
            media_buy_id,

            -- Creative
            creative_id,

            -- Site
            'N/A' AS site_id,

            -- Device
            'N/A' AS device_id,

            -- Conversion
            conversion_id,

            -- Currency
            currency,

            -- Exchange
            'N/A' AS exchange_id,

            -- Platform Attributes
            'N/A' AS platform_attributes_id,

            -- Conversion Metrics
            SUM(conversions) AS conversions,
            CAST(NULL AS NUMERIC) AS conversions_value,
            CAST(NULL AS INTEGER) AS actions,
            CAST(NULL AS NUMERIC) AS all_conversions,
            CAST(NULL AS NUMERIC) AS all_conversions_value,
            CAST(NULL AS NUMERIC) AS cross_device_conversions,
            CAST(NULL AS NUMERIC) AS cross_device_conversions_value,
            SUM(post_view_conversions) AS post_impression_conversions,
            CAST(NULL AS INTEGER) AS post_click_conversions,
            CAST(NULL AS INTEGER) AS segment_add_to_cart,
            CAST(NULL AS INTEGER) AS segment_purchase,
            CAST(NULL AS INTEGER) AS segment_view_content,
            CAST(NULL AS INTEGER) AS segment_omni_purchase,
            CAST(NULL AS INTEGER) AS segment_omni_add_to_cart,
            CAST(NULL AS NUMERIC) AS segment_add_to_cart_value,
            CAST(NULL AS NUMERIC) AS segment_purchase_value,
            CAST(NULL AS NUMERIC) AS segment_view_content_value,
            CAST(NULL AS NUMERIC) AS segment_omni_purchase_value,
            CAST(NULL AS NUMERIC) AS segment_omni_add_to_cart_value,
            CAST(NULL AS INTEGER) AS engaged_views,

            -- Revenue Metrics
            SUM(revenue) AS revenue,
            CAST(NULL AS NUMERIC) AS post_click_revenue,
            CAST(NULL AS NUMERIC) AS post_impression_revenue,

            -- Metadata
            MAX(insertion_timestamp) AS insertion_timestamp

        FROM {{ ref("fct_twitter_ads__ad_conversion") }}

        INNER JOIN dim_platform
            ON dim_platform.platform = 'X'

        {{ dbt_measure_utils.group_by (n = 14) }}

    ),
{% endif %}

unioned AS (

    {{ union_ctes(ctes = enabled_packages) }}

),

filtered_nonzero_metrics AS (
    SELECT * FROM unioned
    WHERE {{ filter_if_all_null_or_zero([
        'conversions',
        'conversions_value',
        'actions',
        'all_conversions',
        'all_conversions_value',
        'cross_device_conversions',
        'cross_device_conversions_value',
        'post_impression_conversions',
        'post_click_conversions',
        'segment_add_to_cart',
        'segment_purchase',
        'segment_view_content',
        'segment_omni_purchase',
        'segment_omni_add_to_cart',
        'segment_add_to_cart_value',
        'segment_purchase_value',
        'segment_view_content_value',
        'segment_omni_purchase_value',
        'segment_omni_add_to_cart_value',
        'engaged_views',
        'revenue',
        'post_click_revenue',
        'post_impression_revenue'
    ]) }}
),

add_fx_metrics AS (

        SELECT

            -- Platform
            fct.platform_id,

            fct.is_direct_buy,

            -- Date
            fct.event_date,

            -- Entity Hierarchy
            fct.entity_hierarchy_id,

            -- Advertiser
            fct.advertiser_id,

            -- Campaign
            fct.campaign_id,

            -- Media Buy
            fct.media_buy_id,

            -- Creative
            fct.creative_id,

            -- Site
            fct.site_id,

            -- Device
            fct.device_id,

            -- Conversion
            fct.conversion_id,

            -- Exchange
            fct.exchange_id,

            -- Platform Attributes
            fct.platform_attributes_id,

            -- Currency, Financial and Conversion Metrics
            fct.currency AS currency_local,
            dim_fx.target_currency AS currency_base,

            fct.revenue AS revenue_local,
            SAFE_DIVIDE(fct.revenue, dim_fx.exchange_rate) AS revenue_base,

            fct.post_click_conversions,
            fct.post_click_revenue AS post_click_revenue_local,
            SAFE_DIVIDE(fct.post_click_revenue, dim_fx.exchange_rate) AS post_click_revenue_base,

            fct.post_impression_conversions,
            fct.post_impression_revenue AS post_impression_revenue_local,
            SAFE_DIVIDE(fct.post_impression_revenue, dim_fx.exchange_rate) AS post_impression_revenue_base,

            fct.conversions,
            fct.conversions_value AS conversions_value_local,
            SAFE_DIVIDE(fct.conversions_value, dim_fx.exchange_rate) AS conversions_value_base,

            fct.actions,

            fct.all_conversions,
            fct.all_conversions_value AS all_conversions_value_local,
            SAFE_DIVIDE(fct.all_conversions_value, dim_fx.exchange_rate) AS all_conversions_value_base,

            fct.cross_device_conversions,
            fct.cross_device_conversions_value AS cross_device_conversions_value_local,
            SAFE_DIVIDE(fct.cross_device_conversions_value, dim_fx.exchange_rate) AS cross_device_conversions_value_base,

            fct.segment_add_to_cart,
            fct.segment_add_to_cart_value AS segment_add_to_cart_value_local,
            SAFE_DIVIDE(fct.segment_add_to_cart_value, dim_fx.exchange_rate) AS segment_add_to_cart_value_base,

            fct.segment_purchase,
            fct.segment_purchase_value AS segment_purchase_value_local,
            SAFE_DIVIDE(fct.segment_purchase_value, dim_fx.exchange_rate) AS segment_purchase_value_base,

            fct.segment_view_content,
            fct.segment_view_content_value AS segment_view_content_value_local,
            SAFE_DIVIDE(fct.segment_view_content_value, dim_fx.exchange_rate) AS segment_view_content_value_base,

            fct.segment_omni_purchase,
            fct.segment_omni_purchase_value AS segment_omni_purchase_value_local,
            SAFE_DIVIDE(fct.segment_omni_purchase_value, dim_fx.exchange_rate) AS segment_omni_purchase_value_base,

            fct.segment_omni_add_to_cart,
            fct.segment_omni_add_to_cart_value AS segment_omni_add_to_cart_value_local,
            SAFE_DIVIDE(fct.segment_omni_add_to_cart_value, dim_fx.exchange_rate) AS segment_omni_add_to_cart_value_base,

            fct.engaged_views,

            -- Metadata
            fct.insertion_timestamp

    FROM filtered_nonzero_metrics fct

    LEFT JOIN {{ ref('dim_exchange_rate') }} AS dim_fx
        ON
            dim_fx.target_currency = '{{ var('base_currency', 'USD') }}'
            AND fct.currency = dim_fx.source_currency
            AND fct.event_date >= dim_fx.valid_from
            AND fct.event_date < dim_fx.valid_to
)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
        'platform_id',
        'event_date',
        'advertiser_id',
        'campaign_id',
        'media_buy_id',
        'creative_id',
        'site_id',
        'device_id',
        'conversion_id',
        'currency_local',
        'exchange_id',
        'platform_attributes_id'
    ]) }} AS unique_identifier_key,
    *
FROM add_fx_metrics
