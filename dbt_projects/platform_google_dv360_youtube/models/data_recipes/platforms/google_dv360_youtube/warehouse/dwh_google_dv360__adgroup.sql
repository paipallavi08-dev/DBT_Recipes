{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = 'warehouse',
        tags = ["warehouse", "google_dv360_youtube"],
        enabled = var('include_google_dv360_youtube', false)
    )
}}

-- There is a requirement for a DWH Google DV360 table, as the DV360 Adverity connector only allows conversion metrics to be fetched in a separate datastream and can not be pulled along with the video metrics.
-- Therefore, 2 staging tables are created on top of the two source tables that are created by the DV360 connector. Both staging tables have same grain, hence can be combined in a single warehouse table.

WITH stg_google_dv360_youtube__adgroup__video AS (
    SELECT * FROM {{ ref('stg_google_dv360_youtube__adgroup__video') }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'event_date') }}
),

stg_google_dv360_youtube__adgroup__conversion AS (
    SELECT * FROM {{ ref('stg_google_dv360_youtube__adgroup__conversion') }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'event_date') }}
),

dedup_stg_google_dv360_youtube__adgroup__video AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                event_date,
                advertiser_id,
                campaign_id,
                media_buy_id,
                video_id,
                currency
            ORDER BY event_date DESC
        ) AS row_num
    FROM stg_google_dv360_youtube__adgroup__video
    QUALIFY row_num = 1
),

dedup_stg_google_dv360_youtube__adgroup__conversion AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                event_date,
                advertiser_id,
                campaign_id,
                media_buy_id,
                video_id,
                currency
            ORDER BY event_date DESC
        ) AS row_num
    FROM stg_google_dv360_youtube__adgroup__conversion
    QUALIFY row_num = 1
),

aggregated_google_dv360_youtube__adgroup__video AS (
    SELECT
        event_date,
        advertiser_id,
        campaign_id,
        media_buy_id,
        video_id,
        currency,

        -- Delivery Metrics
        SUM(clicks) AS clicks,
        SUM(impressions) AS impressions,

        -- Cost Metrics
        SUM(costs) AS costs,
        SUM(media_cost) AS media_cost,
        SUM(cpm_fee_1) AS cpm_fee_1,
        SUM(cpm_fee_2) AS cpm_fee_2,
        SUM(cpm_fee_3) AS cpm_fee_3,
        SUM(cpm_fee_4) AS cpm_fee_4,
        SUM(cpm_fee_5) AS cpm_fee_5,
        SUM(data_fees) AS data_fees,
        SUM(media_fee_1) AS media_fee_1,
        SUM(media_fee_2) AS media_fee_2,
        SUM(media_fee_3) AS media_fee_3,
        SUM(media_fee_4) AS media_fee_4,
        SUM(media_fee_5) AS media_fee_5,

        -- Video Metrics
        SUM(video_completions_25_perc) AS video_completions_25_perc,
        SUM(video_completions_50_perc) AS video_completions_50_perc,
        SUM(video_completions_75_perc) AS video_completions_75_perc,
        SUM(video_completions) AS video_completions,
        SUM(video_views) AS video_views,
        SUM(impressions) AS video_starts,
        SUM(impressions_viewable) AS impressions_viewable,
        SUM(impressions_measurable) AS impressions_measurable,

        -- Metadata
        MAX(insertion_timestamp) AS insertion_timestamp

    FROM dedup_stg_google_dv360_youtube__adgroup__video
    {{ dbt_measure_utils.group_by (n = 6) }}

),

aggregated_google_dv360_youtube__adgroup__conversion AS (
    SELECT
        event_date,
        advertiser_id,
        campaign_id,
        media_buy_id,
        video_id,
        currency,

        -- Conversion Metrics
        SUM(conversions) AS conversions,
        SUM(post_impression_conversions) AS post_impression_conversions,
        SUM(store_visit_conversions) AS store_visit_conversions,
        SUM(total_conversion_value) AS total_conversion_value,

        -- Metadata
        MAX(insertion_timestamp) AS insertion_timestamp

    FROM dedup_stg_google_dv360_youtube__adgroup__conversion
    {{ dbt_measure_utils.group_by (n = 6) }}

),

