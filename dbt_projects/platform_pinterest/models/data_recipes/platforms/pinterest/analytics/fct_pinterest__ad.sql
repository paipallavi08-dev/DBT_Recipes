{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        tags = ["analytics", "pinterest"],
        schema = 'analytics',
        enabled = var('include_pinterest', false)
    )
}}

WITH dwh_pinterest__ad AS (
    SELECT * FROM {{ ref('dwh_pinterest__ad') }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'event_date') }}
),

aggregated_pinterest__ad AS (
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

        -- Finance
        currency,
        costs,
        costs_in_dollar,
        revenue,

        -- Delivery Metrics
        paid_saves,
        earned_saves,
        link_clicks,
        outbound_clicks,
        paid_clicks,
        earned_clicks,
        paid_impressions,
        earned_impressions,
        engagements,
        leads,
        landing_page_views,
        conversion_quantity_from_page_visit_clicks,
        total_inapp_app_install,
        cpm_in_dollar,
        cpm_in_micro_dollar,
        cost_per_2second_50percent_viewability_video_view,
        cost_per_at_least_95percent_completed_video_view,
        cost_per_completed_video_view,
        inapp_app_install_cost_per_action,
        pinterest_checkout_cost_per_action,
        conversions,

        -- Video Metrics
        video_completions_25_perc,
        video_completions_50_perc,
        video_completions_75_perc,
        video_completions,
        video_views,
        video_length,

        -- Metadata
        insertion_timestamp

    FROM dwh_pinterest__ad

)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
        'event_date',
        'advertiser_id',
        'campaign_id',
        'media_buy_id',
        'creative_id'
    ]) }} AS unique_identifier_key,
    *
FROM aggregated_pinterest__ad
