{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}
{% set platforms = [
        'adform',
        'flashtalking',
        'gemius',
        'google_cm360',
        'google_sa360'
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

{% if var('include_adform', false) %}
    adform AS (

        SELECT

            -- Site
            site_id,
            site_name,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_adform__site") }}

    ),
{% endif %}

{% if var('include_google_cm360', false) %}
    google_cm360 AS (

        SELECT

            -- Site
            site_id,
            site_name,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_google_cm360__site") }}

    ),
{% endif %}

{% if var('include_flashtalking', false) %}
    flashtalking AS (

        SELECT

            -- Site
            site_id,
            site_name,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_flashtalking__site") }}

    ),
{% endif %}

{% if var('include_google_sa360', false) %}
    google_sa360 AS (

        SELECT

            -- Site
            site_id,
            site_name,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_google_sa360__site") }}

    ),
{% endif %}

{% if var('include_gemius', false) %}
    gemius AS (

        SELECT

            -- Site
            site_id,
            site_name,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_gemius__site") }}

    ),
{% endif %}

unioned AS (

    {{ union_ctes(ctes = enabled_packages) }}

),

dedup AS (
    SELECT
        * EXCEPT (insertion_timestamp),
        ROW_NUMBER() OVER (
            PARTITION BY site_id
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM unioned
    QUALIFY row_num = 1
)

SELECT
    * EXCEPT (row_num),
    CURRENT_TIMESTAMP() AS insertion_timestamp
FROM dedup
