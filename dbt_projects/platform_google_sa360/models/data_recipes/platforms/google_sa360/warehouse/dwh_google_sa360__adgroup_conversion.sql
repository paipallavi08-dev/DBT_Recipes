{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = "warehouse",
        tags = ["warehouse", "google_sa360"],
        enabled = var('include_google_sa360', false)
    )
}}

-- This model takes Google SA360 adgroup-conversion-level data and joins with Google SA360 campaign-conversion-level data to fetch the currency details


WITH stg_google_sa360__campaign_conversion AS (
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

stg_google_sa360__adgroup_conversion AS (
    SELECT * FROM {{ ref('stg_google_sa360__adgroup_conversion') }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'event_date') }}
),

dedup_stg_google__sa360_adgroup_conversion AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                event_date,
                advertiser_id,
                campaign_id,
                media_buy_id,
                conversion_id,
                site_id,
                device_id
            ORDER BY event_date DESC
        ) AS row_num
    FROM stg_google_sa360__adgroup_conversion
    QUALIFY row_num = 1
),

joined_google_sa360_adgroup_campaign_conversion AS (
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
        adgroup.media_buy_type,

        -- Conversion Dimensions
        adgroup.conversion_id,
        adgroup.conversion_name,
        adgroup.conversion_tag,
        adgroup.conversion_group_tag,

        -- Site
        adgroup.site_id,
        adgroup.site_name,

        -- Device
        adgroup.device_id,
        adgroup.device_category,

        -- Currency
        campaign.currency,

        -- Measures
        adgroup.post_impression_conversions,
        adgroup.all_conversions,
        adgroup.revenue,
        adgroup.cross_device_conversions,
        adgroup.cross_device_conversions_value

    FROM dedup_stg_google__sa360_adgroup_conversion AS adgroup
        LEFT JOIN stg_google_sa360__campaign_conversion AS campaign
            ON
                adgroup.campaign_id = campaign.campaign_id
)


SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
        'event_date',
        'advertiser_id',
        'campaign_id',
        'media_buy_id',
        'conversion_id',
        'site_id',
        'device_id',
        'currency'
    ]) }} AS unique_identifier_key,
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp
FROM joined_google_sa360_adgroup_campaign_conversion
