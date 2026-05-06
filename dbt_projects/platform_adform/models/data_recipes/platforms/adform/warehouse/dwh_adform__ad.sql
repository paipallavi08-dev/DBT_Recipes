{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = "warehouse",
        tags = ["warehouse", "adform"],
        enabled = var('include_adform', false)
    )
}}

-- There is a requirement for a DWH Adform table as the Adform Adverity connector only allows 10 metrics to be pulled at once.
-- Therefore, 2 staging tables are created on top of the two source tables that are created by the Adform connector, and then combined in the warehouse layer.
-- Also, joins with Adform campaign-client-dim data to fetch the currency details.

WITH stg_adform__ad AS (
    SELECT * FROM {{ ref('stg_adform__ad') }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'event_date') }}
),

stg_adform__ad__video_viewability AS (
    SELECT * FROM {{ ref('stg_adform__ad__video_viewability') }}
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

dedup_stg_adform__ad AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                event_date,
                advertiser_id,
                campaign_id,
                media_buy_id,
                creative_id,
                creative_object_id,
                site_id
            ORDER BY event_date DESC
        ) AS row_num
    FROM stg_adform__ad
    QUALIFY row_num = 1
),

dedup_stg_adform__ad__video_viewability AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                event_date,
                advertiser_id,
                campaign_id,
                media_buy_id,
                creative_id,
                creative_object_id,
                site_id
            ORDER BY event_date DESC
        ) AS row_num
    FROM stg_adform__ad__video_viewability
    QUALIFY row_num = 1
),

combined_metrics AS (
    SELECT
        -- Date
        COALESCE(ad.event_date, video.event_date) AS event_date,

        -- Advertiser
        COALESCE(ad.advertiser_id, video.advertiser_id) AS advertiser_id,

        -- Campaign
        COALESCE(ad.campaign_id, video.campaign_id) AS campaign_id,

        -- Media Buy
        COALESCE(ad.media_buy_id, video.media_buy_id) AS media_buy_id,

        -- Creative
        COALESCE(ad.creative_id, video.creative_id) AS creative_id,
        COALESCE(ad.creative_object_id, video.creative_object_id) AS creative_object_id,

        -- Site
        COALESCE(ad.site_id, video.site_id) AS site_id,
        COALESCE(ad.site_name, video.site_name) AS site_name,

        -- Cost Metrics
        COALESCE(ad.costs, 0) AS costs,

        -- Delivery Metrics
        COALESCE(ad.clicks, 0) AS clicks,
        COALESCE(ad.impressions, 0) AS impressions,
        COALESCE(ad.mouse_overs, 0) AS mouse_overs,
        COALESCE(ad.engagements, 0) AS engagements,

        -- Video Metrics
        COALESCE(video.video_completions_25_perc, 0) AS video_completions_25_perc,
        COALESCE(video.video_completions_50_perc, 0) AS video_completions_50_perc,
        COALESCE(video.video_completions_75_perc, 0) AS video_completions_75_perc,
        COALESCE(video.video_completions, 0) AS video_completions,
        COALESCE(video.video_plays, 0) AS video_plays,

        -- Viewability Metrics
        COALESCE(video.impressions_viewable, 0) AS impressions_viewable

    FROM dedup_stg_adform__ad AS ad
        FULL OUTER JOIN dedup_stg_adform__ad__video_viewability AS video
            ON
                ad.event_date = video.event_date
                AND ad.advertiser_id = video.advertiser_id
                AND ad.campaign_id = video.campaign_id
                AND ad.media_buy_id = video.media_buy_id
                AND ad.creative_id = video.creative_id
                AND ad.creative_object_id = video.creative_object_id
                AND ad.site_id = video.site_id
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
        fct.creative_object_id,

        -- Site
        fct.site_id,
        fct.site_name,

        -- Currency
        dim.campaign_currency AS currency,

        -- Cost Metrics
        fct.costs,

        -- Delivery Metrics
        fct.clicks,
        fct.impressions,
        fct.mouse_overs,
        fct.engagements,

        -- Video Metrics
        fct.video_completions_25_perc,
        fct.video_completions_50_perc,
        fct.video_completions_75_perc,
        fct.video_completions,
        fct.video_plays,

        -- Viewability Metrics
        fct.impressions_viewable

    FROM combined_metrics AS fct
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
        'creative_object_id',
        'site_id',
        'currency'
    ]) }} AS unique_identifier_key,
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp
FROM add_currency_to_fct
