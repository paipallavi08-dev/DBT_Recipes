{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "lookup_mapping"],
        enabled = var('include_lookup_mapping', false)
    )
}}

WITH

stg_lookup_mapping AS (
    SELECT
        platform,
        lookup_dimension,
        source_value,
        target_value,
        insertion_timestamp
    FROM {{ ref('stg_lookup_mapping') }}
),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                platform,
                lookup_dimension,
                source_value
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM stg_lookup_mapping
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num) FROM dedup
