{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = 'staging',
        tags = ["staging", "lookup_mapping"],
        enabled = var('include_lookup_mapping', false)
    )
}}

{{
    config(
        pre_hook = [
            "CREATE TABLE IF NOT EXISTS {{ this.database }}.bq_cgh_mp_{{ var('subunit') }}_source.raw_lookup_mapping_{{ var('lookup_mapping_suffix') }} (
                platform STRING,
                lookup_dimension STRING,
                source_value STRING,
                target_value STRING
            )"
        ]
    )
}}

WITH

source AS (
    SELECT
        *,
        _TABLE_SUFFIX AS table_suffix
    FROM {{ source('raw_lookup_mapping', 'raw_lookup_mapping_*') }}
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
