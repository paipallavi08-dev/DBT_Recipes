{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = "warehouse",
        tags = ["warehouse", "adform"],
        enabled = var('include_adform', false)
    )
}}

-- This model takes Adform ad-conversion-level data and joins with Adform campaign-client-dim data to fetch the currency details

WITH stg_adform__ad_conversion AS (
    SELECT * FROM {{ ref('stg_adform__ad_conversion') }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'event_date') }}
),

stg_adform__campaign_client_dim AS (
    SELECT
        advertiser_id,
        campaign_id,
        campaign_currency,
        ROW_NUMBER() OVER (
            PARTITION BY
                advertiser_id,
                campaign_id
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM {{ ref('stg_adform__campaign_client_dim') }}
    QUALIFY row_num = 1
),

dedup_stg_adform__ad_conversion AS (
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
                site_id
            ORDER BY event_date DESC
        ) AS row_num
    FROM stg_adform__ad_conversion
    QUALIFY row_num = 1
),

aggregated_adform__ad_conversions AS (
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

        -- Site
        site_id,

        -- Conversions
        conversion_id,

        -- Conversion Metrics
        SUM(conversions) AS conversions,
        SUM(post_impression_conversions) AS post_impression_conversions,
        SUM(post_click_conversions) AS post_click_conversions,
        SUM(post_impression_revenue) AS post_impression_revenue,
        SUM(post_click_revenue) AS post_click_revenue,
        SUM(post_impression_revenue + post_click_revenue) AS revenue

    FROM dedup_stg_adform__ad_conversion
    {{ dbt_measure_utils.group_by (n = 7) }}

),

add_currency_to_fct AS (
    SELECT
        -- Date
        fct.event_date,

        -- Advertiser
        fct.advertiser_id,

        -- Campaign
        fct.campaign_id,

        -- Media Buy
        fct.media_buy_id,

        -- Creative
        fct.creative_id,

        -- Site
        fct.site_id,

        -- Conversions
        fct.conversion_id,

        -- Currency
        dim.campaign_currency AS currency,

        -- Conversion Metrics
        fct.conversions,
        fct.post_impression_conversions,
        fct.post_click_conversions,
        fct.post_impression_revenue,
        fct.post_click_revenue,
        fct.revenue

    FROM aggregated_adform__ad_conversions AS fct
        LEFT JOIN stg_adform__campaign_client_dim AS dim
            ON
                fct.advertiser_id = dim.advertiser_id
                AND fct.campaign_id = dim.campaign_id
)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
        'event_date',
        'advertiser_id',
        'campaign_id',
        'media_buy_id',
        'creative_id',
        'site_id',
        'conversion_id',
        'currency'
    ]) }} AS unique_identifier_key,
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp
FROM add_currency_to_fct
