{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "reddit", "taxonomy"],
        enabled = var('include_reddit', false) and var('include_taxonomy', false)
    )
}}

-- Forcing dependencies due to ref's in macro.
--depends_on: {{ ref('dim_reddit__entity_hierarchy') }}
--depends_on: {{ ref('dim_taxonomy_rules_split') }}

{{ platform_taxonomy.generate_taxonomy_delivery_model(
    taxonomy_rules_platform = 'reddit',
    entity_hierarchy_source = 'dim_reddit__entity_hierarchy'
    )
}}
