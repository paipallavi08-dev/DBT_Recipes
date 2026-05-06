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
    FROM {{ source('raw_microsoft_ads', 'raw_microsoft-ads_age-and-gender_*') }}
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

        -- Campaign
        CAST(campaignid AS STRING) AS campaign_id,
        CAST(campaignname AS STRING) AS campaign_name,

        -- Media Buy
        CAST(adgroupid AS STRING) AS media_buy_id,
        CAST(adgroupname AS STRING) AS media_buy_name,

        -- Demographics
        {{ dbt_measure_utils.generate_surrogate_key(['agegroup', 'gender']) }} AS platform_attributes_id,
        CAST(agegroup AS STRING) AS age,
        CAST(gender AS STRING) AS gender,

        -- Cost Metrics
        COALESCE(CAST(spend AS NUMERIC), 0) AS costs,
        COALESCE(CAST(revenue AS NUMERIC), 0) AS revenue,

        -- Delivery Metrics
        COALESCE(CAST(clicks AS INTEGER), 0) AS clicks,
        COALESCE(CAST(impressions AS INTEGER), 0) AS impressions,

        -- Conversion Metrics
        COALESCE(CAST(conversions AS NUMERIC), 0) AS conversions,

        -- Currency (default to EUR as Microsoft Ads doesn't provide in age-gender report)
        CAST('EUR' AS STRING) AS currency,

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
            'platform_attributes_id',
            'table_suffix'
        ]) }} AS unique_identifier_key,
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp

FROM transformations
