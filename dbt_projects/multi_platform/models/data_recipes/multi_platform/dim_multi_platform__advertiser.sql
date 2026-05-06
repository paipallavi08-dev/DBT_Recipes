{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}
{% set platforms = [
    'adform',
    'adglow',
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
    'reddit',
    'site_serve',
    'sklik',
    'snapchat',
    'teads',
    'tiktok',
    'ttd',
    'twitter_ads',
    'xandr'
] %}
{% set enabled_packages = get_enabled_packages(platforms) %}
{% set is_enabled = check_any_platform_enabled(platforms) %}

/*
google_ads_table and microsoft_ads_table variables are used in the sa360 cte
to avoid any compilation error while using ref() within a conditional block 
in sa360_site_exclusions macro
*/

{% if var('include_google_ads', false) %}
    {% set google_ads_table = ref('dim_google_ads__advertiser') %}
{% else %}
    {% set google_ads_table = none %}
{% endif %}

{% if var('include_microsoft_ads', false) %}
    {% set microsoft_ads_table = ref('dim_microsoft_ads__advertiser') %}
{% else %}
    {% set microsoft_ads_table = none %}
{% endif %}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "multi_platform"] + platforms,
        enabled = is_enabled
    )
}}

WITH

{% if var('include_google_ads', false) %}
    google_ads AS (

        SELECT

            '1' AS granularity,
            -- Advertisers
            advertiser_id,
            advertiser_name,
            advertiser_name_harmonised,
            advertiser_budget,
            CAST(NULL AS STRING) AS account_number,
            CAST(NULL AS STRING) AS advertiser_status,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_google_ads__advertiser") }}

    ),
{% endif %}

{% if var('include_adform', false) %}
    adform AS (

        SELECT

            '1' AS granularity,
            -- Advertisers
            advertiser_id,
            advertiser_name,
            advertiser_name_harmonised,
            CAST(NULL AS NUMERIC) AS advertiser_budget,
            CAST(NULL AS STRING) AS account_number,
            CAST(NULL AS STRING) AS advertiser_status,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_adform__advertiser") }}

    ),
{% endif %}

{% if var('include_adglow', false) %}
    adglow AS (

        SELECT

            '1' AS granularity,
            -- Advertisers
            advertiser_id,
            advertiser_name,
            advertiser_name AS advertiser_name_harmonised,
            CAST(NULL AS NUMERIC) AS advertiser_budget,
            CAST(NULL AS STRING) AS account_number,
            CAST(NULL AS STRING) AS advertiser_status,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_adglow__advertiser") }}

    ),
{% endif %}

{% if var('include_amazon_dsp', false) %}
    amazon_dsp AS (

        SELECT

            '1' AS granularity,
            -- Advertisers
            advertiser_id,
            advertiser_name,
            advertiser_name_harmonised,
            CAST(NULL AS NUMERIC) AS advertiser_budget,
            CAST(NULL AS STRING) AS account_number,
            CAST(NULL AS STRING) AS advertiser_status,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_amazon_dsp__advertiser") }}

    ),
{% endif %}

{% if var('include_apple_search_ads', false) %}
    apple_search_ads AS (

        SELECT

            '1' AS granularity,
            -- Advertisers
            advertiser_id,
            advertiser_name,
            advertiser_name_harmonised,
            CAST(NULL AS NUMERIC) AS advertiser_budget,
            CAST(NULL AS STRING) AS account_number,
            CAST(NULL AS STRING) AS advertiser_status,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_apple_search_ads__advertiser") }}

    ),
{% endif %}

{% if var('include_facebook_ads', false) %}
    facebook_ads AS (

        SELECT

            '1' AS granularity,
            -- Advertisers
            advertiser_id,
            advertiser_name,
            advertiser_name_harmonised,
            CAST(NULL AS NUMERIC) AS advertiser_budget,
            CAST(NULL AS STRING) AS account_number,
            CAST(NULL AS STRING) AS advertiser_status,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_facebook_ads__advertiser") }}

    ),
{% endif %}

{% if var('include_linkedin', false) %}
    linkedin AS (

        SELECT

            '1' AS granularity,
            -- Advertisers
            advertiser_id,
            advertiser_name,
            advertiser_name_harmonised,
            CAST(NULL AS NUMERIC) AS advertiser_budget,
            CAST(NULL AS STRING) AS account_number,
            advertiser_status,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_linkedin__advertiser") }}

    ),
{% endif %}

{% if var('include_microsoft_ads', false) %}
    microsoft_ads AS (

        SELECT

            '1' AS granularity,
            -- Advertisers
            advertiser_id,
            advertiser_name,
            advertiser_name_harmonised,
            CAST(NULL AS NUMERIC) AS advertiser_budget,
            account_number,
            advertiser_status,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_microsoft_ads__advertiser") }}

    ),
{% endif %}

