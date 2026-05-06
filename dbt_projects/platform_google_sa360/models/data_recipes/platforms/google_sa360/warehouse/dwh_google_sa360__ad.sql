{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = "warehouse",
        tags = ["warehouse", "google_sa360"],
        enabled = var('include_google_sa360', false)
    )
}}

-- This model takes Google SA360 ad-level data and joins with Google SA360 campaign-level data to fetch the currency details


WITH stg_google_sa360__campaign AS (
    SELECT
        campaign_id,
        currency,
        ROW_NUMBER() OVER (
            PARTITION BY
                campaign_id
            ORDER BY event_date DESC
        ) AS row_num
    FROM {{ ref('stg_google_sa360__campaign_conversion') }}
    QUALIFY row_num = 1
),

stg_google_sa360__ad AS (
    SELECT * FROM {{ ref('stg_google_sa360__ad') }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'event_date') }}
),

dedup_stg_google__sa360_ad AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                event_date,
                advertiser_id,
                campaign_id,
                media_buy_id,
                creative_id,
                site_id,
                device_id
            ORDER BY event_date DESC
        ) AS row_num
    FROM stg_google_sa360__ad
    QUALIFY row_num = 1
),

joined_google_sa360_ad_campaign AS (
    SELECT
        -- Date
        ad.event_date,

        -- Advertiser
        ad.advertiser_id,
        ad.advertiser_name,
        ad.customer_manager_id,
        ad.campaign_agency,
        ad.campaign_advertiser_id,
        ad.campaign_advertiser_name,

        -- Campaign
        ad.campaign_id,
        ad.campaign_name,
        ad.campaign_status,

        -- Media Buy
        ad.media_buy_id,
        ad.media_buy_name,
        ad.media_buy_status,

        -- Creative
        ad.creative_id,
        ad.creative_name,
        ad.creative_type,
        ad.creative_status,
        ad.creative_label,
        ad.creative_headline,
        ad.creative_expanded_headline,

        -- Site
        ad.site_id,
        ad.site_name,

        -- Device
        ad.device_id,
        ad.device_category,

        -- Currency
        campaign.currency,

        -- Cost Metrics
        ad.costs,

        -- Delivery Metrics
        ad.clicks,
        ad.impressions,

        -- Conversion Metrics
        ad.post_impression_conversions

    FROM dedup_stg_google__sa360_ad AS ad
        LEFT JOIN stg_google_sa360__campaign AS campaign
            ON
                ad.campaign_id = campaign.campaign_id
)


SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
        'event_date',
        'advertiser_id',
        'campaign_id',
        'media_buy_id',
        'creative_id',
        'site_id',
        'device_id',
        'currency'
    ]) }} AS unique_identifier_key,
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp
FROM joined_google_sa360_ad_campaign
