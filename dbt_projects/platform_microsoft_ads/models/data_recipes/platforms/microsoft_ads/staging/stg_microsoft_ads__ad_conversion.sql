{{ dbt_measure_utils.standardised_materialisation_config('incremental', 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = "staging",
        tags = ["staging", "microsoft_ads"],
        enabled = var('include_microsoft_ads', false)
    )
}}

WITH

source AS (
    SELECT
        *,
        _TABLE_SUFFIX AS table_suffix
    FROM {{ source('raw_microsoft_ads', 'raw_microsoft-ads_ad-performance_*') }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'timeperiod') }}
),

transformations AS (

    SELECT

        -- Date
        CAST(timeperiod AS DATE) AS event_date,

        -- Advertiser
        CAST(accountid AS STRING) AS advertiser_id,
        CAST(accountname AS STRING) AS advertiser_name,
        CAST(accountnumber AS STRING) AS account_number,
        CAST(accountstatus AS STRING) AS advertiser_status,

        -- Campaign
        CAST(campaignid AS STRING) AS campaign_id,
        CAST(campaignname AS STRING) AS campaign_name,
        CAST(campaigntype AS STRING) AS campaign_type,
        CAST(accountname AS STRING) AS campaign_category,
        CAST(goaltype AS STRING) AS campaign_goal_type,

        -- Media Buy
        CAST(adgroupid AS STRING) AS media_buy_id,
        CAST(adgroupname AS STRING) AS media_buy_name,
        CAST(adgroupstatus AS STRING) AS media_buy_status,

        -- Creative
        CAST(adid AS STRING) AS creative_id,
        CAST(adtitle AS STRING) AS creative_name,
        CAST(titlepart1 AS STRING) AS title_part_1,
        CAST(titlepart2 AS STRING) AS title_part_2,
        CAST(titlepart3 AS STRING) AS title_part_3,
        CAST(adtype AS STRING) AS creative_type,
        CAST(headline AS STRING) AS creative_headline,
        CAST(adlabels AS STRING) AS creative_label,

        -- Device
        {{ dbt_measure_utils.generate_surrogate_key(['devicetype']) }} AS device_id,
        CAST(devicetype AS STRING) AS device_category,

        -- Exchange
        {{ dbt_measure_utils.generate_surrogate_key(['network']) }} AS exchange_id,
        CAST(network AS STRING) AS exchange_name,

        -- Conversions
        {{ dbt_measure_utils.generate_surrogate_key(['goal']) }} AS conversion_id,
        CAST(goal AS STRING) AS conversion_name,
        CAST(goal AS STRING) AS conversion_category,  -- See JIRA Ticket MP-15095 for more details.

        -- Currency & Cost Metrics
        CAST(currencycode AS STRING) AS currency,
        COALESCE(CAST(spend AS NUMERIC), 0) AS costs,
        COALESCE(CAST(revenue AS NUMERIC), 0) AS revenue,
        COALESCE(CAST(allrevenue AS NUMERIC), 0) AS revenue_total,

        -- Delivery Metrics
        COALESCE(CAST(clicks AS INTEGER), 0) AS clicks,
        COALESCE(CAST(impressions AS INTEGER), 0) AS impressions,

        -- Conversion Metrics
        COALESCE(CAST(conversions AS NUMERIC), 0) AS conversions,
        COALESCE(CAST(allconversions AS INTEGER), 0) AS conversions_total,

        -- Search Metrics
        COALESCE(CAST(averageposition AS NUMERIC), 0) AS position,

        -- Metadata
        table_suffix AS table_suffix

    FROM source

)

SELECT

    {{ dbt_measure_utils.generate_surrogate_key([
            'event_date',
            'advertiser_id',
            'campaign_id',
            'media_buy_id',
            'creative_id',
            'device_id',
            'exchange_id',
            'conversion_id',
            'currency',
            'table_suffix'
        ]) }} AS unique_identifier_key,
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp

FROM transformations
