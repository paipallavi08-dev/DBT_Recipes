{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        tags = ["warehouse", "pinterest"],
        schema = 'warehouse',
        enabled = var('include_pinterest', false)
    )
}}

WITH stg_pinterest__ad AS (

    SELECT * FROM {{ ref('stg_pinterest__ad') }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'event_date') }}
),

dedup_stg_pinterest__ad AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                event_date,
                advertiser_id,
                campaign_id,
                media_buy_id,
                creative_id
            ORDER BY event_date DESC
        ) AS row_num
    FROM stg_pinterest__ad
    QUALIFY row_num = 1
),


conversion_tags AS (

    SELECT

        -- Date
        event_date,

        -- Advertiser
        advertiser_id,

        -- Campaign
        campaign_id,

        -- Media Buy
        media_buy_id,

        -- Creative
        creative_id,

        ARRAY[
            {{ generate_conversions__pinterest('CHECKOUT') }},
            {{ generate_conversions__pinterest('PAGE_VISIT') }},
            {{ generate_conversions__pinterest('CUSTOM') }},
            {{ generate_conversions__pinterest('ADD_TO_CART') }}
        ] AS conversions,

        insertion_timestamp
    FROM dedup_stg_pinterest__ad
),

aggregated_pinterest__conversion AS (
    SELECT

        -- Date
        event_date,

        -- Advertiser
        advertiser_id,

        -- Campaign
        campaign_id,

        -- Media Buy
        media_buy_id,

        -- Creative
        creative_id,

        -- Conversions
        {{ dbt_measure_utils.generate_surrogate_key(['conversions.conversion_name']) }} AS conversion_id,
        conversions.conversion_name AS conversion_name,
        conversions.conversion_category AS conversion_category,

        -- Conversion Metrics
        SUM(conversions.post_click_conversions) AS post_click_conversions,
        SUM(conversions.post_view_conversions) AS post_view_conversions,

        -- Revenue Metrics
        SUM(post_click_revenue) AS post_click_revenue,
        SUM(post_view_revenue) AS post_view_revenue,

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
FROM aggregated_pinterest__conversion
