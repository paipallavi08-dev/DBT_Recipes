{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = "warehouse",
        tags = ["warehouse", "snapchat"],
        enabled = var('include_snapchat', false)
    )
}}

WITH stg_snapchat__ad__age_gender AS (
    SELECT * FROM {{ ref('stg_snapchat__ad__age_gender') }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'event_date') }}
),

dedup_stg_snapchat__ad__age_gender AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                event_date,
                advertiser_id,
                campaign_id,
                media_buy_id,
                creative_id,
                platform_attributes_id,
                currency
            ORDER BY event_date DESC
        ) AS row_num
    FROM stg_snapchat__ad__age_gender
    QUALIFY row_num = 1
),

conversion_tags AS (

    SELECT

        event_date,
        advertiser_id,
        campaign_id,
        media_buy_id,
        creative_id,
        platform_attributes_id,
        currency,
        ARRAY[
            {{ generate_conversions_only__snapchat('ad_view') }},
            {{ generate_conversions_only__snapchat('add_billing') }},
            {{ generate_conversions_only__snapchat('add_cart') }},
            {{ generate_conversions_only__snapchat('add_to_wishlist') }},
            {{ generate_conversions_only__snapchat('page_views') }},
            {{ generate_conversions_only__snapchat('purchases') }},
            {{ generate_conversions_only__snapchat('save') }},
            {{ generate_conversions_only__snapchat('searches') }},
            {{ generate_conversions_only__snapchat('share') }},
            {{ generate_conversions_only__snapchat('sign_ups') }},
            {{ generate_conversions_only__snapchat('start_checkout') }},
            {{ generate_conversions_only__snapchat('subscribe') }},
            {{ generate_conversions_only__snapchat('view_content') }},
            {{ generate_conversions_only__snapchat('custom_event_1') }},
            {{ generate_conversions_only__snapchat('custom_event_2') }},
            {{ generate_conversions_only__snapchat('custom_event_3') }},
            {{ generate_conversions_only__snapchat('custom_event_4') }},
            {{ generate_conversions_only__snapchat('custom_event_5') }}
        ] AS conversions,
        insertion_timestamp
    FROM dedup_stg_snapchat__ad__age_gender
),

aggregated_snapchat__conversions AS (
    SELECT

        event_date,

        advertiser_id,
        campaign_id,
        media_buy_id,
        creative_id,
        platform_attributes_id,
        currency,

        -- Conversions
        {{ dbt_measure_utils.generate_surrogate_key(['conversions.conversion_name']) }} AS conversion_id,
        conversions.conversion_name AS conversion_name,
        conversions.conversion_category AS conversion_category,

        -- Conversion Metrics
        SUM(conversions.conversions) AS conversions,

        -- Metadata
        MAX(insertion_timestamp) AS insertion_timestamp

    FROM conversion_tags
        CROSS JOIN UNNEST(conversions) AS conversions
    {{ dbt_measure_utils.group_by (n = 10) }}
)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
        'event_date',
        'advertiser_id',
        'campaign_id',
        'media_buy_id',
        'creative_id',
        'conversion_id',
        'platform_attributes_id',
        'currency'
    ]) }} AS unique_identifier_key,
    *
FROM aggregated_snapchat__conversions
