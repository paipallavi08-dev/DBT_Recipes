{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = "staging",
        tags = ["staging", "google_ads"],
        enabled = var('include_google_ads', false)
    )
}}

WITH
source AS (
    SELECT
        *,
        _TABLE_SUFFIX AS table_suffix
    FROM {{ source('raw_google_ads', 'raw_google-ads_ad-group-audience-view_*') }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'day') }}
),

transformations AS (
    SELECT

        -- Date
        CAST(day AS DATE) AS event_date,

        -- Advertiser
        CAST(customer_id AS STRING) AS advertiser_id,
        CAST(customer_name AS STRING) AS advertiser_name,

        -- Campaign
        CAST(campaign_id AS STRING) AS campaign_id,
        CAST(campaign AS STRING) AS campaign_name,

        -- Media Buy (Ad Group)
        CAST(ad_group_id AS STRING) AS media_buy_id,
        CAST(ad_group AS STRING) AS media_buy_name,

        -- Audience
        -- ad_group_criterion can differ depending on the report_type during ingestion
        CAST(ad_group_criterion_id AS STRING) AS audience_id,
        CAST(ad_group_criterion_type AS STRING) AS audience_type,
        CAST(audience_view_name AS STRING) AS audience_name,
        CAST(audience_view_resource_name AS STRING) AS audience_view_resource_name,

        -- Currency & Cost Metrics
        CAST(currency AS STRING) AS currency,
        COALESCE(CAST(cost AS NUMERIC), 0) AS costs,

        -- Delivery Metrics
        COALESCE(CAST(impressions AS INTEGER), 0) AS impressions,
        COALESCE(CAST(clicks AS INTEGER), 0) AS clicks,

        -- Conversion Metrics
        COALESCE(CAST(interactions AS INTEGER), 0) AS interactions,
        COALESCE(CAST(conversions AS NUMERIC), 0) AS conversions,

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
        'audience_id',
        'currency',
        'table_suffix'
    ]) }} AS unique_identifier_key,
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp
FROM transformations
