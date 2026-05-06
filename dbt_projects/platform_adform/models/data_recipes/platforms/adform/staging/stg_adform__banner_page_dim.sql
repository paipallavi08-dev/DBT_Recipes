{{ dbt_measure_utils.standardised_materialisation_config('incremental', 'merge', 'unique_identifier_key') }}

{{
    config(
        schema = "staging",
        tags = ["staging", "adform"],
        enabled = var('include_adform', false),
        full_refresh = var('allow_full_refresh', false)
    )
}}

WITH

source AS (
    SELECT
        *,
        _TABLE_SUFFIX AS table_suffix
    FROM {{ source('raw_adform', 'raw_adform_banner-and-page-dimensions_*') }}
),

transformations AS (
    SELECT

        -- Creative
        CAST(bannerid AS STRING) AS creative_id,
        CAST(banner AS STRING) AS creative_name,
        CAST(tagid AS STRING) AS creative_object_id,
        CAST(bannerformat AS STRING) AS creative_category,
        CAST(bannertype AS STRING) AS creative_type,
        CAST(bannersize AS STRING) AS creative_size,

        -- Conversions
        CAST(pageid AS STRING) AS conversion_id,
        CAST(page AS STRING) AS conversion_name,

        -- Metadata
        table_suffix AS table_suffix

    FROM source
)

SELECT

    {{ dbt_measure_utils.generate_surrogate_key([
        'creative_id',
        'creative_object_id',
        'conversion_id',
        'table_suffix'
    ]) }} AS unique_identifier_key,
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp

FROM transformations
