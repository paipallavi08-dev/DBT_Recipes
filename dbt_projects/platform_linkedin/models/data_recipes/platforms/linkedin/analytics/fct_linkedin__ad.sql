{{ dbt_measure_utils.standardised_materialisation_config('incremental', 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "linkedin"],
        enabled = var('include_linkedin', false)
    )
}}

WITH stg_linkedin__ad AS (
    SELECT * FROM {{ ref('stg_linkedin__ad') }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'event_date') }}
),

dedup_stg_linkedin__ad AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                event_date,
                advertiser_id,
                campaign_id,
                media_buy_id,
                creative_id,
                currency,
                campaign_targeting_criteria_included
            ORDER BY event_date DESC
        ) AS row_num
    FROM stg_linkedin__ad
    QUALIFY row_num = 1
),

aggregated_linkedin__ad AS (

    SELECT

        event_date,

        advertiser_id,
        campaign_id,
        media_buy_id,
        creative_id,

        -- Currency & Cost Metrics
        currency,
        SUM(costs) AS costs,
        SUM(revenue) AS revenue,

        -- Delivery Metrics
        SUM(clicks) AS clicks,
        SUM(impressions) AS impressions,
        SUM(engagements_viral) AS engagements_viral,
        SUM(leads) AS leads,
        SUM(lead_form_opens) AS lead_form_opens,
        SUM(action_clicks) AS action_clicks,
        SUM(lead_generation_mail_contact_info_shares) AS lead_generation_mail_contact_info_shares,

        -- Social Metrics
        SUM(social_follows) AS social_follows,
        SUM(social_post_comments) AS social_post_comments,
        SUM(social_post_likes) AS social_post_likes,
        SUM(social_post_shares) AS social_post_shares,
        SUM(social_post_reactions) AS social_post_reactions,
        SUM(engagements) AS engagements,

        -- Video Metrics
        SUM(full_screen_video_plays) AS full_screen_video_plays,
        SUM(video_completions) AS video_completions,
        SUM(video_completions_25_perc) AS video_completions_25_perc,
        SUM(video_completions_50_perc) AS video_completions_50_perc,
        SUM(video_completions_75_perc) AS video_completions_75_perc,
        SUM(video_starts) AS video_starts,
        SUM(video_views) AS video_views,

        -- Metadata
        MAX(insertion_timestamp) AS insertion_timestamp

    FROM dedup_stg_linkedin__ad
    {{ dbt_measure_utils.group_by (n = 6) }}

)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
        'event_date',
        'advertiser_id',
        'campaign_id',
        'media_buy_id',
        'creative_id',
        'currency'
    ]) }} AS unique_identifier_key,
    {{ dbt_measure_utils.generate_entity_hierarchy_id() }} AS entity_hierarchy_id,
    *
FROM aggregated_linkedin__ad
