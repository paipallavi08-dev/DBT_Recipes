{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "apple_search_ads"],
        enabled = var('include_apple_search_ads', false)
    )
}}

WITH stg_apple_search_ads__adgroup__gender AS (
    SELECT * FROM {{ ref('stg_apple_search_ads__adgroup__gender') }}
    WHERE
        1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'event_date') }}
),


dedup_stg_apple_search_ads__adgroup__gender AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                event_date,
                advertiser_id,
                campaign_id,
                media_buy_id,
                gender,
                country,
                currency
            ORDER BY event_date DESC
        ) AS row_num
    FROM stg_apple_search_ads__adgroup__gender
    QUALIFY row_num = 1
),

aggregated_apple_search_ads__adgroup__gender AS (
    SELECT

        -- Date
        event_date,

        -- Advertiser
        advertiser_id,

        -- Campaign
        campaign_id,

        -- Media Buy
        media_buy_id,

        -- Country
        country,

        -- Dimensions
        gender,

        -- Currency & Cost Metrics
        currency,
        costs,

        -- Delivery Metrics
        clicks,
        impressions,

        -- Engagement Metrics
        app_installs,

        -- Conversion Metrics
        app_new_downloads + app_re_downloads AS conversions,
        conversion_rate,
        post_impression_conversions,

        -- Metadata
        insertion_timestamp

    FROM dedup_stg_apple_search_ads__adgroup__gender

)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
        'event_date',
        'advertiser_id',
        'campaign_id',
        'media_buy_id',
        'gender',
        'country',
        'currency'
    ]) }} AS unique_identifier_key,
    *
FROM aggregated_apple_search_ads__adgroup__gender
