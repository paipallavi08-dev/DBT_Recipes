{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "amazon_dsp"],
        enabled = var('include_amazon_dsp', false)
    )
}}

WITH

stg_amazon_dsp__adgroup__segment AS (
    SELECT
        segment_id,
        segment_name,
        segment_source,
        segment_class_code,
        insertion_timestamp
    FROM {{ ref('stg_amazon_dsp__adgroup__segment') }}
),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY segment_id
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM stg_amazon_dsp__adgroup__segment
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num) FROM dedup
