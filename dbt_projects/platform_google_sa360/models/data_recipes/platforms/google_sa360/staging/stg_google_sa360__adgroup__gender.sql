{{ dbt_measure_utils.standardised_materialisation_config('incremental', 'insert_overwrite') }}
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
    FROM {{ source('raw_google_sa360', 'raw_google-search-ads_gender-ad-group_*') }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'date') }}
),

transformations AS (

    SELECT

        -- Date
        CAST(date AS DATE) AS event_date,

        -- Advertiser
        CAST(customer_id AS STRING) AS advertiser_id,
        CAST(customer_descriptive_name AS STRING) AS advertiser_name,

        -- Campaign
        CAST(campaign_id AS STRING) AS campaign_id,
        CAST(campaign_name AS STRING) AS campaign_name,

        -- Media Buy (Ad Group)
        CAST(ad_group_id AS STRING) AS media_buy_id,
        CAST(ad_group_name AS STRING) AS media_buy_name,

        -- Demographics - Gender only (multi-source pattern)
        -- Generate platform_attributes_id with 'gender' type label to distinguish from age
        {{ dbt_measure_utils.generate_surrogate_key(['ad_group_criterion_gender_type', "'gender'"]) }} AS platform_attributes_id,
        CAST(ad_group_criterion_gender_type AS STRING) AS gender,

        -- Currency
        CAST(customer_currency_code AS STRING) AS currency,

        -- Cost Metrics
        {{ dbt_measure_utils.convert_micros('cost_micros') }} AS costs,

        -- Delivery Metrics
        COALESCE(CAST(clicks AS INTEGER), 0) AS clicks,
        COALESCE(CAST(impressions AS INTEGER), 0) AS impressions,

        -- Conversion Metrics
        COALESCE(CAST(all_conversions AS NUMERIC), 0) AS conversions,
        COALESCE(CAST(all_conversions_value AS NUMERIC), 0) AS revenue,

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
            'platform_attributes_id',
            'currency',
            'table_suffix'
        ]) }} AS unique_identifier_key,
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp

FROM transformations
