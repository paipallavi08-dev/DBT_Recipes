{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = 'analytics',
        tags = ["analytics", "ias"],
        enabled = var('include_ias', false)
    )
}}

WITH staged_ias__adgroup__verification AS (
    SELECT * FROM {{ ref('stg_ias__adgroup__verification') }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'event_date') }}
),

dedup_stg_ias__adgroup__verification AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                event_date,
                advertiser_id,
                campaign_id,
                media_buy_id,
                media_buy_format,
                dsp_id,
                dsp_campaign_id,
                dsp_placement_line_item_id,
                dsp_publisher_id,
                exchange_id,
                ad_server_placement_id,
                environment,
                external_id,
                deal_pmp_id,
                device_id,
                site_id
            ORDER BY event_date DESC
        ) AS row_num
    FROM staged_ias__adgroup__verification
    QUALIFY row_num = 1
),

aggregated_ias__adgroup__verification AS (
    SELECT
        event_date,
        advertiser_id,
        campaign_id,
        media_buy_id,
        media_buy_format,
        device_id,
        site_id,
        dsp_id,
        dsp_campaign_id,
        dsp_placement_line_item_id,
        dsp_publisher_id,
        exchange_id,
        ad_server_placement_id,

        -- Metrics
        SUM(tracked_ads) AS tracked_ads,
        SUM(measured_ads) AS measured_ads,
        SUM(eligible_ads_for_brand_safety) AS eligible_ads_for_brand_safety,
        SUM(eligible_ads_for_quality_impressions) AS eligible_ads_for_quality_impressions,
        SUM(quality_impressions) AS quality_impressions,
        SUM(impressions) AS impressions,
        SUM(impressions_viewable) AS impressions_viewable,
        SUM(eligible_ads_for_invalid_traffic_detection) AS eligible_ads_for_invalid_traffic_detection,
        SUM(valid_traffic) AS valid_traffic,
        SUM(passed_ads) AS passed_ads,
        SUM(out_of_geo_ads) AS out_of_geo_ads,
        SUM(brand_suitability_blocked_ads) AS brand_suitability_blocked_ads,
        SUM(invalid_traffic_ads) AS invalid_traffic_ads,
        SUM(general_invalid_traffic_givt_ads) AS general_invalid_traffic_givt_ads,
        SUM(hidden_ads_sivt) AS hidden_ads_sivt,
        SUM(brand_suitability_failed_ads) AS brand_suitability_failed_ads,
        SUM(measured_impressions) AS measured_impressions,
        SUM(invalid_traffic) AS invalid_traffic,
        SUM(invalid_traffic_rate) AS invalid_traffic_rate,
        ROUND(SAFE_DIVIDE(SUM(passed_ads), SUM(eligible_ads_for_brand_safety)), 2) AS brand_safety_perc,
        ROUND(SAFE_DIVIDE(SUM(out_of_geo_ads), SUM(eligible_ads_for_quality_impressions)), 2) AS in_geo_perc,
        ROUND(SAFE_DIVIDE(SUM(valid_traffic), SUM(eligible_ads_for_invalid_traffic_detection)), 2) AS valid_perc,
        ROUND(SAFE_DIVIDE(SUM(quality_impressions), SUM(eligible_ads_for_quality_impressions)), 2) AS iab_authentic_perc,
        ROUND(SAFE_DIVIDE(SUM(quality_impressions), SUM(eligible_ads_for_quality_impressions)), 2) AS gm_authentic_perc,
        ROUND(SAFE_DIVIDE(SUM(impressions_viewable), SUM(measured_ads)), 2) AS viewability_perc,
        ROUND(SAFE_DIVIDE(SUM(measured_ads), SUM(tracked_ads)), 2) AS ad_verification_measured_impressions_perc,
        ROUND(SAFE_DIVIDE(SUM(tracked_ads), SUM(impressions_viewable)), 2) AS ad_verification_measurable_impressions,

        -- Metadata
        MAX(insertion_timestamp) AS insertion_timestamp

    FROM dedup_stg_ias__adgroup__verification
    {{ dbt_measure_utils.group_by (n = 13) }}
)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
        'event_date',
        'advertiser_id',
        'campaign_id',
        'media_buy_id',
        'device_id',
        'site_id',
        'media_buy_format',
        'dsp_id',
        'dsp_campaign_id',
        'dsp_placement_line_item_id',
        'dsp_publisher_id',
        'exchange_id',
        'ad_server_placement_id'
    ]) }} AS unique_identifier_key,
    *
FROM aggregated_ias__adgroup__verification
