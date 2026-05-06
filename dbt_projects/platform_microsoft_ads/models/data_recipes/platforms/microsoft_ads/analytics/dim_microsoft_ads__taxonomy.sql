{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "microsoft_ads", "taxonomy"],
        enabled = var('include_microsoft_ads', false) and var('include_taxonomy', false)
    )
}}

-- Forcing dependencies due to ref's in macro.
--depends_on: {{ ref('dim_microsoft_ads__entity_hierarchy') }}
--depends_on: {{ ref('dim_taxonomy_rules_split') }}

{{ platform_taxonomy.generate_taxonomy_delivery_model(
    taxonomy_rules_platform = 'microsoft_ads',
    entity_hierarchy_source = 'dim_microsoft_ads__entity_hierarchy'
    )
}}
