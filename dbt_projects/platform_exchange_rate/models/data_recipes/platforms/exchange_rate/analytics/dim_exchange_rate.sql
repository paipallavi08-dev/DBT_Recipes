{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "exchange_rate"],
        enabled = var('include_exchange_rate', false)
    )
}}

WITH

stg_exchange_rate AS (
    SELECT * FROM {{ ref('stg_exchange_rate') }}
    WHERE
        1 = 1
        AND target_currency = '{{ var('base_currency', 'USD') }}'
),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                source_currency,
                target_currency,
                valid_from,
                valid_to
            -- Use priority_order to prefer custom rates over standard (wpp_common)
            ORDER BY priority_order ASC, insertion_timestamp DESC
        ) AS row_num
    FROM stg_exchange_rate
    QUALIFY row_num = 1
),

final AS (
    SELECT
        source_currency,
        target_currency,
        exchange_rate,
        valid_from,
        valid_to,
        insertion_timestamp
    FROM dedup
)

SELECT * FROM final
