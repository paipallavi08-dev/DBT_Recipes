{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}
{% set source_columns = adapter.get_columns_in_relation(source('raw_google_cm360', "raw_google-cm360_ad-performance_*")) %}
{% set source_columns = source_columns | map(attribute="name") | list %}

{{
    config(
        schema = 'staging',
        tags = ["staging", "google_cm360"],
        enabled = var('include_google_cm360', false)
    )
}}

WITH

source AS (
    SELECT
        *,
        _TABLE_SUFFIX AS table_suffix
    FROM {{ source('raw_google_cm360', 'raw_google-cm360_ad-performance_*') }}
    WHERE
        1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'date') }}
),

transformations AS (

    SELECT

        CAST(date AS DATE) AS event_date,

        -- Advertiser
        CAST(advertiser_id AS STRING) AS advertiser_id,
        CAST(advertiser AS STRING) AS advertiser_name,

        -- Campaign
        CAST(campaign_id AS STRING) AS campaign_id,
        CAST(campaign AS STRING) AS campaign_name,
        SAFE_CAST(campaign_start_date AS DATE) AS campaign_start_date,
        SAFE_CAST(campaign_end_date AS DATE) AS campaign_end_date,

        -- Media Buy
        CAST(placement_id AS STRING) AS media_buy_id,
        CAST(NULL AS STRING) AS placement_external_id, -- Placeholder column. Data retrieval currently not possible; availability in Adverity varies by profile and is inconsistent.
        CAST(placement AS STRING) AS media_buy_name,
        CAST(package_roadblock_id AS STRING) AS media_buy_package_id,
        CAST(package_roadblock AS STRING) AS media_buy_package_name,

        -- Ad
        CAST(ad_id AS STRING) AS ad_id,
        CAST(ad AS STRING) AS ad_name,

        -- Site
        CAST(site_id__cm360_ AS STRING) AS site_id,
        CAST(site__cm360_ AS STRING) AS site_name,
        CAST(site_keyname AS STRING) AS site_keyname,
        CAST(site__site_directory_ AS STRING) AS site_directory,
        CAST(site_id__site_directory_ AS STRING) AS site_directory_id,

        -- Creative
        CAST(creative_id AS STRING) AS creative_id,
        CAST(creative AS STRING) AS creative_name,
        CAST(placement_pixel_size AS STRING) AS creative_size,
        CAST(creative_type AS STRING) AS creative_type,

        -- Conversions
        CAST(activity_id AS STRING) AS conversion_id,

        -- Device
        {{ dbt_measure_utils.generate_surrogate_key(['platform_type']) }} AS device_id,
        CAST(platform_type AS STRING) AS device_category,

        -- Currency & Cost Metrics
        CAST(currency AS STRING) AS currency,
        COALESCE(CAST(media_cost AS NUMERIC), 0) AS costs,

        -- Delivery Metrics
        COALESCE(CAST(clicks AS INTEGER), 0) AS clicks,
        COALESCE(CAST(impressions AS INTEGER), 0) AS impressions,
        COALESCE(CAST(active_view__viewable_impressions AS INTEGER), 0) AS impressions_viewable,
        COALESCE(CAST(active_view__measurable_impressions AS INTEGER), 0) AS impressions_measurable,
        COALESCE(CAST(active_view__eligible_impressions AS INTEGER), 0) AS impressions_analyzed,

        -- Video Metrics
        COALESCE(CAST(video_first_quartile_completions AS INTEGER), 0) AS video_completions_25_perc,
        COALESCE(
            CAST(
                {% if 'video_midpoints' in source_columns %}
                    video_midpoints
                {% elif 'video_mid_points' in source_columns %}
                    video_mid_points
                {% else %}
                    0
                {% endif %} AS INTEGER
            ), 0
        ) AS video_completions_50_perc,
        COALESCE(CAST(video_third_quartile_completions AS INTEGER), 0) AS video_completions_75_perc,
        COALESCE(CAST(video_completions AS INTEGER), 0) AS video_completions,
        COALESCE(CAST(video_plays AS INTEGER), 0) AS video_plays,
        COALESCE(CAST(video_views AS INTEGER), 0) AS video_views,

        -- Conversion Metrics
        COALESCE(CAST(total_conversions AS NUMERIC), 0) AS conversions,
        COALESCE(CAST(total_revenue AS NUMERIC), 0) AS revenue,
        COALESCE(CAST(total_interactions AS INTEGER), 0) AS interactions,

        -- Booked Metrics
        COALESCE(CAST(booked_impressions AS NUMERIC), 0) AS impressions_booked,
        COALESCE(CAST(booked_clicks AS NUMERIC), 0) AS clicks_booked,
        COALESCE(CAST(planned_media_cost AS NUMERIC), 0) AS costs_booked,
        COALESCE(CAST(booked_viewable_impressions AS NUMERIC), 0) AS impressions_viewable_booked,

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
        'ad_id',
        'creative_id',
        'creative_size',
        'conversion_id',
        'device_id',
        'site_id',
        'table_suffix'
    ]) }} AS unique_identifier_key,
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp

FROM transformations
