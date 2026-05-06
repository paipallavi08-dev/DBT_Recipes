{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = 'analytics',
        tags = ["analytics", "data_classification", "data_grouping"],
        enabled = var('include_data_classification_data_grouping', false)
    )
}}

WITH

stg_data_classification__data_grouping AS (
    SELECT
        platform,
        lookup_dimension,
        source_value,
        enrichment_type,
        enrichment_value,
        insertion_timestamp
    FROM {{ ref('stg_data_classification__data_grouping') }}
),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                platform,
                lookup_dimension,
                source_value,
                enrichment_type
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM stg_data_classification__data_grouping
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num) FROM dedup
