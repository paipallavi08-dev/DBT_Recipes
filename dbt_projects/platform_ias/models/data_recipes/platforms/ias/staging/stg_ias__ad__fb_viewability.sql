{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = 'staging',
        tags = ["staging", "ias"],
        enabled = var('include_ias', false)
    )
}}

WITH

source AS (
    SELECT
        *,
        _TABLE_SUFFIX AS table_suffix
    FROM {{ source('raw_ias', 'raw_ias_fb-viewability_*') }}
    WHERE
        1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'date') }}
),

transformations AS (

    SELECT

        -- Date
        CAST(date AS DATE) AS event_date,

        -- campaign Advertiser
        CAST(team_id AS STRING) AS advertiser_id,
        CAST(team_name AS STRING) AS advertiser_name,

        -- Campaign
        CAST(ias_campaign_id AS STRING) AS campaign_id,
        CAST(ias_campaign AS STRING) AS campaign_name,
        CAST(start_date AS DATE) AS campaign_start_date,
        CAST(end_date AS DATE) AS campaign_end_date,
        CAST(campaign_status AS STRING) AS campaign_status,
        CAST(meta_campaign_id AS STRING) AS meta_campaign_id,
        CAST(meta_campaign AS STRING) AS meta_campaign_name,

        -- Media Buy
        CAST(ad_set_id AS STRING) AS media_buy_id,
        CAST(ad_set AS STRING) AS media_buy_name,
        CAST(format AS STRING) AS media_buy_format,

        -- Ad
        CAST(ad_id AS STRING) AS meta_creative_id,
        CAST(ad AS STRING) AS meta_creative_name,

        -- Creative
        CAST(creative_id AS STRING) AS creative_id,
        CAST(creative AS STRING) AS creative_name,

        -- Placement
        {{ dbt_measure_utils.generate_surrogate_key(['placement']) }} AS ias_placement_id,
        CAST(placement AS STRING) AS ias_placement_name,

        -- Device
        {{ dbt_measure_utils.generate_surrogate_key(['device']) }} AS device_id,
        CAST(device AS STRING) AS device_category,

        -- Dimensions
        CAST(environment AS STRING) AS environment,

        -- Measures
        COALESCE(CAST(total_tracked_ads AS INTEGER), 0) AS tracked_ads,
        COALESCE(CAST(__suspicious AS INTEGER), 0) AS suspicious_ads,
        COALESCE(CAST(impressions_hash AS INTEGER), 0) AS impressions,
        COALESCE(CAST(impression_percent AS NUMERIC), 0) AS impression_perc,
        COALESCE(CAST(__base_impressions AS INTEGER), 0) AS base_impressions,
        COALESCE(CAST(____2s AS INTEGER), 0) AS impressions_2_seconds,
        COALESCE(CAST(__duration_measurable_imps AS INTEGER), 0) AS impressions_measurable_duration,
        COALESCE(CAST(__50__on_screen AS INTEGER), 0) AS on_screen_50_perc,
        COALESCE(CAST(__fully_on_screen AS INTEGER), 0) AS fully_on_screen,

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
            'meta_creative_id',
            'creative_id',
            'environment',
            'ias_placement_id',
            'device_id',
            'table_suffix'
    ]) }} AS unique_identifier_key,
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp
FROM transformations
