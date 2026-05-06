{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "staging",
        tags = ["staging", "exchange_rate"],
        enabled = var('include_exchange_rate', false)
    )
}}

WITH

source_custom AS (

    SELECT

        -- Metadata
        'custom' AS table_suffix,
        1 AS priority_order,

        -- Source Data
        source_currency,
        target_currency,
        exchange_rate,
        valid_from,
        valid_to

    FROM {{ source('raw_exchange_rate', 'raw_exchange_rate_custom') }}

),

source_wpp_common AS (

    SELECT

        -- Metadata
        'wpp_common' AS table_suffix,
        2 AS priority_order,

        -- Source Data
        source_currency,
        target_currency,
        exchange_rate,
        valid_from,
        valid_to

    FROM {{ source('raw_exchange_rate', 'raw_exchange_rate_wpp_common') }}

),

unioned AS (

    SELECT * FROM source_wpp_common
    UNION ALL
    SELECT * FROM source_custom

),

transformations AS (

    SELECT

        CAST(source_currency AS STRING) AS source_currency,
        CAST(target_currency AS STRING) AS target_currency,
        COALESCE(CAST(exchange_rate AS NUMERIC), 0) AS exchange_rate,
        CAST(valid_from AS DATE) AS valid_from,
        CAST(valid_to AS DATE) AS valid_to,

        table_suffix AS table_suffix,
        priority_order AS priority_order

    FROM unioned

)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
            'source_currency',
            'target_currency',
            'valid_from',
            'valid_to',
            'table_suffix'
        ]) }} AS unique_identifier_key,
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp
FROM transformations
