{{ dbt_measure_utils.standardised_materialisation_config('incremental', 'merge', 'unique_identifier_key') }}

{{
    config(
        schema = "warehouse",
        tags = ["warehouse", "facebook_ads"],
        enabled = var('include_facebook_ads', false),
        full_refresh = var('allow_full_refresh', false)
    )
}}

WITH stg_facebook_ads__ad_dim AS (
    SELECT * FROM {{ ref('stg_facebook_ads__ad_dim') }}
),

dedup_stg_facebook_ads__ad_dim AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                advertiser_id,
                campaign_id,
                media_buy_id,
                creative_id
            ORDER BY 1 DESC
        ) AS row_num
    FROM stg_facebook_ads__ad_dim
    QUALIFY row_num = 1
),

media_buy_targeting AS (
    SELECT
        unique_identifier_key,
        CONCAT(
            JSON_EXTRACT_SCALAR(media_buy_targeting, '$.age_max'),
            '-',
            JSON_EXTRACT_SCALAR(media_buy_targeting, '$.age_min')
        ) AS media_buy_targeting_age,
        ARRAY_TO_STRING(JSON_EXTRACT_ARRAY(media_buy_targeting, '$.publisher_platforms'), ', ') AS media_buy_type,
        ARRAY_TO_STRING(JSON_EXTRACT_ARRAY(media_buy_targeting, '$.genders'), ', ') AS media_buy_targeting_gender,
        STRING_AGG(JSON_EXTRACT_SCALAR(audience, '$.name'), ', ') AS media_buy_targeting_audience,
        ARRAY_TO_STRING(
            JSON_EXTRACT_ARRAY(media_buy_targeting, '$.device_platforms'), ', '
        ) AS media_buy_targeting_device,
        ARRAY_TO_STRING(
            JSON_EXTRACT_ARRAY(media_buy_targeting, '$.geo_locations.location_types'), ', '
        ) AS media_buy_targeting_type,
        ARRAY_TO_STRING(
            JSON_EXTRACT_ARRAY(media_buy_targeting, '$.geo_locations.countries'), ', '
        ) AS media_buy_targeting_location,
        ARRAY_TO_STRING(
            JSON_EXTRACT_ARRAY(media_buy_targeting, '$.locales'), ', '
        ) AS media_buy_targeting_language
    FROM dedup_stg_facebook_ads__ad_dim
        LEFT JOIN UNNEST(JSON_EXTRACT_ARRAY(media_buy_targeting, '$.custom_audiences')) AS audience
    GROUP BY
        unique_identifier_key,
        media_buy_targeting
),

transformations AS (

    SELECT
        -- Advertiser
        stg.advertiser_id,
        stg.advertiser_name,

        -- Campaign
        stg.campaign_id,
        stg.campaign_name,
        stg.campaign_status,
        stg.campaign_category,
        stg.campaign_start_date,
        stg.campaign_end_date,
        stg.campaign_buying_type,
        stg.campaign_label,
        stg.campaign_budget,

        -- Media Buy
        stg.media_buy_id,
        stg.media_buy_name,
        stg.media_buy_status,
        stg.media_buy_start_date,
        stg.media_buy_end_date,
        stg.media_buy_targeting,
        stg.media_buy_budget,
        REPLACE(mbt.media_buy_type, '"', '') AS media_buy_type,
        REPLACE(mbt.media_buy_targeting_type, '"', '') AS media_buy_targeting_type,
        mbt.media_buy_targeting_age,
        CASE
            WHEN mbt.media_buy_targeting_gender = '1'
                THEN 'Male'
            WHEN mbt.media_buy_targeting_gender = '2'
                THEN 'Female'
        END AS media_buy_targeting_gender,
        REPLACE(mbt.media_buy_targeting_location, '"', '') AS media_buy_targeting_location,
        mbt.media_buy_targeting_device,
        mbt.media_buy_targeting_language AS media_buy_targeting_language,
        mbt.media_buy_targeting_audience,
        stg.media_buy_cost_model,
        stg.media_buy_billing_event,
        stg.media_buy_label,

        -- Creative
        stg.creative_id,
        stg.creative_name,
        stg.creative_asset_id,
        stg.creative_status,
        stg.creative_type,
        stg.creative_image_url,
        stg.creative_click_url,
        stg.creative_url_tags,
        stg.creative_title_name,
        stg.creative_library_name,

        stg.currency,
        stg.insertion_timestamp

    FROM dedup_stg_facebook_ads__ad_dim AS stg
        INNER JOIN media_buy_targeting AS mbt
            ON stg.unique_identifier_key = mbt.unique_identifier_key
)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
            'advertiser_id',
            'campaign_id',
            'media_buy_id',
            'creative_id'
    ]) }} AS unique_identifier_key,
    *
FROM transformations
