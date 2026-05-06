{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = 'staging',
        tags = ["staging", "data_mapping", "report_friendly_names"],
        enabled = var('include_data_mapping_report_friendly_names', false)
    )
}}

WITH

source AS (
    SELECT
        *,
        _TABLE_SUFFIX AS table_suffix
    FROM {{ source('raw_data_mapping_report_friendly_names', 'raw_data_mapping_report_friendly_names_*') }}
),

transformations AS (

    SELECT

        CAST(platform AS STRING) AS platform,
        CAST(lookup_dimension AS STRING) AS lookup_dimension,
        CAST(source_value AS STRING) AS source_value,
        CAST(target_value AS STRING) AS target_value,

        table_suffix AS table_suffix

    FROM source

)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
            'platform',
            'lookup_dimension',
            'source_value'
        ]) }} AS unique_identifier_key,
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp
FROM transformations
