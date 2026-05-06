{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = 'staging',
        tags = ["staging", "site_serve", "ssi_standard"],
        enabled = var('include_site_serve', false) and var('include_ssi_standard', false)
    )
}}

WITH

source AS (
    SELECT
        *,
        _TABLE_SUFFIX AS table_suffix
    FROM {{ source('raw_ssi_standard', 'raw_ssi_standard_*') }}
),

transformations AS (

    SELECT

        -- Date
        SAFE.PARSE_DATE("%m/%d/%Y", REPLACE(delivery_date, "-", "/")) AS event_date,

        -- Advertiser
        SAFE_CAST(advertiser_name AS STRING) AS advertiser_name, -- required

        -- Campaign
        SAFE_CAST(campaignid AS STRING) AS campaign_id, -- required
        SAFE_CAST(campaign_name AS STRING) AS campaign_name, --required

        -- Media Buy
        SAFE_CAST(ad_server_placement_id AS STRING) AS media_buy_id, --required
        SAFE_CAST(ad_server_placement_name AS STRING) AS media_buy_name, --required

        -- Ad
        SAFE_CAST(adid AS STRING) AS ad_id, -- optional

        -- Creative 
        SAFE_CAST(creative_id AS STRING) AS creative_id, -- optional 
        SAFE_CAST(creative_name AS STRING) AS creative_name, -- optional
        SAFE_CAST(creative_size AS STRING) AS creative_size, -- optional

        -- Package
        SAFE_CAST(packageid AS STRING) AS package_id, -- optional
        SAFE_CAST(package_name AS STRING) AS package_name, -- optional

        -- Prisma Placement Number
        SAFE_CAST(prisma_placement_id AS STRING) AS prisma_placement_id, -- optional

        -- Site Name
        SAFE_CAST(site_name AS STRING) AS site_name, -- required

        -- Currency & Cost Dimensions
        SAFE_CAST(currency AS STRING) AS currency, -- optional
        SAFE_CAST(cost_method AS STRING) AS cost_method, -- required
        SAFE_CAST(buying_unit_type AS STRING) AS buying_unit_type, -- required
        SAFE_CAST(buying_action_description AS STRING) AS buying_action_description, -- optional

        -- Cost Metric
        COALESCE(SAFE_CAST(spend AS NUMERIC), 0) AS costs,

        -- Delivery Metrics
        COALESCE(SAFE_CAST(clicks AS INTEGER), 0) AS clicks,
        COALESCE(SAFE_CAST(impressions AS INTEGER), 0) AS impressions,
        COALESCE(SAFE_CAST(groupm_billable_impressions AS INTEGER), 0) AS groupm_billable_impressions,
        COALESCE(SAFE_CAST(groupm_measurable_impressions AS INTEGER), 0) AS groupm_measurable_impressions,
        COALESCE(SAFE_CAST(groupm_viewable_impressions AS INTEGER), 0) AS groupm_viewable_impressions,
        COALESCE(SAFE_CAST(total_impressions_analyzed AS INTEGER), 0) AS total_impressions_analyzed,
        COALESCE(SAFE_CAST(filtered_impressions_analyzed AS INTEGER), 0) AS filtered_impressions_analyzed,
        COALESCE(SAFE_CAST(valid_impressions AS INTEGER), 0) AS valid_impressions,
        COALESCE(SAFE_CAST(buying_action_value AS INTEGER), 0) AS buying_action_value,
        COALESCE(SAFE_CAST(engagements AS INTEGER), 0) AS engagements,

        -- Video Metrics
        COALESCE(SAFE_CAST(video_first_quartiles AS INTEGER), 0) AS video_completions_25_perc,
        COALESCE(SAFE_CAST(video_midpoints AS INTEGER), 0) AS video_completions_50_perc,
        COALESCE(SAFE_CAST(video_third_quartiles AS INTEGER), 0) AS video_completions_75_perc,
        COALESCE(SAFE_CAST(video_completes AS INTEGER), 0) AS video_completions,
        COALESCE(SAFE_CAST(video_starts AS INTEGER), 0) AS video_starts,

        -- Custom Metrics
        COALESCE(SAFE_CAST(custom_action_1 AS INTEGER), 0) AS custom_action_1,
        COALESCE(SAFE_CAST(custom_action_2 AS INTEGER), 0) AS custom_action_2,
        COALESCE(SAFE_CAST(custom_action_3 AS INTEGER), 0) AS custom_action_3,
        COALESCE(SAFE_CAST(custom_action_4 AS INTEGER), 0) AS custom_action_4,
        COALESCE(SAFE_CAST(custom_action_5 AS INTEGER), 0) AS custom_action_5,
        COALESCE(SAFE_CAST(custom_action_6 AS INTEGER), 0) AS custom_action_6,
        COALESCE(SAFE_CAST(custom_action_7 AS INTEGER), 0) AS custom_action_7,
        COALESCE(SAFE_CAST(custom_action_8 AS INTEGER), 0) AS custom_action_8,
        COALESCE(SAFE_CAST(custom_action_9 AS INTEGER), 0) AS custom_action_9,
        COALESCE(SAFE_CAST(custom_action_10 AS INTEGER), 0) AS custom_action_10,

        -- Metadata
        table_suffix AS table_suffix

    FROM source

)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
            'event_date',
            'advertiser_name',
            'campaign_id',
            'media_buy_id',
            'ad_id',
            'creative_id',
            'package_id',
            'prisma_placement_id',
            'site_name',
            'table_suffix'
        ]) }} AS unique_identifier_key,
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp
FROM transformations
