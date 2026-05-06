{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        tags = ["analytics", "twitter_ads"],
        schema = 'analytics',
        enabled = var('include_twitter_ads', false)
    )
}}

WITH stg_twitter_ads__ad_conversion AS (
    SELECT * FROM {{ ref('stg_twitter_ads__ad_conversion') }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'event_date') }}
),

dedup_stg_twitter_ads__ad_conversion AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                event_date,
                advertiser_id,
                campaign_id,
                media_buy_id,
                creative_id,
                conversion_id,
                currency
            ORDER BY event_date DESC
        ) AS row_num
    FROM stg_twitter_ads__ad_conversion
    QUALIFY row_num = 1
),

aggregated_twitter_ads__ad_conversion AS (
    SELECT
        event_date,
        advertiser_id,
        campaign_id,
        media_buy_id,
        creative_id,
        conversion_id,
        currency,

        -- Conversion Metrics
        SUM(post_engagement_conversions) AS post_engagement_conversions,
        SUM(post_view_conversions) AS post_view_conversions,
        SUM(post_view_conversions + post_engagement_conversions) AS conversions,
        SUM(revenue) AS revenue,
        SUM(visits) AS visits,
        SUM(landing_page_views) AS landing_page_views,

        -- Metadata
        MAX(insertion_timestamp) AS insertion_timestamp

    FROM dedup_stg_twitter_ads__ad_conversion
    {{ dbt_measure_utils.group_by (n = 7) }}

)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
            'event_date',
            'advertiser_id',
            'campaign_id',
            'media_buy_id',
            'creative_id',
            'conversion_id',
            'currency'
    ]) }} AS unique_identifier_key,
    *
FROM aggregated_twitter_ads__ad_conversion
