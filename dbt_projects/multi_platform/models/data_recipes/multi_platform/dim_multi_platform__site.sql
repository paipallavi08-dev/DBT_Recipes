{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}
{% set platforms = [
        'adform',
        'flashtalking',
        'gemius',
        'google_cm360',
        'google_sa360',
        'site_serve'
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

            '1' AS granularity,

            -- Site
            site_id,
            site_name,
            site_name_harmonised,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_adform__site") }}

    ),
{% endif %}

{% if var('include_google_cm360', false) %}
    google_cm360 AS (

        SELECT

            '1' AS granularity,

            -- Site
            site_id,
            site_name,
            site_name_harmonised,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_google_cm360__site") }}

    ),
{% endif %}

{% if var('include_flashtalking', false) %}
    flashtalking AS (

        SELECT

            '1' AS granularity,

            -- Site
            site_id,
            site_name,
            site_name_harmonised,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_flashtalking__site") }}

    ),
{% endif %}

{% if var('include_google_sa360', false) %}
    google_sa360 AS (

        SELECT

            '1' AS granularity,

            -- Site
            site_id,
            site_name,
            site_name_harmonised,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_google_sa360__site") }}

    ),
{% endif %}

{% if var('include_gemius', false) %}
    gemius AS (

        SELECT

            '1' AS granularity,

            -- Site
            site_id,
            site_name,
            site_name_harmonised,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_gemius__site") }}

    ),
{% endif %}

{% if var('include_site_serve', false) %}
    site_serve AS (

        SELECT

            '2' AS granularity,

            -- Site
            site_id,
            site_name,
            site_name AS site_name_harmonised,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_site_serve__site") }}

    ),
{% endif %}

unioned AS (

    {{ union_ctes(ctes = enabled_packages) }}

),

default_record AS (
    SELECT
        granularity,
        site_id,
        site_name,
        site_name_harmonised,
        insertion_timestamp
    FROM unioned
    UNION ALL
    SELECT
        'N/A' AS granularity,
        'N/A' AS site_id,
        'N/A' AS site_name,
        'N/A' AS site_name_harmonised,
        CURRENT_TIMESTAMP() AS insertion_timestamp
),

dedup AS (
    SELECT
        * EXCEPT (insertion_timestamp),
        ROW_NUMBER() OVER (
            PARTITION BY site_id
            ORDER BY granularity ASC, insertion_timestamp DESC   -- Prioritise all platforms over SSI.
        ) AS row_num
    FROM default_record
    QUALIFY row_num = 1
)

SELECT
    * EXCEPT (row_num, granularity),
    CURRENT_TIMESTAMP() AS insertion_timestamp
FROM dedup
