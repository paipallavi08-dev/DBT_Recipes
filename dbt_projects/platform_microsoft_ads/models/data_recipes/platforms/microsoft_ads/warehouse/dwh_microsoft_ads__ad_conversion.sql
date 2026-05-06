{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = "warehouse",
        tags = ["warehouse", "microsoft_ads"],
        enabled = var('include_microsoft_ads', false)
    )
}}

-- This model consolidates ad-level and campaign-level data from microsoft Ads, with special handling for PMax campaigns

WITH stg_microsoft__ads_ads_conversion AS (
    -- Raw ad-level data from staging
    -- Includes performance metrics at the ad level
    SELECT * FROM {{ ref('stg_microsoft_ads__ad_conversion') }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'event_date') }}
),

stg_microsoft__ads_campaign_conversion AS (
    -- Raw campaign-level data from staging
    -- Includes performance metrics at the campaign level
    SELECT * FROM {{ ref('stg_microsoft_ads__campaign_conversion') }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'event_date') }}
),

dedup_stg_microsoft__ads_ads_conversion AS (
    -- Deduplicates ad-level data
    -- Uses ROW_NUMBER() with QUALIFY for efficient deduplication
    -- Partitions by key dimensions to ensure unique records
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                event_date,
                advertiser_id,
                campaign_id,
                media_buy_id,
                creative_id,
                device_id,
                exchange_id,
                conversion_id,
                currency
            ORDER BY event_date DESC
        ) AS row_num
    FROM stg_microsoft__ads_ads_conversion
    QUALIFY row_num = 1
),

dedup_stg_microsoft__ads_campaign_conversion AS (
    -- Deduplicates campaign-level data
    -- Similar to ad-level deduplication but with different partition keys
    -- Ensures we have unique campaign-level records
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                event_date,
                advertiser_id,
                campaign_id,
                device_id,
                exchange_id,
                conversion_id,
                currency
            ORDER BY event_date DESC
        ) AS row_num
    FROM stg_microsoft__ads_campaign_conversion
    QUALIFY row_num = 1
),

aggregated_microsoft__ads_ads_conversion AS (
    -- Aggregates ad-level metrics
    -- Groups by key dimensions to create a unified view
    -- Includes all relevant performance metrics
    SELECT
        event_date,

        -- Advertiser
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

        -- Exchange, Currency and Device
        exchange_id,
        exchange_name,
        currency,
        device_id,
        device_category,

        -- Conversion
        conversion_id,
        conversion_name,

        -- Performance metrics
        clicks,
        impressions,
        costs,
        revenue,
        revenue_total,
        conversions,
        conversions_total,
        position,

        -- Metadata
        insertion_timestamp

    FROM dedup_stg_microsoft__ads_ads_conversion
),

aggregated_microsoft__ads_campaign_conversion AS (
    -- Aggregates campaign-level metrics
    -- Special handling for PMax campaigns which don't have traditional ad structure
    -- Creates default values for ad and media buy dimensions
    SELECT
        event_date,

        -- Advertiser
        advertiser_id,
        advertiser_name,

        -- Campaign
        campaign_id,
        campaign_name,

        -- Default Media buy dimension for PMax campaigns
        'PMAX Campaign-Microsoft Cross-network-Default Media Buy' AS media_buy_id,
        'Default Media Buy' AS media_buy_name,

        -- Default Creative dimension for PMax campaigns
        'PMAX Campaign-Microsoft Cross-network-Default Ad' AS creative_id,
        'Default Ad' AS creative_name,

        -- Exchange, Currency and Device
        exchange_id,
        exchange_name,
        currency,
        device_id,
        device_category,

        -- Conversion
        conversion_id,
        conversion_name,

        -- Performance metrics
        SUM(clicks) AS clicks,
        SUM(impressions) AS impressions,
        SUM(costs) AS costs,
        SUM(revenue) AS revenue,
        SUM(revenue_total) AS revenue_total,
        SUM(conversions) AS conversions,
        SUM(conversions_total) AS conversions_total,
        SUM(position) AS position,

        -- Metadata
        MAX(insertion_timestamp) AS insertion_timestamp

    FROM dedup_stg_microsoft__ads_campaign_conversion
    {{ dbt_measure_utils.group_by (n = 16) }}
),

identify_anomalies AS (
    -- Identifies PMax campaigns that don't have corresponding ad-level data
    -- Uses concatenated campaign_id and event_date for efficient comparison
    -- This ensures we don't lose campaign-level data for PMax campaigns
    SELECT DISTINCT CONCAT(agg_ma_ad_cpn.campaign_id, agg_ma_ad_cpn.event_date) AS combined_field
    FROM aggregated_microsoft__ads_campaign_conversion AS agg_ma_ad_cpn
    WHERE
        1 = 1
        AND CONCAT(agg_ma_ad_cpn.campaign_id, agg_ma_ad_cpn.event_date) NOT IN (
            SELECT DISTINCT CONCAT(agg_ma_ad.campaign_id, agg_ma_ad.event_date)
            FROM aggregated_microsoft__ads_ads_conversion AS agg_ma_ad
        )
),

keep_campaign_anomalies AS (
    -- Preserves campaign-level data for identified PMax campaigns
    -- Joins with identified anomalies to ensure data completeness
    SELECT agg_ma_ad_cpn.*
    FROM aggregated_microsoft__ads_campaign_conversion AS agg_ma_ad_cpn
        INNER JOIN identify_anomalies AS ia
            ON
                CONCAT(
                    agg_ma_ad_cpn.campaign_id,
                    agg_ma_ad_cpn.event_date
                ) = ia.combined_field
),

unioned_data AS (
    -- Combines ad-level and PMax campaign data
    -- Ensures we have complete data for all campaign types
    SELECT * FROM aggregated_microsoft__ads_ads_conversion
    UNION ALL
    SELECT * FROM keep_campaign_anomalies
)

-- Final selection with surrogate key generation
-- The surrogate key ensures unique identification of records
-- Includes all dimensions and metrics from the unioned data
SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
        'event_date',
        'advertiser_id',
        'campaign_id',
        'media_buy_id',
        'creative_id',
        'exchange_id',
        'device_id',
        'conversion_id',
        'currency'
    ]) }} AS unique_identifier_key,
    *
FROM unioned_data
