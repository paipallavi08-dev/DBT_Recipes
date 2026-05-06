{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = "staging",
        tags = ["staging", "google_dv360_youtube"],
        enabled = var('include_google_dv360_youtube', false)
    )
}}

WITH
source AS (
    SELECT
        *,
        _TABLE_SUFFIX AS table_suffix
    FROM {{ source('raw_google_dv360_youtube', 'raw_google-dv360_trueview-age-and-gender_*') }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'date') }}
),

transformations AS (
    SELECT

        -- Date
        CAST(date AS DATE) AS event_date,

        -- Advertiser
        CAST(advertiser_id AS STRING) AS advertiser_id,
        CAST(advertiser AS STRING) AS advertiser_name,

        -- Campaign (Insertion Order)
        CAST(insertion_order_id AS STRING) AS campaign_id,
        CAST(insertion_order AS STRING) AS campaign_name,
        CAST(partner_id AS STRING) AS campaign_partner_id,
        CAST(partner AS STRING) AS campaign_partner_name,

        -- Media Buy (Line Item)
        CAST(line_item_id AS STRING) AS media_buy_id,
        CAST(line_item AS STRING) AS media_buy_name,

        -- Video Group (YouTube Ad Group)
        CAST(youtube_ad_group_id AS STRING) AS video_group_id,
        CAST(youtube_ad_group AS STRING) AS video_group_title,

        -- Platform Attributes (Age & Gender)
        {{ dbt_measure_utils.generate_surrogate_key(['age__youtube_', 'gender']) }} AS platform_attributes_id,
        CAST(age__youtube_ AS STRING) AS age,
        CAST(gender AS STRING) AS gender,

        -- Dimensions
        CAST(advertiser_currency AS STRING) AS currency,

        -- Delivery Metrics
        COALESCE(CAST(clicks AS INTEGER), 0) AS clicks,
        COALESCE(CAST(impressions AS INTEGER), 0) AS impressions,

        -- Cost Metrics
        COALESCE(CAST(revenue__adv_currency_ AS NUMERIC), 0) AS costs,

        -- Video Metrics
        COALESCE(CAST(first_quartile_views__video_ AS INTEGER), 0) AS video_completions_25_perc,
        COALESCE(CAST(midpoint_views__video_ AS INTEGER), 0) AS video_completions_50_perc,
        COALESCE(CAST(third_quartile_views__video_ AS INTEGER), 0) AS video_completions_75_perc,
        COALESCE(CAST(complete_views__video_ AS INTEGER), 0) AS video_completions,
        COALESCE(CAST(trueview__views AS INTEGER), 0) AS video_views,

        -- Metadata
        table_suffix

    FROM source
)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
        'event_date',
        'advertiser_id',
        'campaign_id',
        'media_buy_id',
        'video_group_id',
        'platform_attributes_id',
        'currency',
        'table_suffix'
    ]) }} AS unique_identifier_key,
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp
FROM transformations
