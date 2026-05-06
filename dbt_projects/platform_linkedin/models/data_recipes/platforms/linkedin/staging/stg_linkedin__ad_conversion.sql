{{ dbt_measure_utils.standardised_materialisation_config('incremental', 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = 'staging',
        tags = ["staging", "linkedin"],
        enabled = var('include_linkedin', false)
    )
}}

WITH

source AS (
    SELECT
        *,
        _TABLE_SUFFIX AS table_suffix
    FROM {{ source('raw_linkedin', 'raw_linkedin-ads_conversions_*') }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'startdate') }}
),

transformations AS (

    SELECT

        -- Date
        CAST(startdate AS DATE) AS event_date,

        -- Advertiser
        CAST(account_id AS STRING) AS advertiser_id,

        -- Campaign
        COALESCE(
            CAST(campaign_group_id AS STRING), {{ dbt_measure_utils.generate_surrogate_key(['campaign_group_name']) }}
        ) AS campaign_id,
        CAST(campaign_group_name AS STRING) AS campaign_name,
        CAST(campaign_totalbudget_amount AS NUMERIC) AS campaign_budget,
        CAST(campaign_objectivetype AS STRING) AS campaign_category,
        CAST(campaign_status AS STRING) AS campaign_status,
        CAST(campaign_costtype AS STRING) AS campaign_cost_type,
        CAST(campaign_targetingcriteria_exclude AS STRING) AS campaign_targeting_criteria_excluded,
        CAST(campaign_targetingcriteria_include AS STRING) AS campaign_targeting_criteria_included,
        CAST(campaign_type AS STRING) AS campaign_type,
        CAST(TIMESTAMP_MILLIS(CAST(campaign_runschedule_start AS INTEGER)) AS DATE) AS campaign_start_date,
        CAST(TIMESTAMP_MILLIS(CAST(campaign_runschedule_end AS INTEGER)) AS DATE) AS campaign_end_date,

        -- Media Buy
        CAST(campaign_id AS STRING) AS media_buy_id, -- Confirmed with the Nordic team that this is duplicated across both campaign and media buy

        -- Creative
        CAST(creative_id AS STRING) AS creative_id,
        CAST(creative_name AS STRING) AS creative_name,
        CAST(creative_type AS STRING) AS creative_type,
        CAST(creative_text_click_uri AS STRING) AS creative_text_uri,
        CAST(creative_contentlandingpageuri AS STRING) AS creative_click_url,
        CAST(creative_text_vector_image AS STRING) AS creative_image,

        -- Conversions
        CAST(conversion_id AS STRING) AS conversion_id,
        CAST(conversion_name AS STRING) AS conversion_name,
        CAST(conversion_type AS STRING) AS conversion_category,

        -- Dimensions
        CAST(account_currency AS STRING) AS currency,

        -- Measures

        COALESCE(CAST(externalwebsitepostclickconversions AS INTEGER), 0) AS post_click_conversions,
        COALESCE(CAST(externalwebsitepostviewconversions AS INTEGER), 0) AS post_impression_conversions,
        COALESCE(CAST(conversionvalueinlocalcurrency AS NUMERIC), 0) AS revenue,
        COALESCE(CAST(externalwebsiteconversions AS INTEGER), 0) AS conversions,
        COALESCE(CAST(reactions AS INTEGER), 0) AS social_post_reactions,
        COALESCE(CAST(oneclickleadformopens AS INTEGER), 0) AS lead_form_opens,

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
            'conversion_id',
            'currency',
            'campaign_targeting_criteria_included',
            'table_suffix'
        ]) }} AS unique_identifier_key,
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp
FROM transformations
