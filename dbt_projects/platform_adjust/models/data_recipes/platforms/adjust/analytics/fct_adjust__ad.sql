{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = 'analytics',
        tags = ["analytics", "adjust"],
        enabled = var('include_adjust', false)
    )
}}

WITH stg_adjust__ad AS (
    SELECT * FROM {{ ref('stg_adjust__ad') }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'event_date') }}
),

dedup_stg_adjust__ad AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                event_date,
                campaign_id,
                media_buy_id,
                creative_id,
                country,
                network,
                os_name,
                region,
                tracker_token
            ORDER BY event_date DESC
        ) AS row_num
    FROM stg_adjust__ad
    QUALIFY row_num = 1
),

aggregated_adjust__ad AS (
    SELECT

        -- Date
        event_date,

        -- Campaign
        campaign_id,

        -- Media Buy
        media_buy_id,

        -- Creative
        creative_id,

        -- Dimensions
        currency,
        network,
        os_name,
        region,
        tracker_token,

        -- Cost Metrics
        SUM(costs) AS costs,
        SUM(revenue) AS revenue,
        SUM(all_revenue) AS all_revenue,
        SUM(cohort_revenue) AS cohort_revenue,
        SUM(revenue_events) AS revenue_events,

        -- Delivery & Engagement Metrics
        SUM(impressions) AS impressions,
        SUM(clicks) AS clicks,
        SUM(app_installs) AS app_installs,
        SUM(app_sessions) AS app_sessions,
        SUM(app_uninstalls) AS app_uninstalls,
        SUM(app_reinstalls) AS app_reinstalls,
        SUM(limit_ad_tracking_installs) AS limit_ad_tracking_installs,
        SUM(limit_ad_tracking_reattributions) AS limit_ad_tracking_reattributions,

        -- Metadata
        MAX(insertion_timestamp) AS insertion_timestamp

    FROM dedup_stg_adjust__ad
    {{ dbt_measure_utils.group_by (n = 9) }}

)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
        'event_date',
        'campaign_id',
        'media_buy_id',
        'creative_id',
        'network',
        'os_name',
        'region',
        'tracker_token',
    ]) }} AS unique_identifier_key,
    *
FROM aggregated_adjust__ad