{% if var('include_pinterest', false) %}
    pinterest AS (

        SELECT

            '1' AS granularity,
            -- Advertisers
            advertiser_id,
            advertiser_name,
            advertiser_name_harmonised,
            CAST(NULL AS NUMERIC) AS advertiser_budget,
            CAST(NULL AS STRING) AS account_number,
            CAST(NULL AS STRING) AS advertiser_status,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_pinterest__advertiser") }}

    ),
{% endif %}

{% if var('include_sklik', false) %}
    sklik AS (

        SELECT

            '1' AS granularity,
            -- Advertisers
            advertiser_id,
            advertiser_name,
            advertiser_name_harmonised,
            CAST(NULL AS NUMERIC) AS advertiser_budget,
            CAST(NULL AS STRING) AS account_number,
            CAST(NULL AS STRING) AS advertiser_status,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_sklik__advertiser") }}

    ),
{% endif %}

{% if var('include_snapchat', false) %}
    snapchat AS (

        SELECT

            '1' AS granularity,
            -- Advertisers
            advertiser_id,
            advertiser_name,
            advertiser_name_harmonised,
            advertiser_budget,
            CAST(NULL AS STRING) AS account_number,
            advertiser_status,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_snapchat__advertiser") }}

    ),
{% endif %}

{% if var('include_tiktok', false) %}
    tiktok AS (

        SELECT

            '1' AS granularity,
            -- Advertisers
            advertiser_id,
            advertiser_name,
            advertiser_name_harmonised,
            CAST(NULL AS NUMERIC) AS advertiser_budget,
            CAST(NULL AS STRING) AS account_number,
            advertiser_status,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_tiktok__advertiser") }}

    ),
{% endif %}

{% if var('include_google_cm360', false) %}
    google_cm360 AS (

        SELECT

            '1' AS granularity,
            -- Advertisers
            advertiser_id,
            advertiser_name,
            advertiser_name_harmonised,
            CAST(NULL AS NUMERIC) AS advertiser_budget,
            CAST(NULL AS STRING) AS account_number,
            CAST(NULL AS STRING) AS advertiser_status,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_google_cm360__advertiser") }}

    ),
{% endif %}

{% if var('include_google_dv360', false) %}
    google_dv360 AS (

        SELECT

            '1' AS granularity,
            -- Advertisers
            advertiser_id,
            advertiser_name,
            advertiser_name_harmonised,
            CAST(NULL AS NUMERIC) AS advertiser_budget,
            CAST(NULL AS STRING) AS account_number,
            CAST(NULL AS STRING) AS advertiser_status,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_google_dv360__advertiser") }}

    ),
{% endif %}

{% if var('include_xandr', false) %}
    xandr AS (

        SELECT

            '1' AS granularity,
            -- Advertisers
            advertiser_id,
            advertiser_name,
            advertiser_name_harmonised,
            CAST(NULL AS NUMERIC) AS advertiser_budget,
            CAST(NULL AS STRING) AS account_number,
            CAST(NULL AS STRING) AS advertiser_status,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_xandr__advertiser") }}

    ),
{% endif %}

{% if var('include_google_ads_youtube', false) %}
    google_ads_youtube AS (

        SELECT

            '1' AS granularity,
            -- Advertisers
            advertiser_id,
            advertiser_name,
            advertiser_name_harmonised,
            CAST(NULL AS NUMERIC) AS advertiser_budget,
            CAST(NULL AS STRING) AS account_number,
            CAST(NULL AS STRING) AS advertiser_status,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_google_ads_youtube__advertiser") }}
        {% if var('include_google_ads', false) %}
        WHERE advertiser_id NOT IN (
            SELECT advertiser_id
            FROM {{ ref("dim_google_ads__advertiser") }}
        )
        {% endif %}

    ),
{% endif %}

{% if var('include_google_dv360_youtube', false) %}
    google_dv360_youtube AS (

        SELECT

            '1' AS granularity,
            -- Advertisers
            advertiser_id,
            advertiser_name,
            advertiser_name_harmonised,
            CAST(NULL AS NUMERIC) AS advertiser_budget,
            CAST(NULL AS STRING) AS account_number,
            CAST(NULL AS STRING) AS advertiser_status,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_google_dv360_youtube__advertiser") }}

    ),
{% endif %}

{% if var('include_criteo', false) %}
    criteo AS (

        SELECT

            '1' AS granularity,
            -- Advertisers
            advertiser_id,
            advertiser_name,
            advertiser_name_harmonised,
            CAST(NULL AS NUMERIC) AS advertiser_budget,
            CAST(NULL AS STRING) AS account_number,
            CAST(NULL AS STRING) AS advertiser_status,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_criteo__advertiser") }}

    ),
{% endif %}

