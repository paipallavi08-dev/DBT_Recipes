{{ dbt_measure_utils.standardised_materialisation_config(type = 'view') }}

{{
    config(
        schema = 'analytics',
        tags = ['analytics', 'google_cm360'],
        enabled = var('include_google_cm360', false) and var('include_olive', false)
    )
}}

WITH

source AS (
    SELECT DISTINCT
        CAST(site_directory_id AS {{ dbt.type_bigint() }}) AS id,
        site_directory AS name,
        CAST(insertion_timestamp AS DATE) AS load_day,
    FROM {{ ref('dim_google_cm360__site') }}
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
