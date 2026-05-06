{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}


{{
    config(
        schema = "analytics",
        tags = ["analytics", "google_ads"],
        enabled = var('include_google_ads', false)
    )
}}

WITH stg_google_ads__adgroup__audience AS (
    SELECT * FROM {{ ref('stg_google_ads__adgroup__audience') }}
    WHERE
        1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'event_date') }}
),

dedup_stg_google_ads__adgroup__audience AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                event_date,
                advertiser_id,
                campaign_id,
                media_buy_id,
                audience_id,
                currency
            ORDER BY event_date DESC
        ) AS row_num
    FROM stg_google_ads__adgroup__audience
    QUALIFY row_num = 1
),

aggregated_google_ads__adgroup__audience AS (
    SELECT

        -- Date
        event_date,

        -- Advertiser
        advertiser_id,

        -- Campaign
        campaign_id,

        -- Media Buy (Ad Group)
        media_buy_id,

        -- Audience
        audience_id,

        -- Currency & Cost Metrics
        currency,
        SUM(costs) AS costs,

        -- Delivery Metrics
        SUM(impressions) AS impressions,
        SUM(clicks) AS clicks,

        -- Conversion Metrics
        SUM(interactions) AS interactions,
        SUM(conversions) AS conversions,

        -- Metadata
        MAX(insertion_timestamp) AS insertion_timestamp

    FROM dedup_stg_google_ads__adgroup__audience
    {{ dbt_measure_utils.group_by (n = 6) }}

)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
        'event_date',
        'advertiser_id',
        'campaign_id',
        'media_buy_id',
        'audience_id',
        'currency'
    ]) }} AS unique_identifier_key,
    *
FROM aggregated_google_ads__adgroup__audience
