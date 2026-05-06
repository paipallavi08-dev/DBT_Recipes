{{ dbt_measure_utils.standardised_materialisation_config(type = 'view') }}

{{
    config(
        schema = 'analytics',
        tags = ['analytics', 'google_cm360'],
        enabled = var('include_google_cm360', false) and var('include_olive', false)
    )
}}

WITH

{# TODO: Replace placeholder NULLs with real fields as they become available #}
source AS (
    SELECT
        '{{ var('subunit') }}' AS client,
        CAST(conversion_id AS {{ dbt.type_bigint() }}) AS id,
        CAST(NULL AS STRING) AS kind,
        conversion_name AS name,
        CAST(NULL AS STRING) AS tag_string,
        CAST(conversion_category_id AS {{ dbt.type_bigint() }}) AS floodlight_activity_group_id,
        CAST(NULL AS STRING) AS floodlight_configuration_id,
        CAST(advertiser_id AS {{ dbt.type_bigint() }}) AS advertiser_id,
        CAST(insertion_timestamp AS date) AS load_day
    FROM {{ ref('stg_google_cm360__ad_conversion') }}
),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY id
            ORDER BY load_day DESC
        ) AS row_num
    FROM source
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num) FROM dedup
