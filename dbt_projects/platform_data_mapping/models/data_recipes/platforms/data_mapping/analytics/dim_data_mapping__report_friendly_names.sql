{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "data_mapping", "report_friendly_names"],
        enabled = var('include_data_mapping_report_friendly_names', false)
    )
}}

WITH

stg_data_mapping__report_friendly_names AS (
    SELECT
        platform,
        lookup_dimension,
        source_value,
        target_value,
        insertion_timestamp
    FROM {{ ref('stg_data_mapping__report_friendly_names') }}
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
    FROM stg_data_mapping__report_friendly_names
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num) FROM dedup
