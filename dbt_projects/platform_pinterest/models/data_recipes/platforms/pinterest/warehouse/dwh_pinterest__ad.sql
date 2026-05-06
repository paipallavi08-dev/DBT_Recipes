{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        tags = ["warehouse", "pinterest"],
        schema = 'warehouse',
        enabled = var('include_pinterest', false)
    )
}}

WITH stg_pinterest__ad AS (

    SELECT * FROM {{ ref('stg_pinterest__ad') }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'event_date') }}
),

dedup_stg_pinterest__ad AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                event_date,
                advertiser_id,
                campaign_id,
                media_buy_id,
                creative_id
            ORDER BY event_date DESC
        ) AS row_num
    FROM stg_pinterest__ad
    QUALIFY row_num = 1
),

ad_group_targeting_segments AS (

    SELECT
        media_buy_id,
        ad_group_targeting_spec,
        ARRAY_TO_STRING(JSON_EXTRACT_ARRAY(ad_group_targeting_spec, '$.APPTYPE'), ', ') AS media_buy_targeting_apptype,
        ARRAY_TO_STRING(JSON_EXTRACT_ARRAY(ad_group_targeting_spec, '$.GENDER'), ', ') AS media_buy_targeting_gender,
        ARRAY_TO_STRING(JSON_EXTRACT_ARRAY(ad_group_targeting_spec, '$.LOCATION'), ', ') AS media_buy_targeting_location
    FROM dedup_stg_pinterest__ad
    GROUP BY
        media_buy_id,
        ad_group_targeting_spec

),

identify_media_buy_targeting_type AS (

    SELECT
        *,
        CASE
            WHEN
                media_buy_targeting_apptype IS NULL
                AND media_buy_targeting_gender IS NULL
                AND media_buy_targeting_location IS NOT NULL
                THEN 'LOCATION'
            WHEN
                media_buy_targeting_apptype IS NULL
                AND media_buy_targeting_gender IS NOT NULL
                AND media_buy_targeting_location IS NULL
                THEN 'GENDER'
            WHEN
                media_buy_targeting_apptype IS NOT NULL
                AND media_buy_targeting_gender IS NULL
                AND media_buy_targeting_location IS NULL
                THEN 'APPTYPE'
            WHEN
                media_buy_targeting_apptype IS NOT NULL
                AND media_buy_targeting_gender IS NOT NULL
                AND media_buy_targeting_location IS NULL
                THEN 'APPTYPE,GENDER'
            WHEN
                media_buy_targeting_apptype IS NULL
                AND media_buy_targeting_gender IS NOT NULL
                AND media_buy_targeting_location IS NOT NULL
                THEN 'GENDER,LOCATION'
            WHEN
                media_buy_targeting_apptype IS NOT NULL
                AND media_buy_targeting_gender IS NULL
                AND media_buy_targeting_location IS NOT NULL
                THEN 'APPTYPE,LOCATION'
            WHEN
                media_buy_targeting_apptype IS NOT NULL
                AND media_buy_targeting_gender IS NOT NULL
                AND media_buy_targeting_location IS NOT NULL
                THEN 'APPTYPE,GENDER,LOCATION'
        END AS media_buy_targeting_type

    FROM ad_group_targeting_segments

),


transformations AS (
    SELECT

        -- Date
        base.event_date,

        -- Advertiser
        base.advertiser_id,
        base.advertiser_name,

        -- Campaign
        base.campaign_id,
        base.campaign_name,
        base.campaign_category,
        base.campaign_status,
        base.campaign_budget,
        base.campaign_end_date,
        base.campaign_created_date,
        base.campaign_start_date,
        base.campaign_type,

        -- Media Buy
        base.media_buy_id,
        base.media_buy_name,
        base.media_buy_status,
        base.media_buy_billing_event,
        REPLACE(targeting.media_buy_targeting_apptype, '"', '') AS media_buy_targeting_device,
        REPLACE(targeting.media_buy_targeting_gender, '"', '') AS media_buy_targeting_gender,
        REPLACE(targeting.media_buy_targeting_location, '"', '') AS media_buy_targeting_location,
        targeting.media_buy_targeting_type,
        base.media_buy_budget_type,
        base.media_buy_type,
        base.media_buy_start_date,
        base.media_buy_end_date,

        -- Creative
        base.creative_id,
        base.creative_name,
        base.creative_type,
        base.creative_click_url,
        base.creative_status,

        -- Finance
        base.currency,
        base.costs,
        base.costs_in_dollar,
        base.revenue,

        -- Delivery Metrics
        base.paid_saves,
        base.earned_saves,
        base.link_clicks,
        base.outbound_clicks,
        base.paid_clicks,
        base.earned_clicks,
        -- The below is due to a bug with Adverity where paid_impressions are being returned across two fields
        CASE
            WHEN base.paid_impression = 0 THEN base.paid_impressions
            ELSE base.paid_impression
        END AS paid_impressions,
        base.earned_impressions,
        base.engagements,
        base.leads,
        base.landing_page_views,
        base.conversion_quantity_from_page_visit_clicks,
        base.total_inapp_app_install,
        base.cpm_in_dollar,
        base.cpm_in_micro_dollar,
        base.cost_per_2second_50percent_viewability_video_view,
        base.cost_per_at_least_95percent_completed_video_view,
        base.cost_per_completed_video_view,
        base.inapp_app_install_cost_per_action,
        base.pinterest_checkout_cost_per_action,
        base.conversions,

        -- Video Metrics
        base.video_completions_25_perc,
        base.video_completions_50_perc,
        base.video_completions_75_perc,
        base.video_completions,
        base.video_views,
        base.video_length,

        -- Metadata
        base.insertion_timestamp

    FROM dedup_stg_pinterest__ad AS base
        LEFT JOIN identify_media_buy_targeting_type AS targeting
            ON base.media_buy_id = targeting.media_buy_id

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
FROM transformations
