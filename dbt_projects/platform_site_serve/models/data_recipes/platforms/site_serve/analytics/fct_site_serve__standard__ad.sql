{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        tags = ["analytics", "site_serve", "ssi_standard"],
        schema = 'analytics',
        enabled = var('include_site_serve', false) and var('include_ssi_standard', false)
    )
}}

WITH dwh_site_serve__standard__ad AS (
    SELECT * FROM {{ ref('dwh_site_serve__standard__ad') }}
),

dedup_dwh_site_serve__standard__ad AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                event_date,
                entity_hierarchy_id,
                platform_id,
                platform_css_join_id,
                advertiser_id,
                campaign_id,
                media_buy_id,
                creative_id,
                site_id
            ORDER BY event_date DESC
        ) AS row_num
    FROM dwh_site_serve__standard__ad
    QUALIFY row_num = 1
),

aggregated_site_serve__standard__ad AS (
    SELECT
        event_date,
        entity_hierarchy_id,
        platform_id,
        platform,
        platform_css_join_id,
        advertiser_id,
        campaign_id,
        media_buy_id,
        creative_id,
        site_id,
        currency,

        -- Cost Metrics
        costs,

        -- Delivery Metrics
        clicks,
        impressions,
        groupm_billable_impressions,
        groupm_measurable_impressions,
        groupm_viewable_impressions,
        total_impressions_analyzed,
        filtered_impressions_analyzed,
        valid_impressions,
        buying_action_value,
        engagements,

        -- Video Metrics
        video_completions_25_perc,
        video_completions_50_perc,
        video_completions_75_perc,
        video_completions,
        video_starts,

        -- Metadata
        insertion_timestamp

    FROM dedup_dwh_site_serve__standard__ad

)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
            'event_date',
            'entity_hierarchy_id',
            'platform_id',
            'platform_css_join_id',
            'advertiser_id',
            'campaign_id',
            'media_buy_id',
            'creative_id',
            'site_id',
            'currency'
    ]) }} AS unique_identifier_key,
    *
FROM aggregated_site_serve__standard__ad
