{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "amazon_dsp"],
        enabled = var('include_amazon_dsp', false)
    )
}}

WITH

stg_amazon_dsp__ad__supply_source AS (
    SELECT
        placement_id,
        placement_name,
        placement_size,
        insertion_timestamp
    FROM {{ ref('stg_amazon_dsp__ad__supply_source') }}
),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY placement_id
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM stg_amazon_dsp__ad__supply_source
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num) FROM dedup
