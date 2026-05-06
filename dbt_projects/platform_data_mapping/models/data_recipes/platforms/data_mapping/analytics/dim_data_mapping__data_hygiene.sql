{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "data_mapping", "data_hygiene"],
        enabled = var('include_data_mapping_data_hygiene', false)
    )
}}

WITH

stg_data_mapping__data_hygiene AS (
    SELECT
        lookup_dimension,
        source_value,
        target_value,
        insertion_timestamp
    FROM {{ ref('stg_data_mapping__data_hygiene') }}
),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                lookup_dimension,
                source_value
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM stg_data_mapping__data_hygiene
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num) FROM dedup
