{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = "staging",
        tags = ["staging", "amazon_dsp"],
        enabled = var('include_amazon_dsp', false)
    )
}}

WITH

source AS (
    SELECT
        *,
        _TABLE_SUFFIX AS table_suffix
    FROM {{ source('raw_amazon_dsp', 'raw_amazon-dsp_audience-report_*') }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'date') }}
),

transformations AS (

    SELECT

        -- Date
        CAST(date AS DATE) AS event_date,

        -- Advertiser
        CAST(advertiserid AS STRING) AS advertiser_id,
        CAST(advertisername AS STRING) AS advertiser_name,

        -- Campaign
        CAST(orderid AS STRING) AS campaign_id,
        CAST(ordername AS STRING) AS campaign_name,

        -- Media Buy
        CAST(lineitemid AS STRING) AS media_buy_id,
        CAST(lineitemname AS STRING) AS media_buy_name,

        -- Segment
        CAST(segmentid AS STRING) AS segment_id,
        CAST(segmentname AS STRING) AS segment_name,
        CAST(segmentsource AS STRING) AS segment_source,
        CAST(segmentclasscode AS STRING) AS segment_class_code,
        CAST(segmentmarketplaceid AS STRING) AS segment_market_place_id,
        CAST(targetingmethod AS STRING) AS targeting_method,

        -- Cost Metrics
        COALESCE(CAST(totalcost AS NUMERIC), 0) AS costs,
        COALESCE(CAST(ecpm AS NUMERIC), 0) AS cpm,

        -- Delivery Metrics
        CAST(clicks AS INTEGER) AS clicks,
        COALESCE(CAST(impressions AS INTEGER), 0) AS impressions,

        CAST(videoadfirstquartile AS INTEGER) AS video_completions_25_perc,
        CAST(videoadmidpoint AS INTEGER) AS video_completions_50_perc,
        CAST(videoadthirdquartile AS INTEGER) AS video_completions_75_perc,

        CAST(offamazonconversions AS INTEGER) AS conversions,

        -- Metadata
        table_suffix AS table_suffix

    FROM source
)

SELECT

    {{ dbt_measure_utils.generate_surrogate_key([
        'event_date',
        'advertiser_id',
        'campaign_id',
        'media_buy_id',
        'segment_id',
        'segment_market_place_id',
        'targeting_method',
        'table_suffix'
    ]) }} AS unique_identifier_key,
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp

FROM transformations
