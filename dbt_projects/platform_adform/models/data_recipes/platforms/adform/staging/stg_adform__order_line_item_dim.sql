{{ dbt_measure_utils.standardised_materialisation_config('incremental', 'merge', 'unique_identifier_key') }}

{{
    config(
        schema = "staging",
        tags = ["staging", "adform"],
        enabled = var('include_adform', false),
        full_refresh = var('allow_full_refresh', false)
    )
}}

WITH

source AS (
    SELECT
        *,
        _TABLE_SUFFIX AS table_suffix
    FROM {{ source('raw_adform', 'raw_adform_order-and-line-item-dimensions_*') }}
),

transformations AS (
    SELECT

        -- Insertion Order
        CAST(orderid AS STRING) AS insertion_order_id,
        `order` AS insertion_order_name,

        -- Media Buy
        CAST(lineitemid AS STRING) AS media_buy_id,
        CAST(lineitem AS STRING) AS media_buy_name,
        CAST(TIMESTAMP(lineitemstartdate) AS DATE) AS media_buy_start_date,
        CAST(TIMESTAMP(lineitemenddate) AS DATE) AS media_buy_end_date,
        -- Metadata
        table_suffix AS table_suffix

    FROM source
),

unique_identifier AS (
    SELECT

    {{ dbt_measure_utils.generate_surrogate_key([
        'insertion_order_id',
        'media_buy_id',
        'table_suffix'
    ]) }} AS unique_identifier_key,
        *,
        CURRENT_TIMESTAMP() AS insertion_timestamp

    FROM transformations
),

remove_duplicates AS (

    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                unique_identifier_key
            ORDER BY insertion_timestamp DESC
        ) AS row_num

    FROM unique_identifier
    QUALIFY row_num = 1
)

SELECT * FROM remove_duplicates
