{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}
{% set platforms = [
    'adform',
    'adglow',
    'adjust',
    'amazon_dsp',
    'apple_search_ads',
    'criteo',
    'facebook_ads',
    'flashtalking',
    'google_ads',
    'google_ads_youtube',
    'google_sa360',
    'google_cm360',
    'google_dv360',
    'google_dv360_youtube',
    'line_ads',
    'linkedin',
    'microsoft_ads',
    'pinterest',
    'teads',
    'reddit',
    'sklik',
    'snapchat',
    'tiktok',
    'ttd',
    'twitter_ads',
    'xandr',
    'gemius'
] %}
{% set enabled_packages = get_enabled_packages(platforms) %}
{% set is_enabled = check_any_platform_enabled(platforms) %}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "resource"] + platforms,
        enabled = is_enabled
    )
}}

WITH

pbi_page AS (

            SELECT
            -- Attributes
            page,
            dimension,
            page_id,
            type
            
            FROM  {{ ref("sd__pbi__page_settings_dimension") }}
         
),

{% if var('include_google_ads', false) %}
    google_ads AS (

        SELECT
            -- Attributes
            page,
            dimension,
            page_id,
            type

            FROM  pbi_page
            WHERE page_id IN (2, 1, 7)
),
{% endif %}

{% if var('include_adform', false) %}
    adform AS (

        SELECT
             -- Attributes
            page,
            dimension,
            page_id,
            type

            FROM  pbi_page
            WHERE page_id IN (4, 1, 7)
    ),
{% endif %}

{% if var('include_adglow', false) %}
    adglow AS (

        SELECT
             -- Attributes
            page,
            dimension,
            page_id,
            type

            FROM  pbi_page
            WHERE page_id IN (3, 1, 7)
    ),
{% endif %}

{% if var('include_adjust', false) %}
    adjust AS (

        SELECT
             -- Attributes
            page,
            dimension,
            page_id,
            type

            FROM  pbi_page
            WHERE page_id IN (4, 1, 7)
    ),
{% endif %}

{% if var('include_amazon_dsp', false) %}
    amazon_dsp AS (

        SELECT
             -- Attributes
            page,
            dimension,
            page_id,
            type

            FROM  pbi_page
            WHERE page_id IN (4, 1, 7)
    ),
{% endif %}

{% if var('include_apple_search_ads', false) %}
    apple_search_ads AS (

       SELECT
             -- Attributes
            page,
            dimension,
            page_id,
            type

            FROM  pbi_page
            WHERE page_id IN (2, 1, 7)
    ),
{% endif %}

{% if var('include_facebook_ads', false) %}
    facebook_ads AS (

        SELECT
             -- Attributes
            page,
            dimension,
            page_id,
            type

            FROM  pbi_page
            WHERE page_id IN (3, 1, 7)
    ),
{% endif %}

{% if var('include_linkedin', false) %}
    linkedin AS (

        SELECT
             -- Attributes
            page,
            dimension,
            page_id,
            type

            FROM pbi_page
            WHERE page_id IN (3, 1, 7)
    ),
{% endif %}

{% if var('include_microsoft_ads', false) %}
    microsoft_ads AS (

      SELECT
             -- Attributes
            page,
            dimension,
            page_id,
            type

            FROM  pbi_page
            WHERE page_id IN (2, 1, 7)
    ),
{% endif %}

{% if var('include_pinterest', false) %}
    pinterest AS (

        SELECT
             -- Attributes
            page,
            dimension,
            page_id,
            type

            FROM pbi_page
            WHERE page_id IN (3, 1, 7)
    ),
{% endif %}

{% if var('include_reddit', false) %}
    reddit AS (

        SELECT
             -- Attributes
            page,
            dimension,
            page_id,
            type

            FROM pbi_page
            WHERE page_id IN (3, 1, 7)
    ),
{% endif %}

{% if var('include_sklik', false) %}
    sklik AS (

        SELECT
            -- Attributes
            page,
            dimension,
            page_id,
            type

            FROM  pbi_page
            WHERE page_id IN (3, 1, 7)
    ),
{% endif %}

{% if var('include_snapchat', false) %}
    snapchat AS (

        SELECT
             -- Attributes
            page,
            dimension,
            page_id,
            type

            FROM  pbi_page
            WHERE page_id IN (3, 1, 7)
    ),
{% endif %}

{% if var('include_tiktok', false) %}
    tiktok AS (

        SELECT
             -- Attributes
            page,
            dimension,
            page_id,
            type

            FROM  pbi_page
            WHERE page_id IN (3, 1, 7)
    ),
{% endif %}

{% if var('include_google_cm360', false) %}
    google_cm360 AS (

        SELECT
             -- Attributes
            page,
            dimension,
            page_id,
            type

            FROM  pbi_page
            WHERE page_id IN (4, 1, 7)
    ),
{% endif %}

