{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}
{% set platforms = [
    'google_dv360',
    'google_ads'
] %}
{% set enabled_packages = get_enabled_packages(platforms) %}
{% set is_enabled = check_any_platform_enabled(platforms) %}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "multi_platform"] + platforms,
        enabled = is_enabled
    )
}}

WITH

{% if var('include_google_dv360', false) %}
    google_dv360 AS (

        SELECT

            -- Audience
            audience_id,
            audience_name,
            audience_type,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_google_dv360__audience") }}

    ),
{% endif %}

{% if var('include_google_ads', false) %}
    google_ads AS (

        SELECT

            -- Audience
            audience_id,
            audience_name,
            audience_type,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_google_ads__audience") }}

    ),
{% endif %}

unioned AS (

    {{ union_ctes(ctes = enabled_packages) }}

),

default_record AS (
    SELECT
        audience_id,
        audience_name,
        audience_type,
        insertion_timestamp
    FROM unioned
    UNION ALL
    SELECT
        'N/A' AS audience_id,
        'N/A' AS audience_name,
        'N/A' AS audience_type,
        CURRENT_TIMESTAMP() AS insertion_timestamp
),

dedup AS (
    SELECT
        * EXCEPT (insertion_timestamp),
        ROW_NUMBER() OVER (
            PARTITION BY audience_id
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM default_record
    QUALIFY row_num = 1
)

SELECT
    * EXCEPT (row_num),
    CURRENT_TIMESTAMP() AS insertion_timestamp
FROM dedup
