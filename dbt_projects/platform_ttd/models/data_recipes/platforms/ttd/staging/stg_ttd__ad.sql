{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = 'staging',
        tags = ["staging", "ttd"],
        enabled = var('include_ttd', false) 
    )
}}

WITH

source AS (
    SELECT
        *,
        _TABLE_SUFFIX AS table_suffix
    FROM {{ source('raw_ttd', 'raw_ttd-performance_report_*') }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'date') }}
),

transformations AS (

    SELECT

         {{ dbt_measure_utils.generate_surrogate_key([
            'date',
            'advertiser_id',
            'campaign_id',
            'creative_id',
            'ad_group_id',
            'device_make',
            'device_model',
            'device_type',
            'partner_currency_code',
            'table_suffix'
        ]) }} AS unique_identifier_key,

        CAST(date AS DATE) AS event_date,

        -- Advertiser
        CAST(advertiser_id AS STRING) AS advertiser_id,
        CAST(advertiser AS STRING) AS advertiser_name,

        -- Campaign
        CAST(campaign_id AS STRING) AS campaign_id,
        CAST(campaign AS STRING) AS campaign_name,


        -- Media Buy
        CAST(ad_group_id AS STRING) AS media_buy_id,
        CAST(ad_group AS STRING) AS media_buy_name,
        CAST(ad_format AS STRING) AS media_buy_format,
        CAST(media_type AS STRING) AS media_buy_type,

        -- Creative
        CAST(creative_id AS STRING) AS creative_id,
        CAST(creative AS STRING) AS creative_name,
        CAST(media_type AS STRING) AS creative_type,

        -- Device
        CAST(device_make AS STRING) AS device_make,
        CAST(device_model AS STRING) AS device_model,
        CAST(device_type AS STRING) AS device_type,

        -- Partner
        CAST(partner_currency_code AS STRING) AS currency,
        CAST(partner_id AS STRING) AS partner_id,
        CAST(partner_name AS STRING) AS partner_name,

        -- Measures
        CAST(clicks AS INTEGER) AS clicks,
        CAST(impressions AS INTEGER) AS impressions,
        CAST(bids AS INTEGER) AS booked_impressions,
        CAST(REPLACE(advertiser_cost__adv_currency_, ',', '.') AS NUMERIC) AS costs,
        CAST(REPLACE(media_cost__adv_currency_, ',', '.') AS NUMERIC) AS media_cost_adv_currency,
        CAST(REPLACE(media_cost__usd_, ',', '.') AS NUMERIC) AS media_cost_usd,
        CAST(REPLACE(data_cost__adv_currency_, ',', '.') AS NUMERIC) AS data_cost_adv_currency,
        CAST(REPLACE(data_cost__usd_, ',', '.') AS NUMERIC) AS data_cost_usd,
        CAST(REPLACE(additional_fee_cost__adv_currency_, ',', '.') AS NUMERIC) AS additional_fee_cost_adv_currency,
        CAST(REPLACE(additional_fee_cost__usd_, ',', '.') AS NUMERIC) AS additional_fee_cost_usd,
        CAST(REPLACE(fee_features_cost__adv_currency_, ',', '.') AS NUMERIC) AS fee_features_cost_adv_currency,
        CAST(REPLACE(fee_features_cost__usd_, ',', '.') AS NUMERIC) AS fee_features_cost_usd,
        CAST(REPLACE(partner_cost__adv_currency_, ',', '.') AS NUMERIC) AS partner_cost_adv_currency,
        CAST(REPLACE(partner_cost__usd_, ',', '.') AS NUMERIC) AS partner_cost_usd,
        CAST(REPLACE(ttd_cost__adv_currency_, ',', '.') AS NUMERIC) AS ttd_cost_adv_currency,
        CAST(REPLACE(ttd_cost__usd_, ',', '.') AS NUMERIC) AS ttd_cost_usd,
        CAST(player_25__complete AS INTEGER) AS video_completions_25_perc,
        CAST(player_50__complete AS INTEGER) AS video_completions_50_perc,
        CAST(player_75__complete AS INTEGER) AS video_completions_75_perc,
        CAST(player_completed_views AS INTEGER) AS video_completions,
        CAST(player_mute AS INTEGER) AS video_mutes,
        CAST(player_unmute AS INTEGER) AS video_unmutes,
        CAST(player_pause AS INTEGER) AS video_pauses,
        CAST(player_views AS INTEGER) AS video_views,
        CAST(player_starts AS INTEGER) AS video_starts,
        CAST(player_playing_event AS INTEGER) AS video_plays,
        CURRENT_TIMESTAMP() AS insertion_timestamp,
        table_suffix AS table_suffix

        -- TODO: Conversion metrics are currently being investigated as they do not appear in all data streams
        -- Conversion Measures
        -- `n01___click_conversion` AS click_conversions_1,
        -- `n02___click_conversion` AS click_conversions_2,
        -- `n03___click_conversion` AS click_conversions_3,
        -- `n04___click_conversion` AS click_conversions_4,
        -- `n05___click_conversion` AS click_conversions_5,

        -- `n01___total_click___view_conversions` AS conversions_1,
        -- `n02___total_click___view_conversions` AS conversions_2,
        -- `n03___total_click___view_conversions` AS conversions_3,
        -- `n04___total_click___view_conversions` AS conversions_4,
        -- `n05___total_click___view_conversions` AS conversions_5,

        -- `n01___view_through_conversion` AS view_conversions_1,
        -- `n02___view_through_conversion` AS view_conversions_2,
        -- `n03___view_through_conversion` AS view_conversions_3,
        -- `n04___view_through_conversion` AS view_conversions_4,
        -- `n05___view_through_conversion` AS view_conversions_5

    FROM source

),

remove_duplicates AS (

    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                unique_identifier_key
            ORDER BY event_date DESC
        ) AS row_num

    FROM transformations
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num) FROM remove_duplicates
