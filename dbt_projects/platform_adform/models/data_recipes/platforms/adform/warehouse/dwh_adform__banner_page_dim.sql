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

stg_adform__banner_page_dim AS (
    SELECT * FROM {{ ref('stg_adform__banner_page_dim') }}
),

dedup_stg_adform__banner_page_dim AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                creative_id,
                creative_object_id,
                conversion_id
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM stg_adform__banner_page_dim
    QUALIFY row_num = 1
),

transformations AS (
    SELECT

        -- Creative
        creative_id,
        creative_name,
        creative_object_id,
        creative_category,
        creative_type,
        creative_size,

        -- Conversions
        conversion_id,
        conversion_name,

        -- Metadata
        insertion_timestamp

    FROM dedup_stg_adform__banner_page_dim
)

SELECT

    {{ dbt_measure_utils.generate_surrogate_key([
        'creative_id',
        'creative_object_id',
        'conversion_id'
    ]) }} AS unique_identifier_key,
    *

FROM transformations
