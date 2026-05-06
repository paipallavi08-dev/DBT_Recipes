{{ dbt_measure_utils.standardised_materialisation_config('incremental', 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = 'staging',
        tags = ["staging", "linkedin"],
        enabled = var('include_linkedin', false)
    )
}}

WITH

source AS (
    SELECT
        *,
        _TABLE_SUFFIX AS table_suffix
    FROM {{ source('raw_linkedin', 'raw_linkedin-ads_ad-performance_*') }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'startdate') }}
),

transformations AS (

    SELECT

        -- Date
        CAST(startdate AS DATE) AS event_date,

        -- Advertiser
        CAST(account_id AS STRING) AS advertiser_id,

        -- Campaign
        COALESCE(
            CAST(campaign_group_id AS STRING), {{ dbt_measure_utils.generate_surrogate_key(['campaign_group_name']) }}
        ) AS campaign_id,
        CAST(campaign_group_name AS STRING) AS campaign_name,
        CAST(campaign_totalbudget_amount AS NUMERIC) AS campaign_budget,
        CAST(campaign_objectivetype AS STRING) AS campaign_category,
        CAST(campaign_status AS STRING) AS campaign_status,
        CAST(campaign_costtype AS STRING) AS campaign_cost_type,
        CAST(campaign_targetingcriteria_exclude AS STRING) AS campaign_targeting_criteria_excluded,
        CAST(campaign_targetingcriteria_include AS STRING) AS campaign_targeting_criteria_included,
        CAST(campaign_type AS STRING) AS campaign_type,
        CAST(TIMESTAMP_MILLIS(CAST(campaign_runschedule_start AS INTEGER)) AS DATE) AS campaign_start_date, -- avaialble as integer in source table
        CAST(TIMESTAMP_MILLIS(CAST(campaign_runschedule_end AS INTEGER)) AS DATE) AS campaign_end_date, --available as integer in source table

        -- Media Buy
        CAST(campaign_id AS STRING) AS media_buy_id, -- Confirmed with the Nordic team that this is duplicated across both campaign and media buy

        -- Creative
        CAST(creative_id AS STRING) AS creative_id,
        CAST(creative_name AS STRING) AS creative_name,
        CAST(creative_type AS STRING) AS creative_type,
        CAST(creative_contentlandingpageuri AS STRING) AS creative_click_url,
        CAST(creative_text_vector_image AS STRING) AS creative_image,

        -- Dimensions
        CAST(account_currency AS STRING) AS currency,

        -- Measures
        COALESCE(CAST(actionclicks AS INTEGER), 0) AS action_clicks,
        COALESCE(CAST(leadgenerationmailcontactinfoshares AS INTEGER), 0) AS lead_generation_mail_contact_info_shares,
        COALESCE(CAST(clicks AS INTEGER), 0) AS clicks,
        COALESCE(CAST(oneclickleads AS NUMERIC), 0) AS leads,
        COALESCE(CAST(follows AS INTEGER), 0) AS social_follows,
        COALESCE(CAST(fullscreenplays AS INTEGER), 0) AS full_screen_video_plays,
        COALESCE(CAST(impressions AS INTEGER), 0) AS impressions,
        COALESCE(CAST(costinusd AS NUMERIC), 0) AS costs_usd,
        COALESCE(CAST(costinlocalcurrency AS NUMERIC), 0) AS costs, -- CHECK COSTS
        COALESCE(CAST(comments AS INTEGER), 0) AS social_post_comments,
        COALESCE(CAST(likes AS INTEGER), 0) AS social_post_likes,
        COALESCE(CAST(shares AS INTEGER), 0) AS social_post_shares,
        COALESCE(CAST(reactions AS INTEGER), 0) AS social_post_reactions,
        COALESCE(CAST(totalengagements AS INTEGER), 0) AS engagements,
        COALESCE(CAST(externalwebsitepostclickconversions AS INTEGER), 0) AS post_click_conversions,
        COALESCE(CAST(externalwebsitepostviewconversions AS INTEGER), 0) AS post_impression_conversions,
        COALESCE(CAST(conversionvalueinlocalcurrency AS NUMERIC), 0) AS revenue,
        COALESCE(CAST(videocompletions AS INTEGER), 0) AS video_completions, -- video_fully_played
        COALESCE(CAST(videofirstquartilecompletions AS INTEGER), 0) AS video_completions_25_perc,
        COALESCE(CAST(videomidpointcompletions AS INTEGER), 0) AS video_completions_50_perc,
        COALESCE(CAST(videothirdquartilecompletions AS INTEGER), 0) AS video_completions_75_perc,
        COALESCE(CAST(videostarts AS INTEGER), 0) AS video_starts, -- video_plays
        COALESCE(CAST(videoviews AS INTEGER), 0) AS video_views,
        COALESCE(CAST(viraltotalengagements AS INTEGER), 0) AS engagements_viral,
        COALESCE(CAST(oneclickleadformopens AS INTEGER), 0) AS lead_form_opens,

        table_suffix AS table_suffix

    FROM source

)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
            'event_date',
            'advertiser_id',
            'campaign_id',
            'media_buy_id',
            'creative_id',
            'currency',
            'campaign_targeting_criteria_included',
            'table_suffix'
        ]) }} AS unique_identifier_key,
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp
FROM transformations
