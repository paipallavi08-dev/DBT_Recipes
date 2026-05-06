{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = 'analytics',
        tags = ["analytics", "double_verify"],
        enabled = var('include_double_verify', false)
    )
}}

WITH staged_youtube AS (
    SELECT *
    FROM {{ ref('stg_double_verify__adgroup__youtube') }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'event_date') }}
),

dedup_staged AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                event_date,
                account_id,
                advertiser_id,
                campaign_id,
                media_buy_id,
                device_id
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM staged_youtube
    QUALIFY row_num = 1
),

aggregated AS (
    SELECT
        event_date,
        account_id,
        advertiser_id,
        campaign_id,
        media_buy_id,
        device_id,

        -- Aggregate metrics using SUM
        SUM(audible_impressions) AS audible_impressions,
        SUM(authentic_impressions_viewable) AS authentic_impressions_viewable,
        SUM(fraud_sivt_free_ads) AS fraud_sivt_free_ads,
        SUM(audible_impressions_viewable) AS audible_impressions_viewable,
        SUM(fraud_sivt_incidents) AS fraud_sivt_incidents,
        SUM(monitored_ads) AS monitored_ads,
        SUM(authentic_ads) AS authentic_ads,
        SUM(impressions_viewable) AS impressions_viewable,
        SUM(brand_safe_ads) AS brand_safe_ads,
        SUM(viewability_measured_impressions) AS viewability_measured_impressions,
        SUM(q1_completed_and_impressions_viewable) AS q1_completed_and_impressions_viewable,
        SUM(q1_completed_impressions) AS q1_completed_impressions,
        SUM(q2_completed_and_impressions_viewable) AS q2_completed_and_impressions_viewable,
        SUM(q2_completed_impressions) AS q2_completed_impressions,
        SUM(q3_completed_and_impressions_viewable) AS q3_completed_and_impressions_viewable,
        SUM(q3_completed_impressions) AS q3_completed_impressions,
        SUM(q4_completed_and_impressions_viewable) AS q4_completed_and_impressions_viewable,
        SUM(brand_suitability_incidents) AS brand_suitability_incidents,
        SUM(brand_suitable_ads) AS brand_suitable_ads,

        -- Metadata
        MAX(insertion_timestamp) AS insertion_timestamp

    FROM dedup_staged
    {{ dbt_measure_utils.group_by(n = 6) }}
)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
        'event_date',
        'account_id',
        'advertiser_id',
        'campaign_id',
        'media_buy_id',
        'device_id'
    ]) }} AS unique_identifier_key,
    *
FROM aggregated
