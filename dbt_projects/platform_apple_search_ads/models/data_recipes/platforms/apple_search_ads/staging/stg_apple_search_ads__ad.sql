{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = "staging",
        tags = ["staging", "apple_search_ads"],
        enabled = var('include_apple_search_ads', false)
    )
}}

WITH

source AS (
    SELECT
        *,
        _TABLE_SUFFIX AS table_suffix
    FROM {{ source('raw_apple_search_ads', 'raw_apple-search-ads_ad-performance_*') }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'date') }}
),

transformations AS (

    SELECT

        -- Date
        CAST(date AS DATE) AS event_date,

        -- Advertiser
        CAST(orgid AS STRING) AS advertiser_id,

        -- Campaign
        CAST(campaignid AS STRING) AS campaign_id,

        -- Media Buy
        CAST(adgroupid AS STRING) AS media_buy_id,

        -- Creative
        CAST(adid AS STRING) AS creative_id,
        CAST(adname AS STRING) AS creative_name,
        CAST(adservingstatereasons AS STRING) AS creative_serving_state,
        CAST(creativetype AS STRING) AS creative_type,

        -- Country & Language
        CAST(countryorregion AS STRING) AS country,
        CAST(language AS STRING) AS language,

        -- Currency & Cost Metrics
        CAST(localspend_currency AS STRING) AS currency,
        COALESCE(CAST(localspend_amount AS NUMERIC), 0) AS costs,

        -- Dimensions
        CAST(status AS STRING) AS status,
        CAST(displaystatus AS STRING) AS display_status,
        CAST(deleted AS STRING) AS is_deleted,
        CAST(TIMESTAMP(modificationtime) AS DATE) AS modification_date,
        CAST(TIMESTAMP(creationtime) AS DATE) AS creation_date,

        -- Delivery Metrics
        COALESCE(CAST(taps AS INTEGER), 0) AS clicks,
        COALESCE(CAST(impressions AS INTEGER), 0) AS impressions,
        COALESCE(CAST(tapinstalls AS INTEGER), 0) AS app_installs,
        COALESCE(CAST(latoninstalls AS INTEGER), 0) AS app_laton_installs,
        COALESCE(CAST(tapnewdownloads AS INTEGER), 0) AS app_new_downloads,
        COALESCE(CAST(tapredownloads AS INTEGER), 0) AS app_re_downloads,

        -- Conversion Metrics
        COALESCE(CAST(tapinstallrate AS NUMERIC), 0) AS conversion_rate,
        COALESCE(CAST(tapthroughrate AS NUMERIC), 0) AS tap_through_rate,
        COALESCE(CAST(viewinstalls AS NUMERIC), 0) AS post_impression_conversions,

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
        'country',
        'language',
        'currency',
        'table_suffix'
    ]) }} AS unique_identifier_key,
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp

FROM transformations
