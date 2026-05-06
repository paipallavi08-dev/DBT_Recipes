{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "apple_search_ads"],
        enabled = var('include_apple_search_ads', false)
    )
}}

WITH stg_apple_search_ads__ad AS (
    SELECT * FROM {{ ref('stg_apple_search_ads__ad') }}
    WHERE
        1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'event_date') }}
),


dedup_stg_apple_search_ads__ad AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                event_date,
                advertiser_id,
                campaign_id,
                media_buy_id,
                creative_id,
                country,
                language,
                currency
            ORDER BY event_date DESC
        ) AS row_num
    FROM stg_apple_search_ads__ad
    QUALIFY row_num = 1
),

aggregated_apple_search_ads__ad AS (
    SELECT

        -- Date
        event_date,

        -- Advertiser
        advertiser_id,

        -- Campaign
        campaign_id,

        -- Media Buy
        media_buy_id,

        -- Creative
        creative_id,

        -- Country
        country,

        -- Currency & Cost Metrics
        currency,
        SUM(costs) AS costs,

        -- Delivery Metrics
        SUM(clicks) AS clicks,
        SUM(impressions) AS impressions,

        -- Engagement Metrics
        SUM(app_installs) AS app_installs,
        SUM(app_laton_installs) AS app_laton_installs,

        -- Conversion Metrics
        SUM(app_new_downloads) + SUM(app_re_downloads) AS conversions,
        SUM(conversion_rate) AS conversion_rate,
        SUM(tap_through_rate) AS tap_through_rate,
        SUM(post_impression_conversions) AS post_impression_conversions,

        -- Metadata
        MAX(insertion_timestamp) AS insertion_timestamp

    FROM dedup_stg_apple_search_ads__ad
    {{ dbt_measure_utils.group_by (n = 7) }}

)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
        'event_date',
        'advertiser_id',
        'campaign_id',
        'media_buy_id',
        'creative_id',
        'country',
        'currency'
    ]) }} AS unique_identifier_key,
    *
FROM aggregated_apple_search_ads__ad
