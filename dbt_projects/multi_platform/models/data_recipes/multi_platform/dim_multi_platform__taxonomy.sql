{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}
{% set platforms = get_taxonomy_platforms() %}
{% set enabled_packages = get_enabled_packages(platforms) %}
{% set is_enabled = check_any_platform_enabled(platforms) %}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "multi_platform", "taxonomy"] + platforms,
        enabled = is_enabled and var('include_taxonomy', false)
    )
}}

{% set select_columns %}

    -- Entity Hierarchy
    entity_hierarchy_id,

    -- Advertiser
    advertiser_id,
    advertiser_name,

    -- Campaign
    campaign_id,
    campaign_name,

    -- Media buy
    media_buy_id,
    media_buy_name,

    -- Creative
    creative_id,
    creative_name,

    -- Rule
    rule_id,
    rule_split_id,

    -- Taxonomy
    rule_entity_field,
    rule_position,
    rule_taxonomy_label,
    entity_value_segment,

    -- Metadata
    insertion_timestamp

{% endset %}

WITH

{% if var('include_facebook_ads', false) %}

    facebook_ads AS (
        SELECT
            {{ select_columns }}
        FROM {{ ref("dim_facebook_ads__taxonomy") }}
    ),

{% endif %}

{% if var('include_google_ads', false) %}

    google_ads AS (
        SELECT
            {{ select_columns }}
        FROM {{ ref("dim_google_ads__taxonomy") }}
    ),

{% endif %}

{% if var('include_google_cm360', false) %}

    google_cm360 AS (
        SELECT
            {{ select_columns }}
        FROM {{ ref("dim_google_cm360__taxonomy") }}
    ),

{% endif %}

{% if var('include_google_dv360', false) %}

    google_dv360 AS (
        SELECT
            {{ select_columns }}
        FROM {{ ref("dim_google_dv360__taxonomy") }}
    ),

{% endif %}

{% if var('include_google_sa360', false) %}

    google_sa360 AS (
        SELECT
            {{ select_columns }}
        FROM {{ ref("dim_google_sa360__taxonomy") }}
    ),

{% endif %}

{% if var('include_linkedin', false) %}

    linkedin AS (
        SELECT
            {{ select_columns }}
        FROM {{ ref("dim_linkedin__taxonomy") }}
    ),

{% endif %}

{% if var('include_microsoft_ads', false) %}

    microsoft_ads AS (
        SELECT
            {{ select_columns }}
        FROM {{ ref("dim_microsoft_ads__taxonomy") }}
    ),

{% endif %}

{% if var('include_reddit', false) %}

    reddit AS (
        SELECT
            {{ select_columns }}
        FROM {{ ref("dim_reddit__taxonomy") }}
    ),

{% endif %}

{% if var('include_sklik', false) %}

    sklik AS (
        SELECT
            {{ select_columns }}
        FROM {{ ref("dim_sklik__taxonomy") }}
    ),

{% endif %}

{% if var('include_snapchat', false) %}

    snapchat AS (
        SELECT
            {{ select_columns }}
        FROM {{ ref("dim_snapchat__taxonomy") }}
    ),

{% endif %}

{% if var('include_tiktok', false) %}

    tiktok AS (
        SELECT
            {{ select_columns }}
        FROM {{ ref("dim_tiktok__taxonomy") }}
    ),

{% endif %}

{% if var('include_teads', false) %}

    teads AS (
        SELECT
            {{ select_columns }}
        FROM {{ ref("dim_teads__taxonomy") }}
    ),

{% endif %}

{% if var('include_gemius', false) %}

    gemius AS (
        SELECT
            {{ select_columns }}
        FROM {{ ref("dim_gemius__taxonomy") }}
    ),

{% endif %}

unioned AS (

    {{ union_ctes(ctes = enabled_packages) }}

),

dedup AS (
    SELECT
        * EXCEPT (insertion_timestamp),
        ROW_NUMBER() OVER (
            PARTITION BY entity_hierarchy_id, rule_entity_field, rule_taxonomy_label
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM unioned

    QUALIFY row_num = 1
)

SELECT
    * EXCEPT (row_num),
    CURRENT_TIMESTAMP() AS insertion_timestamp
FROM dedup
