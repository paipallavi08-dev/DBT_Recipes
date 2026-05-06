{{ dbt_measure_utils.standardised_materialisation_config(type = 'view') }}

{{
    config(
        schema = 'analytics',
        tags = ['analytics', 'google_cm360'],
        enabled = var('include_google_cm360', false) and var('include_olive', false)
    )
}}

{# TODO: Replace placeholder NULLs with real fields as they become available #}
SELECT
    '{{ var('subunit') }}' AS client,
    CAST(site_id AS {{ dbt.type_bigint() }}) AS id,
    CAST(NULL AS {{ dbt.type_bigint() }}) AS account_id,
    CAST(NULL AS {{ dbt.type_bigint() }}) AS subaccount_id,
    CAST(site_directory_id AS {{ dbt.type_bigint() }}) AS directory_site_id,
    site_name AS name,
    CAST(NULL AS STRING) AS kind,
    CAST(NULL AS STRING) AS id_dimension_value_value,
    CAST(NULL AS STRING) AS approved,
    site_keyname AS key_name,
    CAST(insertion_timestamp AS date) AS load_day
FROM {{ ref('dim_google_cm360__site') }}
