{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "xandr", "insertion_order"],
        enabled = var('include_xandr', false)
    )
}}

WITH stg_xandr__insertion_order__reach_lifetime AS (
    SELECT * FROM {{ ref('stg_xandr__insertion_order__reach_lifetime') }}
),

dedup_stg_xandr__insertion_order__reach_lifetime AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                insertion_order_id
            ORDER BY 1 DESC
        ) AS row_num
    FROM stg_xandr__insertion_order__reach_lifetime
    QUALIFY row_num = 1
),

aggregated_xandr__insertion_order__reach_lifetime AS (
    SELECT

        -- Insertion Order
        insertion_order_id,

        -- Exposure Metrics
        reach,
        frequency,
        impressions,

        -- Metadata
        insertion_timestamp

    FROM dedup_stg_xandr__insertion_order__reach_lifetime
)

SELECT * FROM aggregated_xandr__insertion_order__reach_lifetime
