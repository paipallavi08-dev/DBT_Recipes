{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = 'analytics',
        tags = ["analytics", "double_verify"],
        enabled = var('include_double_verify', false)
    )
}}

WITH staged_ad AS (
    SELECT *
    FROM {{ ref('stg_double_verify__ad') }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'event_date') }}
),

dedup_staged AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                event_date,
                advertiser_id,
                campaign_id,
                media_buy_id,
                creative_id,
                device_id
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM staged_ad
    QUALIFY row_num = 1
),

aggregated AS (
    SELECT
        event_date,
        advertiser_id,
        campaign_id,
        media_buy_id,
        creative_id,
        device_id,

        -- Metrics aggregated
        SUM(brand_suitability_incidents) AS brand_suitability_incidents,
        SUM(out_of_geo_incidents) AS out_of_geo_incidents,
        SUM(out_of_geo_blocks) AS out_of_geo_blocks,
        SUM(fraud_sivt_free_ads) AS fraud_sivt_free_ads,
        SUM(requests) AS requests,
        SUM(brand_suitable_ads) AS brand_suitable_ads,
        SUM(in_geo_ads) AS in_geo_ads,
        SUM(brand_suitability_blocked_ads) AS brand_suitability_blocked_ads,
        SUM(fraud_sivt_incidents) AS fraud_sivt_incidents,
        SUM(blocks) AS blocks,
        SUM(monitored_ads) AS monitored_ads,
        SUM(authentic_ads) AS authentic_ads,
        SUM(measured_impressions) AS measured_impressions,
        SUM(fraud_sivt_blocks) AS fraud_sivt_blocks,
        SUM(unique_incidents) AS unique_incidents,
        SUM(impressions_viewable) AS impressions_viewable,
        SUM(impressions_completed) AS completed_impressions,
        SUM(q1_completed_impressions) AS q1_completed_impressions,
        SUM(q2_completed_impressions) AS q2_completed_impressions,
        SUM(q3_completed_impressions) AS q3_completed_impressions,
        SUM(q4_impressions_viewable) AS q4_impressions_viewable,
        SUM(q1_impressions_viewable) AS q1_impressions_viewable,
        SUM(q2_impressions_viewable) AS q2_impressions_viewable,
        SUM(q3_impressions_viewable) AS q3_impressions_viewable,
        SUM(total_time_hr_authentic_impressions_viewable) AS total_time_hr_authentic_impressions_viewable,
        SUM(total_time_hr_impressions_viewable) AS total_time_hr_impressions_viewable,

        -- Metadata
        MAX(insertion_timestamp) AS insertion_timestamp

    FROM dedup_staged
    {{ dbt_measure_utils.group_by(n=6) }}
)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
        'event_date',
        'advertiser_id',
        'campaign_id',
        'media_buy_id',
        'creative_id',
        'device_id'
    ]) }} AS unique_identifier_key,
    *
FROM aggregated
