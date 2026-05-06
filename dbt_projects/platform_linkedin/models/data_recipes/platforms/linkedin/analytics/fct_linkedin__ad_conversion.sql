{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "linkedin"],
        enabled = var('include_linkedin', false)
    )
}}

WITH stg_linkedin__ad_conversion AS (
    SELECT * FROM {{ ref('stg_linkedin__ad_conversion') }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'event_date') }}
),

dedup_stg_linkedin__ad_conversion AS (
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
                currency,
                campaign_targeting_criteria_included
            ORDER BY event_date DESC
        ) AS row_num
    FROM stg_linkedin__ad_conversion
    QUALIFY row_num = 1
),

aggregated_linkedin__ad_conversion AS (
    SELECT

        event_date,

        advertiser_id,
        campaign_id,
        creative_id,
        media_buy_id,
        conversion_id,

        -- Currency & Cost Metrics
        currency,

        -- Conversion Metrics
        SUM(post_click_conversions) AS post_click_conversions,
        SUM(post_impression_conversions) AS post_impression_conversions,
        SUM(revenue) AS revenue,
        SUM(conversions) AS conversions,
        SUM(lead_form_opens) AS lead_form_opens,

        -- Metadata
        MAX(insertion_timestamp) AS insertion_timestamp

    FROM dedup_stg_linkedin__ad_conversion
    {{ dbt_measure_utils.group_by (n = 7) }}

)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
            'event_date',
            'advertiser_id',
            'campaign_id',
            'media_buy_id',
            'creative_id',
            'conversion_id',
            'currency'
        ]) }} AS unique_identifier_key,
    {{ dbt_measure_utils.generate_entity_hierarchy_id() }} AS entity_hierarchy_id,
    *
FROM aggregated_linkedin__ad_conversion
