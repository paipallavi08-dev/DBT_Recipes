{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        tags = ["warehouse", "reddit"],
        schema = 'warehouse',
        enabled = var('include_reddit', false)
    )
}}

WITH stg_reddit__ad AS (

    SELECT * FROM {{ ref('stg_reddit__ad') }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'event_date') }}
),

dedup_stg_reddit__ad AS (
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
    FROM stg_reddit__ad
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

        -- Currency
        currency,

        ARRAY[
            {{ generate_conversions__reddit('ADD_TO_CART') }},
            {{ generate_conversions__reddit('ADD_TO_WISHLIST') }},
            {{ generate_conversions__reddit('LEAD') }},
            {{ generate_conversions__reddit('PURCHASE') }},
            {{ generate_conversions__reddit('SIGNUP') }},
            {{ generate_conversions__reddit('CUSTOM') }},
            {{ generate_conversions__reddit('CUSTOM_EVENT_1') }},
            {{ generate_conversions__reddit('CUSTOM_EVENT_2') }},
            {{ generate_conversions__reddit('CUSTOM_EVENT_3') }},
            {{ generate_conversions__reddit('CUSTOM_EVENT_4') }},
            {{ generate_conversions__reddit('CUSTOM_EVENT_5') }},
            {{ generate_conversions__reddit('CUSTOM_EVENT_6') }},
            {{ generate_conversions__reddit('CUSTOM_EVENT_7') }},
            {{ generate_conversions__reddit('CUSTOM_EVENT_8') }},
            {{ generate_conversions__reddit('CUSTOM_EVENT_9') }},
            {{ generate_conversions__reddit('CUSTOM_EVENT_10') }},
            {{ generate_conversions__reddit('CUSTOM_EVENT_11') }},
            {{ generate_conversions__reddit('CUSTOM_EVENT_12') }},
            {{ generate_conversions__reddit('CUSTOM_EVENT_13') }},
            {{ generate_conversions__reddit('CUSTOM_EVENT_14') }},
            {{ generate_conversions__reddit('CUSTOM_EVENT_15') }},
            {{ generate_conversions__reddit('CUSTOM_EVENT_16') }},
            {{ generate_conversions__reddit('CUSTOM_EVENT_17') }},
            {{ generate_conversions__reddit('CUSTOM_EVENT_18') }},
            {{ generate_conversions__reddit('CUSTOM_EVENT_19') }},
            {{ generate_conversions__reddit('CUSTOM_EVENT_20') }}
        ] AS conversions,

        insertion_timestamp
    FROM dedup_stg_reddit__ad
),

aggregated_reddit__conversion AS (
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

        -- Currency
        currency,

        -- Conversions
        {{ dbt_measure_utils.generate_surrogate_key(['conversions.conversion_name']) }} AS conversion_id,
        conversions.conversion_name AS conversion_name,
        conversions.conversion_category AS conversion_category,

        -- Conversion Metrics
        conversions.conversions AS conversions,

        -- Metadata
        insertion_timestamp


    FROM conversion_tags
        CROSS JOIN UNNEST(conversions) AS conversions

)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
        'event_date',
        'advertiser_id',
        'campaign_id',
        'media_buy_id',
        'creative_id',
        'currency',
        'conversion_id'
    ]) }} AS unique_identifier_key,
    *
FROM aggregated_reddit__conversion
