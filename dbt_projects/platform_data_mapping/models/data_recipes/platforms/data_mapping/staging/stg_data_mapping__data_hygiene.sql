{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = 'staging',
        tags = ["staging", "data_mapping", "data_hygiene"],
        enabled = var('include_data_mapping_data_hygiene', false)
    )
}}

WITH

source AS (
    SELECT
        *,
        _TABLE_SUFFIX AS table_suffix
    FROM {{ source('raw_data_mapping_data_hygiene', 'raw_data_mapping_data_hygiene_*') }}
),

transformations AS (

    SELECT

        CAST(lookup_dimension AS STRING) AS lookup_dimension,
        CAST(source_value AS STRING) AS source_value,
        CAST(target_value AS STRING) AS target_value,

        table_suffix AS table_suffix

    FROM source

)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
            'lookup_dimension',
            'source_value'
        ]) }} AS unique_identifier_key,
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp
FROM transformations
