{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = 'analytics',
        tags = ["analytics", "adform"],
        enabled = var('include_adform', false)
    )
}}

WITH dwh_adform__ad AS (
    SELECT * FROM {{ ref('dwh_adform__ad') }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'event_date') }}
),

dedup_dwh_adform__ad AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                event_date,
                advertiser_id,
                campaign_id,
                media_buy_id,
                creative_id,
                creative_object_id,
                site_id,
                currency
            ORDER BY event_date DESC
        ) AS row_num
    FROM dwh_adform__ad
    QUALIFY row_num = 1
),

aggregated_adform__ad AS (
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

        -- Site
        site_id,

        -- Currency
        currency,

        -- Cost Metrics
        SUM(costs) AS costs,

        -- Delivery Metrics
        SUM(clicks) AS clicks,
        SUM(impressions) AS impressions,
        SUM(mouse_overs) AS mouse_overs,
        SUM(engagements) AS engagements,
        -- Video Metrics
        SUM(video_completions_25_perc) AS video_completions_25_perc,
        SUM(video_completions_50_perc) AS video_completions_50_perc,
        SUM(video_completions_75_perc) AS video_completions_75_perc,
        SUM(video_completions) AS video_completions,
        SUM(video_plays) AS video_plays,

        -- Viewability Metrics
        SUM(impressions_viewable) AS impressions_viewable,

        -- Metadata
        MAX(insertion_timestamp) AS insertion_timestamp

    FROM dedup_dwh_adform__ad
    {{ dbt_measure_utils.group_by (n = 7) }}

)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
        'event_date',
        'advertiser_id',
        'campaign_id',
        'media_buy_id',
        'creative_id',
        'site_id',
        'currency'
    ]) }} AS unique_identifier_key,
    *
FROM aggregated_adform__ad
