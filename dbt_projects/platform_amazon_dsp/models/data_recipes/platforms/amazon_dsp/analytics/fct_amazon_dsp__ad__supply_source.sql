{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "amazon_dsp"],
        enabled = var('include_amazon_dsp', false)
    )
}}

WITH stg_amazon_dsp__ad__supply_source AS (
    SELECT * FROM {{ ref('stg_amazon_dsp__ad__supply_source') }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'event_date') }}
),

dedup_stg_amazon_dsp__ad__supply_source AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                event_date,
                advertiser_id,
                campaign_id,
                media_buy_id,
                creative_id,
                site_id,
                placement_id,
                supply_source,
                currency
            ORDER BY event_date DESC
        ) AS row_num
    FROM stg_amazon_dsp__ad__supply_source
    QUALIFY row_num = 1
),

aggregated_amazon_dsp__ad_inventory AS (
    SELECT

        event_date,

        advertiser_id,
        campaign_id,
        media_buy_id,
        creative_id,
        site_id,
        placement_id,
        supply_source,

        -- Currency & Cost Metrics
        currency,
        SUM(costs) AS costs,
        SUM(revenue) AS revenue,
        SUM(cpm) AS cpm,
        SUM(agency_fee) AS agency_fee,
        SUM(amazon_dsp_console_fee) AS amazon_dsp_console_fee,
        SUM(leads) AS leads,

        -- Delivery Metrics
        SUM(clicks) AS clicks,
        SUM(impressions) AS impressions,
        SUM(impressions_measurable) AS impressions_measurable,
        SUM(impressions_viewable) AS impressions_viewable,

        -- Video Metrics
        SUM(video_completions_25_perc) AS video_completions_25_perc,
        SUM(video_completions_50_perc) AS video_completions_50_perc,
        SUM(video_completions_75_perc) AS video_completions_75_perc,
        SUM(video_completions) AS video_completions,
        SUM(video_starts) AS video_starts,
        SUM(video_pauses) AS video_pauses,
        SUM(video_mutes) AS video_mutes,
        SUM(video_unmutes) AS video_unmutes,

        -- Conversions
        SUM(conversions) AS conversions,

        -- Metadata
        MAX(insertion_timestamp) AS insertion_timestamp

    FROM dedup_stg_amazon_dsp__ad__supply_source
    {{ dbt_measure_utils.group_by (n = 9) }}

)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
        'event_date',
        'advertiser_id',
        'campaign_id',
        'media_buy_id',
        'creative_id',
        'site_id',
        'placement_id',
        'supply_source',
        'currency'
    ]) }} AS unique_identifier_key,
    *
FROM aggregated_amazon_dsp__ad_inventory
