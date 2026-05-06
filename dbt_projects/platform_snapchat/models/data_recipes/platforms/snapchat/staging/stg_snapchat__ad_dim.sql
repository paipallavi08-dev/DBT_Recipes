{{ dbt_measure_utils.standardised_materialisation_config('incremental', 'merge', 'unique_identifier_key') }}

{{
    config(
        schema = "staging",
        tags = ["staging", "snapchat"],
        enabled = var('include_snapchat', false),
        full_refresh = var('allow_full_refresh', false)
    )
}}

WITH

source AS (
    SELECT
        *,
        _TABLE_SUFFIX AS table_suffix
    FROM {{ source('raw_snapchat', 'raw_snapchat_metadata-ad_*') }}
    WHERE 1 = 1
),

transformations AS (

    SELECT

        -- Media Buy
        CAST(ad_squad_id AS STRING) AS media_buy_id,

        -- Creative
        CAST(id AS STRING) AS creative_id,
        CAST(name AS STRING) AS creative_name,
        CAST(type AS STRING) AS creative_type,
        CAST(status AS STRING) AS creative_status,

        CAST(render_type AS STRING) AS render_type,
        CAST(review_status AS STRING) AS review_status,
        CAST(delivery_status AS STRING) AS delivery_status,
        CAST(review_status_reasons AS STRING) AS review_status_reasons,
        CAST(third_party_on_swipe_tracking_urls AS STRING) AS third_party_on_swipe_tracking_urls,
        CAST(container_chain_ids AS STRING) AS container_chain_ids,
        CAST(unlockable_id AS STRING) AS unlockable_id,

        SAFE_CAST(updated_at AS TIMESTAMP) AS updated_at,
        SAFE_CAST(created_at AS TIMESTAMP) AS created_at,

        table_suffix AS table_suffix

    FROM source
)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
        'media_buy_id',
        'creative_id',
        'table_suffix'
    ]) }} AS unique_identifier_key,
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp
FROM transformations