combined_metrics AS (
    SELECT
        -- Date
        COALESCE(video.event_date, conv.event_date) AS event_date,

        -- Advertiser
        COALESCE(video.advertiser_id, conv.advertiser_id) AS advertiser_id,

        -- Campaign
        COALESCE(video.campaign_id, conv.campaign_id) AS campaign_id,

        -- Media Buy
        COALESCE(video.media_buy_id, conv.media_buy_id) AS media_buy_id,

        -- Video
        COALESCE(video.video_id, conv.video_id) AS video_id,

        -- Currency
        COALESCE(video.currency, conv.currency) AS currency,

        -- Delivery Metrics
        COALESCE(video.clicks, 0) AS clicks,
        COALESCE(video.impressions, 0) AS impressions,

        -- Cost Metrics
        COALESCE(video.costs, 0) AS costs,
        COALESCE(video.media_cost, 0) AS media_cost,
        COALESCE(video.cpm_fee_1, 0) AS cpm_fee_1,
        COALESCE(video.cpm_fee_2, 0) AS cpm_fee_2,
        COALESCE(video.cpm_fee_3, 0) AS cpm_fee_3,
        COALESCE(video.cpm_fee_4, 0) AS cpm_fee_4,
        COALESCE(video.cpm_fee_5, 0) AS cpm_fee_5,
        COALESCE(video.data_fees, 0) AS data_fees,
        COALESCE(video.media_fee_1, 0) AS media_fee_1,
        COALESCE(video.media_fee_2, 0) AS media_fee_2,
        COALESCE(video.media_fee_3, 0) AS media_fee_3,
        COALESCE(video.media_fee_4, 0) AS media_fee_4,
        COALESCE(video.media_fee_5, 0) AS media_fee_5,

        -- Video Metrics
        COALESCE(video.video_completions_25_perc, 0) AS video_completions_25_perc,
        COALESCE(video.video_completions_50_perc, 0) AS video_completions_50_perc,
        COALESCE(video.video_completions_75_perc, 0) AS video_completions_75_perc,
        COALESCE(video.video_completions, 0) AS video_completions,
        COALESCE(video.video_views, 0) AS video_views,
        COALESCE(video.impressions, 0) AS video_starts,
        COALESCE(video.impressions_viewable, 0) AS impressions_viewable,
        COALESCE(video.impressions_measurable, 0) AS impressions_measurable,

        -- Conversion Metrics
        COALESCE(conv.conversions, 0) AS conversions,
        COALESCE(conv.post_impression_conversions, 0) AS post_impression_conversions,
        COALESCE(conv.store_visit_conversions, 0) AS store_visit_conversions,
        COALESCE(conv.total_conversion_value, 0) AS total_conversion_value,

        -- Metadata
        CURRENT_TIMESTAMP() AS insertion_timestamp

    FROM aggregated_google_dv360_youtube__adgroup__video AS video
        FULL OUTER JOIN aggregated_google_dv360_youtube__adgroup__conversion AS conv
            ON
                COALESCE(video.event_date, '1970-01-01') = COALESCE(conv.event_date, '1970-01-01')
                AND COALESCE(video.advertiser_id, '-1') = COALESCE(conv.advertiser_id, '-1')
                AND COALESCE(video.campaign_id, '-1') = COALESCE(conv.campaign_id, '-1')
                AND COALESCE(video.media_buy_id, '-1') = COALESCE(conv.media_buy_id, '-1')
                AND COALESCE(video.video_id, '-1') = COALESCE(conv.video_id, '-1')
                AND COALESCE(video.currency, 'UNKNOWN') = COALESCE(conv.currency, 'UNKNOWN')
)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
        'event_date',
        'advertiser_id',
        'campaign_id',
        'media_buy_id',
        'video_id',
        'currency'
    ]) }} AS unique_identifier_key,
    *
FROM combined_metrics
