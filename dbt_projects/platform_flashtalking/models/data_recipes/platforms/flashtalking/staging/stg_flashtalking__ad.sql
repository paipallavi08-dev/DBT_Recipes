{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = 'staging',
        tags = ["staging", "flashtalking"],
        enabled = var('include_flashtalking', false)
    )
}}

WITH

source AS (
    SELECT
        *,
        _TABLE_SUFFIX AS table_suffix
    FROM {{ source('raw_flashtalking', 'raw_flashtalking_creative-performance_*') }}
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
        CAST(campaignid AS STRING) AS campaign_id,
        CAST(campaign AS STRING) AS campaign_name,
        CAST(campaignstartdate AS DATE) AS campaign_start_date,
        CAST(campaignenddate AS DATE) AS campaign_end_date,

        -- Site
        CAST(siteid AS STRING) AS site_id,
        CAST(site AS STRING) AS site_name,

        -- Placement
        CAST(placementid AS STRING) AS media_buy_id,
        CAST(placement AS STRING) AS media_buy_name,
        CAST(dimensions AS STRING) AS media_buy_size,
        CAST(mediacosttype AS STRING) AS media_buy_cost_model,

        -- Creative
        CAST(creativeid AS STRING) AS creative_id,
        CAST(creative AS STRING) AS creative_name,

        -- Dimensions
        CAST(market AS STRING) AS country,

        -- Measures
        COALESCE(CAST(clicks AS INTEGER), 0) AS clicks,
        COALESCE(CAST(impressionsdelivered AS INTEGER), 0) AS impressions,
        COALESCE(CAST(mediacosttotal AS NUMERIC), 0) AS costs,

        COALESCE(CAST(impressionsbooked AS INTEGER), 0) AS impressions_booked,
        COALESCE(CAST(viewableimpressions AS INTEGER), 0) AS impressions_viewable,
        COALESCE(CAST(bookedcost AS INTEGER), 0) AS costs_booked,

        COALESCE(CAST(frequency AS NUMERIC), 0) AS frequency,
        COALESCE(CAST(expandviews AS INTEGER), 0) AS expansions,
        COALESCE(CAST(interactionsuniquebyimpressions AS INTEGER), 0) AS interactions,
        COALESCE(CAST(totalinteractiontime AS INTEGER), 0) AS interaction_time,


        COALESCE(CAST(richclick AS INTEGER), 0) AS rich_media_clicks,
        COALESCE(CAST(richimp AS INTEGER), 0) AS rich_media_impressions,
        COALESCE(CAST(richint AS NUMERIC), 0) AS rich_media_interactive_impressions,


        COALESCE(CAST(netivttotalvidstart AS INTEGER), 0) AS video_starts,
        COALESCE(CAST(netivttotalvidplayed25 AS INTEGER), 0) AS video_completions_25_perc,
        COALESCE(CAST(netivttotalvidplayed50 AS INTEGER), 0) AS video_completions_50_perc,
        COALESCE(CAST(netivttotalvidplayed75 AS INTEGER), 0) AS video_completions_75_perc,
        COALESCE(CAST(netivttotalvidcompletes AS INTEGER), 0) AS video_completions,

        -- Metadata
        table_suffix AS table_suffix

    FROM source

)

SELECT

    {{ dbt_measure_utils.generate_surrogate_key([
        'event_date',
        'advertiser_id',
        'campaign_id',
        'site_id',
        'media_buy_id',
        'creative_id',
        'table_suffix'
    ]) }} AS unique_identifier_key,
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp

FROM transformations
