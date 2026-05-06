{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = 'analytics',
        tags = ["analytics", "google_sa360"],
        enabled = var('include_google_sa360', false)
    )
}}

WITH dwh_google_sa360__adgroup AS (
    SELECT * FROM {{ ref('dwh_google_sa360__adgroup') }}
    WHERE
        1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'event_date') }}
),

aggregated_google_sa360__adgroup AS (
    SELECT

        -- Date
        event_date,

        -- Advertiser
        advertiser_id,

        -- Campaign
        campaign_id,

        -- Media Buy
        media_buy_id,

        -- Site
        site_id,

        -- Device
        device_id,

        -- Currency
        currency,

        -- Cost Metrics
        {{ dbt_measure_utils.convert_micros('costs') }} AS costs,

        -- Delivery Metrics
        clicks,
        impressions,

        -- Search Metrics
        search_rank_lost_top_impression_share,
        search_lost_impression_share_rank,
        search_absolute_top_impression_share,
        absolute_top_impression_percentage,
        top_impression_percentage,
        search_impression_share,
        search_top_impression_share,
        content_impression_share,
        content_lost_impression_share_rank,
        search_lost_absolute_top_impression_share_rank,

        -- Conversion Metrics
        post_impression_conversions,

        -- Metadata
        insertion_timestamp

    FROM dwh_google_sa360__adgroup
)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
        'event_date',
        'advertiser_id',
        'campaign_id',
        'media_buy_id',
        'site_id',
        'device_id',
        'currency'
    ]) }} AS unique_identifier_key,
    *
FROM aggregated_google_sa360__adgroup
