{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "staging",
        tags = ["staging", "taxonomy"],
        enabled = var('include_taxonomy', false)
    )
}}

SELECT
    rule_platform,
    rule_entity_field,
    logical_field_name
FROM {{ ref('sd__platform_entity_field_mapping') }}