{% if var('include_line_ads', false) %}
    line_ads AS (

        SELECT

            '1' AS granularity,
            -- Advertisers
            advertiser_id,
            advertiser_name,
            advertiser_name_harmonised,
            CAST(NULL AS NUMERIC) AS advertiser_budget,
            CAST(NULL AS STRING) AS account_number,
            CAST(NULL AS STRING) AS advertiser_status,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_line_ads__advertiser") }}

    ),
{% endif %}

{% if var('include_google_sa360', false) %}
    google_sa360 AS (

        SELECT

            '1' AS granularity,
            -- Advertisers
            advertiser_id,
            advertiser_name,
            advertiser_name_harmonised,
            CAST(NULL AS NUMERIC) AS advertiser_budget,
            CAST(NULL AS STRING) AS account_number,
            CAST(NULL AS STRING) AS advertiser_status,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_google_sa360__advertiser") }}
        WHERE
            1 = 1
            {{- sa360_site_exclusions(google_ads_table=google_ads_table, microsoft_ads_table=microsoft_ads_table) }}

    ),
{% endif %}

{% if var('include_ttd', false) %}
    ttd AS (

        SELECT

            '1' AS granularity,
            -- Advertisers
            advertiser_id,
            advertiser_name,
            advertiser_name_harmonised,
            CAST(NULL AS NUMERIC) AS advertiser_budget,
            CAST(NULL AS STRING) AS account_number,
            CAST(NULL AS STRING) AS advertiser_status,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_ttd__advertiser") }}

    ),
{% endif %}

{% if var('include_flashtalking', false) %}
    flashtalking AS (

        SELECT

            '1' AS granularity,
            -- Advertisers
            advertiser_id,
            advertiser_name,
            advertiser_name_harmonised,
            CAST(NULL AS NUMERIC) AS advertiser_budget,
            CAST(NULL AS STRING) AS account_number,
            CAST(NULL AS STRING) AS advertiser_status,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_flashtalking__advertiser") }}

    ),
{% endif %}

{% if var('include_twitter_ads', false) %}
    twitter_ads AS (

        SELECT

            '1' AS granularity,
            -- Advertisers
            advertiser_id,
            advertiser_name,
            advertiser_name_harmonised,
            CAST(NULL AS NUMERIC) AS advertiser_budget,
            CAST(NULL AS STRING) AS account_number,
            CAST(NULL AS STRING) AS advertiser_status,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_twitter_ads__advertiser") }}

    ),
{% endif %}

{% if var('include_teads', false) %}
    teads AS (

        SELECT

            '1' AS granularity,
            -- Advertisers
            advertiser_id,
            advertiser_name,
            advertiser_name_harmonised,
            CAST(NULL AS NUMERIC) AS advertiser_budget,
            CAST(NULL AS STRING) AS account_number,
            CAST(NULL AS STRING) AS advertiser_status,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_teads__advertiser") }}

    ),
{% endif %}

{% if var('include_reddit', false) %}
    reddit AS (

        SELECT

            '1' AS granularity,
            -- Advertisers
            advertiser_id,
            advertiser_name,
            advertiser_name_harmonised,
            CAST(NULL AS NUMERIC) AS advertiser_budget,
            CAST(NULL AS STRING) AS account_number,
            CAST(NULL AS STRING) AS advertiser_status,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_reddit__advertiser") }}
    ),
{% endif %}

{% if var('include_site_serve', false) %}
    site_serve AS (

        SELECT

            '2' AS granularity,
            -- Advertisers
            advertiser_id,
            advertiser_name,
            advertiser_name AS advertiser_name_harmonised,
            CAST(NULL AS NUMERIC) AS advertiser_budget,
            CAST(NULL AS STRING) AS account_number,
            CAST(NULL AS STRING) AS advertiser_status,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_site_serve__advertiser") }}
    ),
{% endif %}

unioned AS (

    {{ union_ctes(ctes = enabled_packages) }}

),

default_record AS (
    SELECT
        granularity,
        advertiser_id,
        advertiser_name,
        advertiser_name_harmonised,
        advertiser_budget,
        account_number,
        advertiser_status,
        insertion_timestamp
    FROM unioned
    UNION ALL
    SELECT
        'N/A' AS granularity,
        'N/A' AS advertiser_id,
        'N/A' AS advertiser_name,
        'N/A' AS advertiser_name_harmonised,
        0 AS advertiser_budget,
        'N/A' AS account_number,
        'N/A' AS advertiser_status,
        CURRENT_TIMESTAMP() AS insertion_timestamp
),

dedup AS (
    SELECT
        * EXCEPT (insertion_timestamp),
        ROW_NUMBER() OVER (
            PARTITION BY advertiser_id
            ORDER BY granularity ASC, insertion_timestamp DESC   -- Prioritise all platforms over SSI.
        ) AS row_num
    FROM default_record
    QUALIFY row_num = 1
)

SELECT
    * EXCEPT (row_num, granularity),
    CURRENT_TIMESTAMP() AS insertion_timestamp
FROM dedup
