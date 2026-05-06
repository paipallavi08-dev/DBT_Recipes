{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = 'staging',
        tags = ["staging", "data_classification", "data_grouping"],
        enabled = var('include_data_classification_data_grouping', false)
    )
}}


WITH

source AS (
    SELECT
        *,
        _TABLE_SUFFIX AS table_suffix
    FROM {{ source('raw_data_classification_data_grouping', 'raw_data_classification_data_grouping_*') }}
),

transformations AS (

    SELECT

        CAST(platform AS STRING) AS platform,
        CAST(lookup_dimension AS STRING) AS lookup_dimension,
        CAST(source_value AS STRING) AS source_value,
        CAST(enrichment_type AS STRING) AS enrichment_type,
        CAST(enrichment_value AS STRING) AS enrichment_value,

        table_suffix AS table_suffix

    FROM source

)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
            'platform',
            'lookup_dimension',
            'source_value',
            'enrichment_type',
        ]) }} AS unique_identifier_key,
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp
FROM transformations