{% if var('include_google_dv360', false) %}
    google_dv360 AS (

        SELECT
             -- Attributes
            page,
            dimension,
            page_id,
            type

            FROM  pbi_page
            WHERE page_id IN (4, 1, 7)
    ),
{% endif %}

{% if var('include_xandr', false) %}
    xandr AS (

       SELECT
             -- Attributes
            page,
            dimension,
            page_id,
            type

            FROM  pbi_page
            WHERE page_id IN (4, 1, 7)
    ),
{% endif %}

{% if var('include_google_ads_youtube', false) %}
    google_ads_youtube AS (

        SELECT
             -- Attributes
            page,
            dimension,
            page_id,
            type

            FROM  pbi_page
            WHERE page_id IN (5, 1, 7)
    ),
{% endif %}

{% if var('include_google_dv360_youtube', false) %}
    google_dv360_youtube AS (

        SELECT
             -- Attributes
            page,
            dimension,
            page_id,
            type

            FROM  pbi_page
            WHERE page_id IN (4, 1, 7)
    ),
{% endif %}

{% if var('include_criteo', false) %}
    criteo AS (

        SELECT
             -- Attributes
            page,
            dimension,
            page_id,
            type

            FROM  pbi_page
            WHERE page_id IN (4, 1, 7)

    ),
{% endif %}

{% if var('include_line_ads', false) %}
    line_ads AS (

        SELECT
             -- Attributes
            page,
            dimension,
            page_id,
            type

            FROM  pbi_page
            WHERE page_id IN (4, 1, 7)
    ),
{% endif %}

{% if var('include_google_sa360', false) %}
    google_sa360 AS (

        SELECT
             -- Attributes
            page,
            dimension,
            page_id,
            type

            FROM  pbi_page
            WHERE page_id IN (2, 1, 7)
    ),
{% endif %}

{% if var('include_ttd', false) %}
    ttd AS (

        SELECT
             -- Attributes
            page,
            dimension,
            page_id,
            type

            FROM  pbi_page
            WHERE page_id IN (4, 1, 7)
    ),
{% endif %}

{% if var('include_flashtalking', false) %}
    flashtalking AS (

        SELECT
             -- Attributes
            page,
            dimension,
            page_id,
            type

            FROM  pbi_page
            WHERE page_id IN (4, 1, 7)
    ),
{% endif %}

{% if var('include_twitter_ads', false) %}
    twitter_ads AS (

        SELECT
             -- Attributes
            page,
            dimension,
            page_id,
            type

            FROM pbi_page
            WHERE page_id IN (3, 1, 7)
    ),
{% endif %}

{% if var('include_teads', false) %}
    teads AS (

        SELECT
             -- Attributes
            page,
            dimension,
            page_id,
            type

            FROM  pbi_page
            WHERE page_id IN (4, 1, 7)
    ),
{% endif %}

{% if var('include_gemius', false) %}
    gemius AS (

        SELECT
             -- Attributes
            page,
            dimension,
            page_id,
            type

            FROM  pbi_page
            WHERE page_id IN (4, 1, 7)
    ),
{% endif %}

unioned AS (

    {{ union_ctes(ctes = enabled_packages) }}

),


dedup AS (
    SELECT
        * ,
        ROW_NUMBER() OVER (
            PARTITION BY dimension, page_id
            ORDER BY page_id, dimension DESC
        ) AS row_num
    FROM unioned
    QUALIFY row_num = 1
),

{% set taxonomy_platforms = get_taxonomy_platforms() %}
{% set is_taxonomy_enabled = check_any_platform_enabled(taxonomy_platforms) %}

taxonomy_enhancements AS (
    SELECT

        page,
        -- If the dimension is an entity name, append " (Taxonomy)" to the value to distinguish against platform fields
        CASE
            WHEN type = 'taxonomy' AND dimension IN ('Advertiser Name', 'Campaign Name', 'Media Buy Name', 'Creative Name')
                THEN CONCAT(dimension, ' (Taxonomy)')
            ELSE dimension
        END AS dimension,
        page_id,
        type,
        CASE
            WHEN type = 'taxonomy' AND dimension IN (
                SELECT DISTINCT rule_taxonomy_label
                {% if is_taxonomy_enabled and var('include_taxonomy', false) -%}
                    FROM {{ ref('dim_multi_platform__taxonomy') }}
                {%- else -%}
                    FROM (SELECT CAST(NULL AS STRING) AS rule_taxonomy_label)
                {%- endif %}
            ) THEN true
            ELSE false
        END AS is_taxonomy_enabled

    FROM dedup
)

SELECT
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp
FROM taxonomy_enhancements
