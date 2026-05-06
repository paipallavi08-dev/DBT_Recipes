{{ dbt_measure_utils.standardised_materialisation_config('incremental', 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = 'analytics',
        tags = ["analytics", "gemius"],
        enabled = var('include_gemius', false) 
    )
}}

WITH stg_gemius__ad AS (
    SELECT * FROM {{ ref('stg_gemius__ad') }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'event_date') }}
),

dedup_stg_gemius__ad AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                event_date,
                campaign_id,
                creative_id,
                site_id,
                media_buy_id
            ORDER BY event_date DESC
        ) AS row_num
    FROM stg_gemius__ad
    QUALIFY row_num = 1
),

aggregated_gemius__ad AS (
    SELECT

        event_date,

        -- Dimensions Reference
        CAST('N/A' AS STRING) AS advertiser_id,
        campaign_id,
        media_buy_id,
        site_id,
        creative_id,

        -- Measures
        SUM(actions) AS actions,
        SUM(clicks) AS clicks,
        SUM(impressions) AS impressions,
        SUM(leads) AS leads,
        SUM(interactions) AS interactions,
        AVG(frequency) AS frequency,
        SUM(in_screens) AS in_screens,
        AVG(reach) AS reach,
        MAX(real_users_reach_flag) AS real_users_reach_flag,

        -- Metadata
        MAX(insertion_timestamp) AS insertion_timestamp

    FROM dedup_stg_gemius__ad
    {{ dbt_measure_utils.group_by (n = 6) }}
)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
        'event_date',
        'campaign_id',
        'creative_id',
        'site_id',
        'media_buy_id'
    ]) }} AS unique_identifier_key,
    {{ dbt_measure_utils.generate_entity_hierarchy_id() }} AS entity_hierarchy_id,
    *
FROM aggregated_gemius__ad
