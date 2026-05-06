{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        tags = ["analytics", "tiktok"],
        schema = 'analytics',
        enabled = var('include_tiktok', false)
    )
}}

WITH staged_tiktok__ad_conversion AS (
    SELECT * FROM {{ ref('stg_tiktok__ad_conversion') }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'event_date') }}
),

dedup_staged_tiktok__ad_conversion AS (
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
                device_id,
                currency
            ORDER BY event_date DESC
        ) AS row_num
    FROM staged_tiktok__ad_conversion
    QUALIFY row_num = 1
),

aggregated_tiktok__ad AS (
    SELECT
        event_date,
        advertiser_id,
        campaign_id,
        media_buy_id,
        creative_id,
        conversion_id,
        device_id,
        currency,

        -- Metrics
        SUM(conversions) AS conversions,
        SUM(revenue) AS revenue,
        SUM(form_submissions_website) AS form_submissions_website,
        SUM(form_submissions_tiktok) AS form_submissions_tiktok,
        SUM(form_submissions_offline) AS form_submissions_offline,
        SUM(engaged_views) AS engaged_views,

        -- Metadata
        MAX(insertion_timestamp) AS insertion_timestamp

    FROM dedup_staged_tiktok__ad_conversion
    {{ dbt_measure_utils.group_by (n = 8) }}

)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
        'event_date',
        'advertiser_id',
        'campaign_id',
        'media_buy_id',
        'creative_id',
        'conversion_id',
        'device_id',
        'currency'
    ]) }} AS unique_identifier_key,
    {{ dbt_measure_utils.generate_entity_hierarchy_id() }} AS entity_hierarchy_id,
    *
FROM aggregated_tiktok__ad
