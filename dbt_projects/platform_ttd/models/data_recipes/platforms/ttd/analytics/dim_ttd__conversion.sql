{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "ttd"],
        enabled = false
    )
}}

WITH dwh_ttd__ad_conversion AS (
    SELECT
        conversion_id,
        conversion_name,
        insertion_timestamp
    FROM {{ ref('dwh_ttd__ad_conversion') }}
),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY conversion_id
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM dwh_ttd__ad_conversion
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num) FROM dedup
