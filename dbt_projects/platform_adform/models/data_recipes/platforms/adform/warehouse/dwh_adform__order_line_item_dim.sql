{{ dbt_measure_utils.standardised_materialisation_config('incremental', 'merge', 'unique_identifier_key') }}

{{
    config(
        schema = "warehouse",
        tags = ["warehouse", "adform"],
        enabled = var('include_adform', false),
        full_refresh = var('allow_full_refresh', false)
    )
}}

WITH

stg_adform__order_line_item_dim AS (
    SELECT * EXCEPT (row_num) FROM {{ ref('stg_adform__order_line_item_dim') }}
),

dedup_stg_adform__order_line_item_dim AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                insertion_order_id,
                media_buy_id
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM stg_adform__order_line_item_dim
    QUALIFY row_num = 1
),

transformations AS (
    SELECT

        -- Insertion Order
        insertion_order_id,
        insertion_order_name,

        -- Media Buy
        media_buy_id,
        media_buy_name,
        media_buy_start_date,
        media_buy_end_date,

        -- Metadata
        insertion_timestamp

    FROM dedup_stg_adform__order_line_item_dim
)

SELECT

    {{ dbt_measure_utils.generate_surrogate_key([
        'insertion_order_id',
        'media_buy_id'
    ]) }} AS unique_identifier_key,
    *

FROM transformations
