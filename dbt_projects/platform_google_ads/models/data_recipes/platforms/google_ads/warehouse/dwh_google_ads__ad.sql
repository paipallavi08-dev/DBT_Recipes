{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = "warehouse",
        tags = ["warehouse", "google_ads"],
        enabled = var('include_google_ads', false)
    )
}}

-- This model consolidates ad-level and campaign-level data from Google Ads, with special handling for PMax campaigns


WITH stg_google__ads_ads AS (
    -- Raw ad-level data from staging
    -- Includes performance metrics at the ad level
    SELECT * FROM {{ ref('stg_google_ads__ad') }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'event_date') }}
),

stg_google__ads_campaign AS (
    -- Raw campaign-level data from staging
    -- Includes performance metrics at the campaign level
    SELECT * FROM {{ ref('stg_google_ads__campaign') }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'event_date') }}
),

dedup_stg_google__ads_ads AS (
    -- Deduplicates ad-level data
    -- Uses ROW_NUMBER() with QUALIFY for efficient deduplication
    -- Partitions by key dimensions to ensure unique records
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                event_date,
                campaign_id,
                media_buy_id,
                creative_id,
                exchange_id,
                device_id
            ORDER BY event_date DESC
        ) AS row_num
    FROM stg_google__ads_ads
    QUALIFY row_num = 1
),

dedup_stg_google__ads_campaign AS (
    -- Deduplicates campaign-level data
    -- Similar to ad-level deduplication but with different partition keys
    -- Ensures we have unique campaign-level records
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                event_date,
                campaign_id,
                exchange_id,
                device_id
            ORDER BY event_date DESC
        ) AS row_num
    FROM stg_google__ads_campaign
    QUALIFY row_num = 1
),

aggregated_google__ads_ads AS (
    -- Aggregates ad-level metrics
    -- Groups by key dimensions to create a unified view
    -- Includes all relevant performance metrics
    SELECT
        event_date,

        -- Advertiser dimensions
        advertiser_id,
        advertiser_name,

        -- Campaign dimensions
        campaign_id,
        campaign_name,

        -- Ad dimensions
        creative_id,
        creative_name,

        -- Media Buy dimensions
        media_buy_id,
        media_buy_name,

        -- Exchange and device dimensions
        exchange_id,
        exchange_name,
        currency,
        device_id,
        device_category,

        -- Performance metrics
        SUM(clicks) AS clicks,
        SUM(impressions) AS impressions,
        SUM(impressions_viewable) AS impressions_viewable,
        SUM(gmail_clicks_to_website) AS gmail_clicks_to_website,
        SUM(gmail_forwards) AS gmail_forwards,
        SUM(gmail_saves) AS gmail_saves,
        SUM(interactions) AS interactions,
        SUM(costs) AS costs,
        SUM(revenue) AS revenue,
        SUM(conversions) AS conversions,
        SUM(conversions_value) AS conversions_value,
        SUM(post_impression_conversions) AS post_impression_conversions,
        SUM(video_views) AS video_views,
        ROUND(SUM((video_views * video_completions_perc))) AS video_completions,

        -- Metadata
        MAX(insertion_timestamp) AS insertion_timestamp

    FROM dedup_stg_google__ads_ads
    {{ dbt_measure_utils.group_by (n = 14) }}
),

aggregated_google__ads_campaign AS (
    -- Aggregates campaign-level metrics
    -- Special handling for PMax campaigns which don't have traditional ad structure
    -- Creates default values for ad and media buy dimensions
    SELECT
        event_date,

        -- Advertiser dimensions
        advertiser_id,
        advertiser_name,

        -- Campaign dimensions
        campaign_id,
        campaign_name,

        -- Default ad dimensions for PMax campaigns
        'PMAX Campaign-Google Cross-network-Default Ad' AS creative_id,
        'Default Ad' AS creative_name,

        -- Default media buy dimensions for PMax campaigns
        'PMAX Campaign-Google Cross-network-Default Media Buy' AS media_buy_id,
        'Default Media Buy' AS media_buy_name,

        -- Exchange and device dimensions
        exchange_id,
        exchange_name,
        currency,
        device_id,
        device_category,

        -- Performance metrics
        SUM(clicks) AS clicks,
        SUM(impressions) AS impressions,
        SUM(impressions_viewable) AS impressions_viewable,
        SUM(gmail_clicks_to_website) AS gmail_clicks_to_website,
        SUM(gmail_forwards) AS gmail_forwards,
        SUM(gmail_saves) AS gmail_saves,
        SUM(interactions) AS interactions,
        SUM(costs) AS costs,
        SUM(revenue) AS revenue,
        SUM(conversions) AS conversions,
        SUM(conversions_value) AS conversions_value,
        SUM(post_impression_conversions) AS post_impression_conversions,
        SUM(video_views) AS video_views,
        ROUND(SUM((video_views * video_completions_perc))) AS video_completions,

        -- Metadata
        MAX(insertion_timestamp) AS insertion_timestamp

    FROM dedup_stg_google__ads_campaign
    {{ dbt_measure_utils.group_by (n = 14) }}
),

identify_anomalies AS (
    -- Identifies PMax campaigns that don't have corresponding ad-level data
    -- Uses concatenated campaign_id and event_date for efficient comparison
    -- This ensures we don't lose campaign-level data for PMax campaigns
    SELECT DISTINCT CONCAT(agg_ga_ad_cpn.campaign_id, agg_ga_ad_cpn.event_date) AS combined_field
    FROM aggregated_google__ads_campaign AS agg_ga_ad_cpn
    WHERE
        1 = 1
        AND CONCAT(agg_ga_ad_cpn.campaign_id, agg_ga_ad_cpn.event_date) NOT IN (
            SELECT DISTINCT CONCAT(agg_ga_ad.campaign_id, agg_ga_ad.event_date)
            FROM aggregated_google__ads_ads AS agg_ga_ad
        )
),

keep_campaign_anomalies AS (
    -- Preserves campaign-level data for identified PMax campaigns
    -- Joins with identified anomalies to ensure data completeness
    SELECT agg_ga_ad_cpn.*
    FROM aggregated_google__ads_campaign AS agg_ga_ad_cpn
        INNER JOIN identify_anomalies AS ia
            ON
                CONCAT(
                    agg_ga_ad_cpn.campaign_id,
                    agg_ga_ad_cpn.event_date
                ) = ia.combined_field
),

unioned_data AS (
    -- Combines ad-level and PMax campaign data
    -- Ensures we have complete data for all campaign types
    SELECT * FROM aggregated_google__ads_ads
    UNION ALL
    SELECT * FROM keep_campaign_anomalies
)

-- Final selection with surrogate key generation
-- The surrogate key ensures unique identification of records
-- Includes all dimensions and metrics from the unioned data
SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
        'event_date',
        'exchange_id',
        'device_id',
        'advertiser_id',
        'campaign_id',
        'media_buy_id',
        'creative_id'

    ]) }} AS unique_identifier_key,
    *
FROM unioned_data
