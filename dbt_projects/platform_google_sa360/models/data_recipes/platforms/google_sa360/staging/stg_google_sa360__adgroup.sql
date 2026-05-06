{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = "staging",
        tags = ["staging", "google_sa360"],
        enabled = var('include_google_sa360', false)
    )
}}

WITH

source AS (
    SELECT
        *,
        _TABLE_SUFFIX AS table_suffix
    FROM {{ source('raw_google_sa360', 'raw_google-search-ads_ad-performance_*') }}
    WHERE
        1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'CAST(date AS DATE)') }}
),

transformations AS (

    SELECT

        -- Date
        CAST(date AS DATE) AS event_date,

        -- Account
        {{ dbt_measure_utils.generate_surrogate_key(['customer_account_type']) }} AS site_id,
        CAST(customer_account_type AS STRING) AS site_name,

        -- Device
        {{ dbt_measure_utils.generate_surrogate_key(['device']) }} AS device_id,
        CAST(device AS STRING) AS device_category,

        -- Advertiser
        CAST(customer_id AS STRING) AS advertiser_id,
        CAST(customer_descriptive_name AS STRING) AS advertiser_name,
        CAST(customer_manager_id AS STRING) AS customer_manager_id,
        CAST(customer_manager_descriptive_name AS STRING) AS campaign_agency,
        CAST(customer_sub_manager_id AS STRING) AS campaign_advertiser_id,
        CAST(customer_sub_manager_descriptive_name AS STRING) AS campaign_advertiser_name,

        -- Campaign
        CAST(campaign_id AS STRING) AS campaign_id,
        CAST(campaign_name AS STRING) AS campaign_name,

        -- Media Buy
        CAST(ad_group_id AS STRING) AS media_buy_id,
        CAST(ad_group_name AS STRING) AS media_buy_name,

        -- Country
        CAST(ad_group_criterion_location_geo_target_constant_name AS STRING) AS country,

        -- Cost Metrics
        COALESCE(CAST(cost_micros AS NUMERIC), 0) AS costs,

        -- Delivery Metrics
        COALESCE(CAST(clicks AS INTEGER), 0) AS clicks,
        COALESCE(CAST(impressions AS INTEGER), 0) AS impressions,

        -- Search Metrics
        COALESCE(CAST(search_rank_lost_top_impression_share AS NUMERIC), 0) AS search_rank_lost_top_impression_share,
        COALESCE(CAST(search_rank_lost_impression_share AS NUMERIC), 0) AS search_lost_impression_share_rank,
        COALESCE(CAST(search_absolute_top_impression_share AS NUMERIC), 0) AS search_absolute_top_impression_share,
        COALESCE(CAST(absolute_top_impression_percentage AS NUMERIC), 0) AS absolute_top_impression_percentage,
        COALESCE(CAST(top_impression_percentage AS NUMERIC), 0) AS top_impression_percentage,
        COALESCE(CAST(search_impression_share AS NUMERIC), 0) AS search_impression_share,
        COALESCE(CAST(search_top_impression_share AS NUMERIC), 0) AS search_top_impression_share,
        COALESCE(CAST(content_impression_share AS NUMERIC), 0) AS content_impression_share,
        COALESCE(CAST(content_rank_lost_impression_share AS NUMERIC), 0) AS content_lost_impression_share_rank,
        COALESCE(CAST(search_rank_lost_absolute_top_impression_share AS NUMERIC), 0) AS search_lost_absolute_top_impression_share_rank, -- (ignore long line rule) noqa: L016

        -- Conversion Metrics
        COALESCE(CAST(client_account_view_through_conversions AS INTEGER), 0) AS post_impression_conversions,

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
        'site_id',
        'device_id',
        'country',
        'table_suffix'
    ]) }} AS unique_identifier_key,
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp

FROM transformations
