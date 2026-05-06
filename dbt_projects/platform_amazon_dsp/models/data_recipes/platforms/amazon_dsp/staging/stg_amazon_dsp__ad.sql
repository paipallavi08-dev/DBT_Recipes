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
    FROM {{ source('raw_amazon_dsp', 'raw_amazon-dsp_ad-performance_*') }}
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
        CAST(orderstartdate AS DATE) AS campaign_start_date,
        CAST(orderenddate AS DATE) AS campaign_end_date,
        CAST(orderbudget AS NUMERIC) AS campaign_budget,
        CAST(ordercurrency AS STRING) AS campaign_currency,
        CAST(orderexternalid AS STRING) AS campaign_external_id,

        -- Media Buy
        CAST(lineitemid AS STRING) AS media_buy_id,
        CAST(lineitemname AS STRING) AS media_buy_name,
        CAST(lineitemstartdate AS DATE) AS media_buy_start_date,
        CAST(lineitemenddate AS DATE) AS media_buy_end_date,
        CAST(lineitembudget AS NUMERIC) AS media_buy_budget,
        CAST(lineitemexternalid AS STRING) AS media_buy_external_id,
        CAST(lineitemtype AS STRING) AS media_buy_type,

        -- Creative
        CAST(creativeid AS STRING) AS creative_id,
        CAST(creativename AS STRING) AS creative_name,
        CAST(creativesize AS STRING) AS creative_size,
        CAST(creativetype AS STRING) AS creative_type,

        -- Currency & Cost Metrics
        CAST(ordercurrency AS STRING) AS currency,
        COALESCE(CAST(totalcost AS NUMERIC), 0) AS costs,
        COALESCE(CAST(totalsales AS NUMERIC), 0) AS revenue,
        COALESCE(CAST(ecpm AS NUMERIC), 0) AS cpm,
        COALESCE(CAST(agencyfee AS NUMERIC), 0) AS agency_fee,
        COALESCE(CAST(amazondspconsolefee AS NUMERIC), 0) AS amazon_dsp_console_fee,

        -- Delivery Metrics
        CAST(invalidClickThroughs AS INTEGER) AS invalid_clicks,
        CAST(grossClickThroughs AS INTEGER) AS gross_clicks,
        COALESCE(CAST(impressions AS INTEGER), 0) AS impressions,
        COALESCE(CAST(measurableimpressions AS INTEGER), 0) AS impressions_measurable,
        COALESCE(CAST(viewableimpressions AS INTEGER), 0) AS impressions_viewable,
        CAST(leadvaluesum AS INTEGER) AS leads,

        CAST(lead AS INTEGER) AS lead_conversions,
        CAST(leadClicks AS INTEGER) AS post_click_lead_conversions,
        CAST(leadViews AS INTEGER) AS post_impression_lead_conversions,
        CAST(detailPageViews AS INTEGER) AS dpv_conversions,
        CAST(detailPageViewClicks AS INTEGER) AS post_click_dpv_conversions,
        CAST(detailPageViewViews AS INTEGER) AS post_impression_dpv_conversions,
        COALESCE(CAST(purchases AS INTEGER), 0) AS purchases,

        CAST(videoadfirstquartile AS INTEGER) AS video_completions_25_perc,
        CAST(videoadmidpoint AS INTEGER) AS video_completions_50_perc,
        CAST(videoadthirdquartile AS INTEGER) AS video_completions_75_perc,
        CAST(videoadcomplete AS INTEGER) AS video_completions,
        CAST(videoadmute AS INTEGER) AS video_mutes,
        CAST(videoadpause AS INTEGER) AS video_pauses,
        CAST(videoadstart AS INTEGER) AS video_starts,
        CAST(videoadunmute AS INTEGER) AS video_unmutes,

        CAST(audioadviews AS INTEGER) AS audio_views,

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
        'creative_id',
        'currency',
        'table_suffix'
    ]) }} AS unique_identifier_key,
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp

FROM transformations
