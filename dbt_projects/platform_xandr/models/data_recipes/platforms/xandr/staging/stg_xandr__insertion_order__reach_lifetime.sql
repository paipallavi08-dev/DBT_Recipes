{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "staging",
        tags = ["staging", "xandr", "insertion_order"],
        enabled = var('include_xandr', false)
    )
}}

WITH
source AS (
    SELECT
        *,
        _TABLE_SUFFIX AS table_suffix
    FROM {{ source('raw_xandr', 'raw_xandr_insertion-order-reach-and-frequency_*') }}
),

transformations AS (
    SELECT
        -- Insertion Order
        CAST(insertion_order_id AS STRING) AS insertion_order_id,

        -- Measures
        COALESCE(CAST(approx_users_count AS INTEGER), 0) AS reach,
        COALESCE(CAST(average_impression_frequency AS NUMERIC), 0) AS frequency,
        COALESCE(CAST(imps AS INTEGER), 0) AS impressions,

        table_suffix AS table_suffix

    FROM source
)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
            'insertion_order_id',
            'table_suffix'
    ]) }} AS unique_identifier_key,
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp
FROM transformations
