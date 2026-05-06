{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = 'warehouse',
        tags = ["warehouse", "ttd"],
        enabled = var('include_ttd', false) 
    )
}}

WITH staged_ttd__ads AS (
    SELECT * FROM {{ ref("stg_ttd__ad") }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'event_date') }}
),

dedup_stg_ttd__ads AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                event_date,
                advertiser_id,
                campaign_id,
                creative_id,
                media_buy_id,
                device_make,
                device_model,
                device_type,
                currency
            ORDER BY event_date DESC
        ) AS row_num
    FROM staged_ttd__ads
    QUALIFY row_num = 1
),

aggregated_ttd__ads AS (
    SELECT
        event_date,
        advertiser_id,
        advertiser_name,
        campaign_id,
        campaign_name,
        creative_id,
        creative_name,
        media_buy_id,
        media_buy_name,
        media_buy_format,
        media_buy_type,
        creative_type,
        currency,
        SUM(clicks) AS clicks,
        SUM(costs) AS costs,
        SUM(media_cost_adv_currency) AS media_cost_adv_currency,
        SUM(media_cost_usd) AS media_cost_usd,
        SUM(data_cost_adv_currency) AS data_cost_adv_currency,
        SUM(data_cost_usd) AS data_cost_usd,
        SUM(additional_fee_cost_adv_currency) AS additional_fee_cost_adv_currency,
        SUM(additional_fee_cost_usd) AS additional_fee_cost_usd,
        SUM(fee_features_cost_adv_currency) AS fee_features_cost_adv_currency,
        SUM(fee_features_cost_usd) AS fee_features_cost_usd,
        SUM(partner_cost_adv_currency) AS partner_cost_adv_currency,
        SUM(partner_cost_usd) AS partner_cost_usd,
        SUM(ttd_cost_adv_currency) AS ttd_cost_adv_currency,
        SUM(ttd_cost_usd) AS ttd_cost_usd,
        SUM(impressions) AS impressions,
        SUM(booked_impressions) AS booked_impressions,
        SUM(video_completions_25_perc) AS video_completions_25_perc,
        SUM(video_completions_50_perc) AS video_completions_50_perc,
        SUM(video_completions_75_perc) AS video_completions_75_perc,
        SUM(video_completions) AS video_completions,
        SUM(video_mutes) AS video_mutes,
        SUM(video_unmutes) AS video_unmutes,
        SUM(video_views) AS video_views,
        SUM(video_pauses) AS video_pauses,
        SUM(video_starts) AS video_starts,
        SUM(video_plays) AS video_plays,
        MAX(insertion_timestamp) AS insertion_timestamp

    FROM dedup_stg_ttd__ads
    {{ dbt_measure_utils.group_by (n = 13) }}
)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
            'advertiser_id',
            'campaign_id',
            'creative_id',
            'media_buy_id',
            'currency',
            'event_date'
    ]) }} AS unique_identifier_key,
    *
FROM aggregated_ttd__ads
