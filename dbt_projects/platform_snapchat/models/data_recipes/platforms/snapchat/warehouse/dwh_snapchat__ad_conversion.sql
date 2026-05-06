{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = "warehouse",
        tags = ["warehouse", "snapchat"],
        enabled = var('include_snapchat', false)
    )
}}

WITH stg_snapchat__ad AS (
    SELECT * FROM {{ ref('stg_snapchat__ad') }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'event_date') }}
),

dedup_stg_snapchat__ad AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                event_date,
                advertiser_id,
                campaign_id,
                media_buy_id,
                creative_id,
                currency
            ORDER BY event_date DESC
        ) AS row_num
    FROM stg_snapchat__ad
    QUALIFY row_num = 1
),

conversion_tags AS (

    SELECT

        event_date,
        advertiser_id,
        campaign_id,
        media_buy_id,
        creative_id,
        ARRAY[
            {{ generate_conversions__snapchat('ad_view') }},
            {{ generate_conversions__snapchat('add_billing') }},
            {{ generate_conversions__snapchat('add_cart') }},
            {{ generate_conversions__snapchat('add_to_wishlist') }},
            {{ generate_conversions__snapchat('page_views') }},
            {{ generate_conversions__snapchat('purchases') }},
            {{ generate_conversions__snapchat('save') }},
            {{ generate_conversions__snapchat('searches') }},
            {{ generate_conversions__snapchat('share') }},
            {{ generate_conversions__snapchat('sign_ups') }},
            {{ generate_conversions__snapchat('start_checkout') }},
            {{ generate_conversions__snapchat('subscribe') }},
            {{ generate_conversions__snapchat('view_content') }},
            {{ generate_conversions__snapchat('custom_event_1') }},
            {{ generate_conversions__snapchat('custom_event_2') }},
            {{ generate_conversions__snapchat('custom_event_3') }},
            {{ generate_conversions__snapchat('custom_event_4') }},
            {{ generate_conversions__snapchat('custom_event_5') }}
        ] AS conversions,
        insertion_timestamp
    FROM dedup_stg_snapchat__ad
),

aggregated_snapchat__conversions AS (
    SELECT

        event_date,

        advertiser_id,
        campaign_id,
        media_buy_id,
        creative_id,

        -- Conversions
        {{ dbt_measure_utils.generate_surrogate_key(['conversions.conversion_name']) }} AS conversion_id,
        conversions.conversion_name AS conversion_name,
        conversions.conversion_category AS conversion_category,

        -- Conversion Metrics
        SUM(conversions.conversions) AS conversions,
        SUM(conversions.post_impression_conversions) AS post_impression_conversions,
        SUM(conversions.post_click_conversions) AS post_click_conversions,

        -- Metadata
        MAX(insertion_timestamp) AS insertion_timestamp


    FROM conversion_tags
        CROSS JOIN UNNEST(conversions) AS conversions
    {{ dbt_measure_utils.group_by (n = 8) }}
)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
        'event_date',
        'advertiser_id',
        'campaign_id',
        'media_buy_id',
        'creative_id',
        'conversion_id'
    ]) }} AS unique_identifier_key,
    *
FROM aggregated_snapchat__conversions
