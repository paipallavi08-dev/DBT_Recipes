{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "amazon_dsp"],
        enabled = var('include_amazon_dsp', false)
    )
}}

WITH stg_amazon_dsp__adgroup__segment AS (
    SELECT * FROM {{ ref('stg_amazon_dsp__adgroup__segment') }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'event_date') }}
),

dedup_stg_amazon_dsp__adgroup__segment AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                event_date,
                advertiser_id,
                campaign_id,
                media_buy_id,
                segment_id,
                segment_market_place_id,
                targeting_method
            ORDER BY event_date DESC
        ) AS row_num
    FROM stg_amazon_dsp__adgroup__segment
    QUALIFY row_num = 1
),

aggregated_amazon_dsp__adgroup__audience AS (
    SELECT

        event_date,

        advertiser_id,
        campaign_id,
        media_buy_id,
        segment_id,
        segment_market_place_id,
        targeting_method,

        -- Cost Metrics
        SUM(costs) AS costs,
        SUM(cpm) AS cpm,

        -- Delivery Metrics
        SUM(clicks) AS clicks,
        SUM(impressions) AS impressions,

        -- Video Metrics
        SUM(video_completions_25_perc) AS video_completions_25_perc,
        SUM(video_completions_50_perc) AS video_completions_50_perc,
        SUM(video_completions_75_perc) AS video_completions_75_perc,

        -- Conversions
        SUM(conversions) AS conversions,

        -- Metadata
        MAX(insertion_timestamp) AS insertion_timestamp

    FROM dedup_stg_amazon_dsp__adgroup__segment
    {{ dbt_measure_utils.group_by (n = 7) }}

)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
        'event_date',
        'advertiser_id',
        'campaign_id',
        'media_buy_id',
        'segment_id',
        'segment_market_place_id',
        'targeting_method'
    ]) }} AS unique_identifier_key,
    *
FROM aggregated_amazon_dsp__adgroup__audience
