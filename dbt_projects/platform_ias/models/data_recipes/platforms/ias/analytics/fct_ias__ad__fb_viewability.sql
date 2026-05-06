{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = 'analytics',
        tags = ["analytics", "ias"],
        enabled = var('include_ias', false)
    )
}}

WITH stg_ias__ad__fb_viewability AS (
    SELECT * FROM {{ ref('stg_ias__ad__fb_viewability') }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'event_date') }}
),

dedup_ias__ad__fb_viewability AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                event_date,
                advertiser_id,
                campaign_id,
                media_buy_id,
                meta_creative_id,
                creative_id,
                ias_placement_id,
                environment,
                device_id
            ORDER BY event_date DESC
        ) AS row_num
    FROM stg_ias__ad__fb_viewability
    QUALIFY row_num = 1
),

aggregated_ias__ad__fb_viewability AS (
    SELECT
        event_date,
        advertiser_id,
        campaign_id,
        meta_campaign_id,
        media_buy_id,
        creative_id,
        meta_creative_id,
        ias_placement_id,
        device_id,

        -- Metrics
        SUM(impressions) AS impressions,
        SUM(base_impressions) AS base_impressions,
        SUM(impressions_2_seconds) AS impressions_2_seconds,
        SUM(impressions_measurable_duration) AS impressions_measurable_duration,
        SUM(on_screen_50_perc) AS on_screen_50_perc,
        SUM(tracked_ads) AS tracked_ads,

        -- Metadata
        MAX(insertion_timestamp) AS insertion_timestamp

    FROM dedup_ias__ad__fb_viewability
    {{ dbt_measure_utils.group_by (n = 9) }}
)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
        'event_date',
        'advertiser_id',
        'campaign_id',
        'media_buy_id',
        'meta_campaign_id',
        'creative_id',
        'meta_creative_id',
        'ias_placement_id',
        'device_id'
    ]) }} AS unique_identifier_key,
    *
FROM aggregated_ias__ad__fb_viewability
