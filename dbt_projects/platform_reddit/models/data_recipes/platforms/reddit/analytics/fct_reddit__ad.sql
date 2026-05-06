{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        tags = ["analytics", "reddit"],
        schema = 'analytics',
        enabled = var('include_reddit', false)
    )
}}

WITH staged_reddit__ad AS (
    SELECT * FROM {{ ref('stg_reddit__ad') }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'event_date') }}
),

dedup_stg_reddit__ad AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                event_date,
                advertiser_id,
                campaign_id,
                media_buy_id,
                creative_id,
                currency
            ORDER BY event_date DESC
        ) AS row_num
    FROM staged_reddit__ad
    QUALIFY row_num = 1
),

aggregated_reddit__ad AS (
    SELECT
        event_date,
        advertiser_id,
        campaign_id,
        media_buy_id,
        creative_id,
        currency,

        -- Cost Metrics
        costs,

        -- Delivery Metrics
        clicks,
        impressions,

        -- Video Metrics
        video_completions_25_perc,
        video_completions_50_perc,
        video_completions_75_perc,
        video_completions,
        video_starts,
        video_plays_expanded,
        video_viewable_impressions,

        -- Metadata
        insertion_timestamp

    FROM dedup_stg_reddit__ad

)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
            'event_date',
            'advertiser_id',
            'campaign_id',
            'media_buy_id',
            'creative_id',
            'currency'
    ]) }} AS unique_identifier_key,
    *
FROM aggregated_reddit__ad
