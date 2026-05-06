{{ dbt_measure_utils.standardised_materialisation_config(type = 'view') }}

{{
    config(
        schema = 'analytics',
        tags = ['analytics', "google_sa360"],
        enabled = var('include_google_sa360', false) and var('include_olive', false)
    )
}}

SELECT
    '{{ var('subunit') }}' AS client,
    CAST(event_date AS DATE) AS day,
    CAST(campaign_id AS {{ dbt.type_bigint() }}) AS campaign_id,
    CAST(costs AS {{ dbt.type_numeric() }}) / 1000000 AS cost,
    CAST(insertion_timestamp AS DATE) AS load_datetime
FROM {{ ref('fct_google_sa360__campaign') }}
