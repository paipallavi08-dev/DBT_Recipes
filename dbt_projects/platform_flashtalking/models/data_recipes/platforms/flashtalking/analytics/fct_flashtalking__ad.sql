{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = 'analytics',
        tags = ["analytics", "flashtalking"],
        enabled = var('include_flashtalking', false)
    )
}}

WITH stg_flashtalking__ad AS (
    SELECT * FROM {{ ref('stg_flashtalking__ad') }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'event_date') }}
),

dedup_stg_flashtalking__ad AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                event_date,
                advertiser_id,
                campaign_id,
                site_id,
                media_buy_id,
                creative_id
            ORDER BY event_date DESC
        ) AS row_num
    FROM stg_flashtalking__ad
    QUALIFY row_num = 1
),

aggregated_flashtalking__ad AS (
    SELECT

        event_date,

        -- Dimensions Reference
        advertiser_id,
        campaign_id,
        media_buy_id,
        site_id,
        creative_id,

        -- Dimensions
        country,

        -- Cost Metrics
        costs,

        -- Delivery Metrics
        clicks,
        impressions,
        impressions_booked,
        impressions_viewable,
        costs_booked,
        frequency,
        expansions,
        interactions,
        interaction_time,
        rich_media_clicks,
        rich_media_impressions,
        rich_media_interactive_impressions,

        -- Video Metrics
        video_starts,
        video_completions_25_perc,
        video_completions_50_perc,
        video_completions_75_perc,
        video_completions,

        -- Metadata
        insertion_timestamp

    FROM dedup_stg_flashtalking__ad

)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
        'event_date',
        'advertiser_id',
        'campaign_id',
        'site_id',
        'media_buy_id',
        'creative_id'
    ]) }} AS unique_identifier_key,
    *
FROM aggregated_flashtalking__ad
