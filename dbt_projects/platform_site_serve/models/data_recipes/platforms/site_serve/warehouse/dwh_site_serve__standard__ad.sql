{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        tags = ["warehouse", "site_serve", "ssi_standard"],
        schema = 'warehouse',
        enabled = var('include_site_serve', false) and var('include_ssi_standard', false)
    )
}}

WITH 

stg_site_serve__standard__ad AS (
    SELECT * FROM {{ ref('stg_site_serve__standard__ad') }}
),

dim_multi_platform__entity_hierarchy AS (
    SELECT * FROM {{ ref('dim_multi_platform__entity_hierarchy') }}
),

dim_multi_platform__site_lookup AS (
    SELECT * FROM {{ ref('dim_multi_platform__site_lookup') }}
),

dedup_stg_site_serve__standard__ad AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                event_date,
                advertiser_name,
                campaign_id,
                media_buy_id,
                ad_id,
                creative_id,
                package_id,
                prisma_placement_id,
                site_name
            ORDER BY event_date DESC
        ) AS row_num
    FROM stg_site_serve__standard__ad
    QUALIFY row_num = 1
),

deduped_dim_multi_platform__entity_hierarchy_advertiser AS (
    SELECT
        entity_hierarchy_id,
        advertiser_id,
        advertiser_name,
        platform_id,
        platform,
        ROW_NUMBER() OVER (
            PARTITION BY advertiser_name
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM dim_multi_platform__entity_hierarchy
    QUALIFY row_num = 1
),

deduped_dim_multi_platform__entity_hierarchy_campaign AS (
    SELECT
        entity_hierarchy_id,
        advertiser_id,
        advertiser_name,
        campaign_id,
        campaign_name,
        platform_id,
        platform,
        ROW_NUMBER() OVER (
            PARTITION BY advertiser_name, campaign_id
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM dim_multi_platform__entity_hierarchy
    QUALIFY row_num = 1
),

deduped_dim_multi_platform__entity_hierarchy_media_buy AS (
    SELECT
        entity_hierarchy_id,
        advertiser_id,
        advertiser_name,
        campaign_id,
        media_buy_id,
        media_buy_name,
        platform_id,
        platform,
        ROW_NUMBER() OVER (
            PARTITION BY advertiser_name, campaign_id, media_buy_id
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM dim_multi_platform__entity_hierarchy
    QUALIFY row_num = 1
),

deduped_dim_multi_platform__entity_hierarchy_creative AS (
    SELECT
        entity_hierarchy_id,
        advertiser_id,
        advertiser_name,
        campaign_id,
        media_buy_id,
        media_buy_name,
        creative_id,
        creative_name,
        platform_id,
        platform,
        ROW_NUMBER() OVER (
            PARTITION BY advertiser_name, campaign_id, media_buy_id, creative_name
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM dim_multi_platform__entity_hierarchy
    QUALIFY row_num = 1
),

deduped_dim_multi_platform__site_lookup AS (
    SELECT
        site_id,
        site_name,
        ROW_NUMBER() OVER (
            PARTITION BY site_name
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM dim_multi_platform__site_lookup
    QUALIFY row_num = 1
),

joined_stg_site_serve__standard__ad AS (
    SELECT
        
        -- Platform
        COALESCE(dim_creative.platform_id, dim_media_buy.platform_id, {{ dbt_measure_utils.generate_surrogate_key(['"Site Serve"']) }}) AS platform_id,
        COALESCE(dim_creative.platform, dim_media_buy.platform, 'Site Serve') AS platform,

        -- CSS Join ID
        stg.prisma_placement_id AS platform_css_join_id,

        -- Entity Hierarchy
        COALESCE(dim_creative.entity_hierarchy_id, 'N/A') AS entity_hierarchy_id,
        
        -- Date
        stg.event_date,

        -- Advertiser
        COALESCE(dim_creative.advertiser_id, dim_campaign.advertiser_id, dim_media_buy.advertiser_id, dim_advertiser.advertiser_id, {{ dbt_measure_utils.generate_surrogate_key(['stg.advertiser_name']) }}) AS advertiser_id,
        stg.advertiser_name,

        -- Campaign
        stg.campaign_id,
        stg.campaign_name,

        -- Media Buy
        stg.media_buy_id,
        stg.media_buy_name,

        -- Creative
        COALESCE(dim_creative.creative_id, stg.creative_id, {{ dbt_measure_utils.generate_surrogate_key(['stg.creative_name']) }}) AS creative_id, -- use site_serve creative_id if new creative_id & if null then genrate new id
        stg.creative_name,
        stg.creative_size,

        -- Site 
        COALESCE(site_lookup.site_id, {{ dbt_measure_utils.generate_surrogate_key(['stg.site_name']) }}) AS site_id,
        stg.site_name,

        -- Currency
        stg.currency,

        stg.costs,
        stg.clicks,
        stg.impressions,
        stg.groupm_billable_impressions,
        stg.groupm_measurable_impressions,
        stg.groupm_viewable_impressions,
        stg.total_impressions_analyzed,
        stg.filtered_impressions_analyzed,
        stg.valid_impressions,
        stg.buying_action_value,
        stg.engagements,
        stg.video_completions,
        stg.video_completions_25_perc,
        stg.video_completions_50_perc,
        stg.video_completions_75_perc,
        stg.video_starts,

        -- Metadata
        stg.insertion_timestamp

FROM dedup_stg_site_serve__standard__ad AS stg
LEFT JOIN deduped_dim_multi_platform__entity_hierarchy_advertiser AS dim_advertiser
        ON stg.advertiser_name = dim_advertiser.advertiser_name
LEFT JOIN deduped_dim_multi_platform__entity_hierarchy_campaign AS dim_campaign
        ON stg.advertiser_name = dim_campaign.advertiser_name
        AND stg.campaign_id = dim_campaign.campaign_id
LEFT JOIN deduped_dim_multi_platform__entity_hierarchy_media_buy AS dim_media_buy
        ON stg.advertiser_name = dim_media_buy.advertiser_name
        AND stg.campaign_id = dim_media_buy.campaign_id
        AND stg.media_buy_id = dim_media_buy.media_buy_id
LEFT JOIN deduped_dim_multi_platform__entity_hierarchy_creative AS dim_creative
        ON stg.advertiser_name = dim_creative.advertiser_name
        AND stg.campaign_id = dim_creative.campaign_id
        AND stg.media_buy_id = dim_creative.media_buy_id
        AND stg.creative_name = dim_creative.creative_name
LEFT JOIN deduped_dim_multi_platform__site_lookup AS site_lookup
        ON stg.site_name = site_lookup.site_name
),

dedup AS (
    SELECT
        * EXCEPT (insertion_timestamp),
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
                site_id,
                currency
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM joined_stg_site_serve__standard__ad
    QUALIFY row_num = 1
)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
            'event_date',
            'platform_id',
            'platform_css_join_id',
            'advertiser_id',
            'campaign_id',
            'media_buy_id',
            'creative_id',
            'site_id',
            'currency'
        ]) }} AS unique_identifier_key,
    * EXCEPT (row_num),
    CURRENT_TIMESTAMP() AS insertion_timestamp
FROM dedup
