{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        tags = ["staging", "line_ads"],
        schema = 'staging',
        enabled = var('include_line_ads', false)
    )
}}

WITH

source AS (
    SELECT
        *,
        _TABLE_SUFFIX AS table_suffix
    FROM {{ source('raw_line_ads', 'raw_line-ads_ad-performance_*') }}
    WHERE
        1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'CAST(__day_ AS DATE)') }}
),

transformations AS (

    SELECT

        -- Date
        CAST(__day_ AS DATE) AS event_date,

        -- Advertiser
        CAST(ad_account_id AS STRING) AS advertiser_id,
        CAST(ad_account_name AS STRING) AS advertiser_name,

        -- Campaign
        CAST(campaign_id AS STRING) AS campaign_id,
        CAST(campaign_name AS STRING) AS campaign_name,
        CAST(campaign_objective AS STRING) AS campaign_category,

        -- Media Buy
        CAST(ad_group_id AS STRING) AS media_buy_id,
        CAST(ad_group_name AS STRING) AS media_buy_name,

        -- Creative
        CAST(ad_id AS STRING) AS creative_id,
        CAST(ad_name AS STRING) AS creative_name,

        -- Currency and Cost Metrics
        CAST(currency AS STRING) AS currency,
        COALESCE(CAST(cost AS NUMERIC), 0) AS costs,

        -- Delivery Metrics
        COALESCE(CAST(clicks AS INTEGER), 0) AS clicks,
        COALESCE(CAST(cv__conversions_ AS INTEGER), 0) AS impressions,
        COALESCE(CAST(viewable_impressions AS INTEGER), 0) AS impressions_viewable,

        -- Conversion Metrics
        COALESCE(CAST(purchase AS INTEGER), 0) AS purchases,
        COALESCE(CAST(cv__purchased_ AS INTEGER), 0) AS cv_purchased,
        COALESCE(CAST(cv__conversions_ AS INTEGER), 0) AS conversions,
        COALESCE(CAST(installs__clicks_and_views_ AS INTEGER), 0) AS app_installs_clicks_and_views,
        COALESCE(CAST(installs__clicks_ AS INTEGER), 0) AS app_installs_clicks,
        COALESCE(CAST(installs__views_ AS INTEGER), 0) AS app_installs_views,
        COALESCE(CAST(open AS INTEGER), 0) AS open,

        -- Video Metrics
        COALESCE(CAST(video__viewed_for_at_least_three_seconds_ AS INTEGER), 0) AS video_views_3_seconds,
        COALESCE(CAST(video__100__watched_ AS INTEGER), 0) AS video_completions,
        COALESCE(CAST(video__25__watched_ AS INTEGER), 0) AS video_completions_25_perc,
        COALESCE(CAST(video__50__watched_ AS INTEGER), 0) AS video_completions_50_perc,
        COALESCE(CAST(video__75__watched_ AS INTEGER), 0) AS video_completions_75_perc,
        COALESCE(CAST(video__95__watched_ AS INTEGER), 0) AS video_completions_95_perc,

        -- Metadata
        table_suffix AS table_suffix

    FROM source

)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
            'event_date',
            'advertiser_id',
            'campaign_id',
            'media_buy_id',
            'creative_id'
        ]) }} AS unique_identifier_key,
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp
FROM transformations
