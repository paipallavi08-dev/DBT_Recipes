{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = "warehouse",
        tags = ["warehouse", "google_sa360"],
        enabled = var('include_google_sa360', false)
    )
}}

-- This model takes Google SA360 adgroup-level data and joins with Google SA360 campaign-level data to fetch the currency details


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

stg_google_sa360__adgroup AS (
    SELECT * FROM {{ ref('stg_google_sa360__adgroup') }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'event_date') }}
),

dedup_stg_google__sa360_adgroup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                event_date,
                advertiser_id,
                campaign_id,
                media_buy_id,
                site_id,
                device_id,
                country
            ORDER BY event_date DESC
        ) AS row_num
    FROM stg_google_sa360__adgroup
    QUALIFY row_num = 1
),

joined_google_sa360_adgroup_campaign AS (
    SELECT
        -- Date
        adgroup.event_date,

        -- Advertiser
        adgroup.advertiser_id,
        adgroup.advertiser_name,
        adgroup.customer_manager_id,
        adgroup.campaign_agency,
        adgroup.campaign_advertiser_id,
        adgroup.campaign_advertiser_name,

        -- Campaign
        adgroup.campaign_id,
        adgroup.campaign_name,

        -- Media Buy
        adgroup.media_buy_id,
        adgroup.media_buy_name,

        -- Site
        adgroup.site_id,
        adgroup.site_name,

        -- Device
        adgroup.device_id,
        adgroup.device_category,

        -- Currency
        campaign.currency,

        -- Country
        adgroup.country,

        -- Cost Metrics
        adgroup.costs,

        -- Delivery Metrics
        adgroup.clicks,
        adgroup.impressions,

        -- Search Metrics
        adgroup.search_rank_lost_top_impression_share,
        adgroup.search_lost_impression_share_rank,
        adgroup.search_absolute_top_impression_share,
        adgroup.absolute_top_impression_percentage,
        adgroup.top_impression_percentage,
        adgroup.search_impression_share,
        adgroup.search_top_impression_share,
        adgroup.content_impression_share,
        adgroup.content_lost_impression_share_rank,
        adgroup.search_lost_absolute_top_impression_share_rank,

        -- Conversion Metrics
        adgroup.post_impression_conversions

    FROM dedup_stg_google__sa360_adgroup AS adgroup
        LEFT JOIN stg_google_sa360__campaign AS campaign
            ON
                adgroup.campaign_id = campaign.campaign_id
)


SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
        'event_date',
        'advertiser_id',
        'campaign_id',
        'media_buy_id',
        'site_id',
        'device_id',
        'country',
        'currency'
    ]) }} AS unique_identifier_key,
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp
FROM joined_google_sa360_adgroup_campaign
