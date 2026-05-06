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
    CAST(advertiser_id AS {{ dbt.type_bigint() }}) AS id,
    CAST(NULL AS {{ dbt.type_bigint() }}) AS account_id,
    CAST(NULL AS {{ dbt.type_bigint() }}) AS subaccount_id,
    CAST(NULL AS {{ dbt.type_bigint() }}) AS advertiser_group_id,
    CAST(NULL AS {{ dbt.type_bigint() }}) AS original_floodlight_configuration_id,
    CAST(NULL AS {{ dbt.type_bigint() }}) AS floodlight_configuration_id,
    advertiser_name AS name,
    CAST(NULL AS STRING) AS click_through_url_suffix,
    CAST(NULL AS STRING) AS default_email,
    CAST(NULL AS STRING) AS floodlight_configuration_id_dimension_value_value,
    CAST(NULL AS STRING) AS id_dimension_value_value,
    CAST(NULL AS STRING) AS kind,
    CAST(NULL AS STRING) AS suspended,
    CAST(NULL AS STRING) AS status,
    CAST(insertion_timestamp AS date) AS load_day
FROM {{ ref('dim_google_cm360__advertiser') }}
