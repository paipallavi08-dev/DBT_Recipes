{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = 'staging',
        tags = ["staging", "gemius"],
        enabled = var('include_gemius', false)
    )
}}

WITH

source AS (
    SELECT *
    FROM {{ source('raw_gemius', 'raw_gemius_standard-report_*') }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'period') }}
),

transformations AS (

    SELECT

        -- Date
        SAFE_CAST(period AS DATE) AS event_date,

        -- Campaign
        CAST(campaignid AS STRING) AS campaign_id,
        CAST(campaignname AS STRING) AS campaign_name,

        -- Creative
        CAST(creativeid AS STRING) AS creative_id,
        CAST(creativename AS STRING) AS creative_name,
        CAST(creativeformid AS STRING) AS creative_form_id,
        CAST(creativeformname AS STRING) AS creative_form_name,
        CAST(creativetypeid AS STRING) AS creative_type_id,
        CAST(creativetypename AS STRING) AS creative_type_name,

        -- Media Buy (mapped from placement)
        CAST(placementid AS STRING) AS media_buy_id,
        CAST(placementname AS STRING) AS media_buy_name,
        CAST(placementfullname AS STRING) AS media_buy_full_name,
        CAST(placementcategoryid AS STRING) AS media_buy_category_id,
        CAST(placementcategoryname AS STRING) AS media_buy_category_name,

        -- Site (mapped from publisher)
        CAST(publisherid AS STRING) AS site_id,
        CAST(publishername AS STRING) AS site_name,

        -- Period
        CAST(periodname AS STRING) AS period_name,

        -- Measures
        CAST(actions AS NUMERIC) AS actions,
        CAST(clicks AS NUMERIC) AS clicks,
        CAST(impressions AS NUMERIC) AS impressions,
        CAST(leads AS NUMERIC) AS leads,
        CAST(interactions AS NUMERIC) AS interactions,
        CAST(frequency AS NUMERIC) AS frequency,
        CAST(inscreens AS NUMERIC) AS in_screens,
        CAST(realusersreach AS NUMERIC) AS reach,
        CAST(realusersreachflag AS STRING) AS real_users_reach_flag,

        CURRENT_TIMESTAMP() AS insertion_timestamp

    FROM source

)

SELECT

    {{ dbt_measure_utils.generate_surrogate_key([
        'event_date',
        'campaign_id',
        'creative_id',
        'site_id',
        'media_buy_id'
    ]) }} AS unique_identifier_key,
    *

FROM transformations
