{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        tags = ["analytics", "line_ads"],
        schema = 'analytics',
        enabled = var('include_line_ads', false)
    )
}}

WITH staged_line_ads__ads AS (
    SELECT * FROM {{ ref('stg_line_ads__ad') }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'event_date') }}
),

dedup_stg_line_ads__ad AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                event_date,
                advertiser_id,
                campaign_id,
                media_buy_id,
                creative_id
            ORDER BY event_date DESC
        ) AS row_num
    FROM staged_line_ads__ads
    QUALIFY row_num = 1
),

aggregated_line_ads__ad AS (
    SELECT

        -- Date
        event_date,

        -- Advertiser
        advertiser_id,

        -- Campaign
        campaign_id,

        -- Media Buy
        media_buy_id,

        -- Creative
        creative_id,

        -- Currency and Cost Metrics
        currency,
        costs,

        -- Delivery Metrics
        clicks,
        impressions,

        -- Conversion Metrics
        purchases,
        cv_purchased,
        conversions,

        -- Video Metrics
        video_completions,
        video_completions_25_perc,
        video_completions_50_perc,
        video_completions_75_perc,

        -- Metadata
        insertion_timestamp

    FROM dedup_stg_line_ads__ad

)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
        'event_date',
        'advertiser_id',
        'campaign_id',
        'media_buy_id',
        'creative_id'
    ]) }} AS unique_identifier_key,
    *
FROM aggregated_line_ads__ad
