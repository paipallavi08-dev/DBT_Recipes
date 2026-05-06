{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = 'staging',
        tags = ["staging", "ias"],
        enabled = var('include_ias', false)
    )
}}

WITH

source AS (
    SELECT
        *,
        _TABLE_SUFFIX AS table_suffix
    FROM {{ source('raw_ias', 'raw_ias_performance-report_*') }}
    WHERE
        1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'date') }}
),

transformations AS (

    SELECT

        -- Date
        CAST(date AS DATE) AS event_date,

        -- campaign Advertiser
        CAST(team_id AS STRING) AS advertiser_id,
        CAST(team_name AS STRING) AS advertiser_name,

        -- Campaign
        CAST(campaign_id AS STRING) AS campaign_id,
        CAST(campaign AS STRING) AS campaign_name,
        CAST(start_date AS DATE) AS campaign_start_date,
        CAST(end_date AS DATE) AS campaign_end_date,

        -- Media Buy
        CAST(ias_placement_id AS STRING) AS media_buy_id,
        CAST(placement AS STRING) AS media_buy_name,
        CAST(format AS STRING) AS media_buy_format,

        -- Site
        CAST(media_partner_id AS STRING) AS site_id,
        CAST(media_partner AS STRING) AS site_name,

        -- DSP
        CAST(dsp_id AS STRING) AS dsp_id,
        CAST(dsp_name AS STRING) AS dsp_name,
        CAST(dsp_campaign_id AS STRING) AS dsp_campaign_id,
        CAST(dsp_campaign_name AS STRING) AS dsp_campaign_name,
        CAST(dsp_placement__line_item__id AS STRING) AS dsp_placement_line_item_id,
        CAST(dsp_placement__line_item__name AS STRING) AS dsp_placement_line_item_name,
        CAST(dsp_publisher_id AS STRING) AS dsp_publisher_id,
        CAST(dsp_publisher_name AS STRING) AS dsp_publisher_name,

        -- Exchange
        CAST(channel__exchange__id AS STRING) AS exchange_id,
        CAST(channel__exchange__name AS STRING) AS exchange_name,

        -- Placement
        CAST(ad_server_placement_id AS STRING) AS ad_server_placement_id,

        -- Device
        {{ dbt_measure_utils.generate_surrogate_key(['device']) }} AS device_id,
        CAST(device AS STRING) AS device_category,

        -- Dimensions
        CAST(environment AS STRING) AS environment,
        CAST(external_id AS STRING) AS external_id,
        CAST(deal__pmp__id AS STRING) AS deal_pmp_id,
        CAST(deal__pmp__name AS STRING) AS deal_pmp_name,

        -- Measures
        COALESCE(CAST(total_tracked_ads AS INTEGER), 0) AS tracked_ads,
        COALESCE(CAST(measured_ads AS INTEGER), 0) AS measured_ads,
        COALESCE(CAST(blocked_ads AS INTEGER), 0) AS brand_suitability_blocked_ads,
        COALESCE(CAST(invalid_traffic_ads AS INTEGER), 0) AS invalid_traffic_ads,
        COALESCE(CAST(general_invalid_traffic__givt__ads AS INTEGER), 0) AS general_invalid_traffic_givt_ads,
        COALESCE(CAST(hidden_ads__sivt_ AS INTEGER), 0) AS hidden_ads_sivt,
        COALESCE(CAST(total_eligible_ads_for_brand_safety AS INTEGER), 0) AS eligible_ads_for_brand_safety,
        COALESCE(CAST(eligible_ads_for_quality_impressions AS INTEGER), 0) AS eligible_ads_for_quality_impressions,
        COALESCE(CAST(passed_ads AS INTEGER), 0) AS passed_ads,
        COALESCE(CAST(brand_suitability_failed_ads AS INTEGER), 0) AS brand_suitability_failed_ads,
        COALESCE(CAST(measured_impressions AS INTEGER), 0) AS measured_impressions,
        COALESCE(CAST(quality_impressions AS INTEGER), 0) AS quality_impressions,
        COALESCE(CAST(total_net_impressions AS INTEGER), 0) AS impressions,
        COALESCE(CAST(viewable_impressions AS INTEGER), 0) AS impressions_viewable,
        COALESCE(CAST(out_of_geo_ads AS NUMERIC), 0) AS out_of_geo_ads,
        COALESCE(CAST(eligible_ads_for_invalid_traffic_detection AS INTEGER), 0)
            AS eligible_ads_for_invalid_traffic_detection,
        COALESCE(CAST(valid_traffic AS INTEGER), 0) AS valid_traffic,
        COALESCE(CAST(invalid_traffic AS INTEGER), 0) AS invalid_traffic,
        COALESCE(CAST(invalid_traffic_rate AS NUMERIC), 0) AS invalid_traffic_rate,

        -- Metadata
        table_suffix AS table_suffix

    FROM source

)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
            'event_date',
            'advertiser_id',
            'campaign_id',
            'media_buy_id',
            'media_buy_format',
            'dsp_id',
            'dsp_campaign_id',
            'dsp_placement_line_item_id',
            'dsp_publisher_id',
            'exchange_id',
            'ad_server_placement_id',
            'environment',
            'external_id',
            'deal_pmp_id',
            'device_id',
            'site_id',
            'table_suffix'
    ]) }} AS unique_identifier_key,
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp
FROM transformations
