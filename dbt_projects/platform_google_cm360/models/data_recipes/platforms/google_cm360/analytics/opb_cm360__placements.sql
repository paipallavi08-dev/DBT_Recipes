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
        CAST(media_buy_id AS {{ dbt.type_bigint() }}) AS id,
        CAST(advertiser_id AS {{ dbt.type_bigint() }}) AS advertiser_id,
        CAST(campaign_id AS {{ dbt.type_bigint() }}) AS campaign_id,
        placement_external_id AS external_id,
        media_buy_name AS name,
        CAST(insertion_timestamp AS date) AS load_day,
    FROM {{ ref('stg_google_cm360__ad') }}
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
