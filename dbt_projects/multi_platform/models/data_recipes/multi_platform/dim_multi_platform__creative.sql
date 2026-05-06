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
    'google_cm360',
    'google_dv360',
    'google_dv360_youtube',
    'google_sa360',
    'line_ads',
    'linkedin',
    'microsoft_ads',
    'pinterest',
    'reddit',
    'site_serve',
    'sklik',
    'snapchat',
    'tiktok',
    'teads',
    'ttd',
    'twitter_ads',
    'xandr',
    'gemius'
] %}
{% set enabled_packages = get_enabled_packages(platforms) %}
{% set is_enabled = check_any_platform_enabled(platforms) %}

/*
google_ads_table and microsoft_ads_table variables are used in the sa360 cte
to avoid any compilation error while using ref() within a conditional block 
in sa360_site_exclusions macro
*/

{% if var('include_google_ads', false) %}
    {% set google_ads_table = ref('dim_google_ads__creative') %}
{% else %}
    {% set google_ads_table = none %}
{% endif %}

{% if var('include_microsoft_ads', false) %}
    {% set microsoft_ads_table = ref('dim_microsoft_ads__creative') %}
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
            -- Creatives
            creative_id,
            creative_name,
            creative_name_harmonised,
            creative_status,
            creative_type,
            creative_tracking_url_template,
            CAST(NULL AS STRING) AS creative_text_uri,
            CAST(NULL AS STRING) AS creative_format,
            CAST(NULL AS STRING) AS creative_image,
            CAST(NULL AS STRING) AS creative_click_url,
            creative_display_url,
            creative_final_url,
            CAST(NULL AS STRING) AS creative_image_url,
            CAST(NULL AS STRING) AS creative_post_id,
            creative_title_name,
            CAST(NULL AS STRING) AS creative_library_name,
            creative_height,
            creative_width,
            creative_size,
            CAST(NULL AS STRING) AS creative_concept,
            CAST(NULL AS STRING) AS title_part_1,
            CAST(NULL AS STRING) AS title_part_2,
            CAST(NULL AS STRING) AS title_part_3,
            creative_headline,
            creative_label,
            CAST(NULL AS STRING) AS creative_asset_id,
            CAST(NULL AS STRING) AS creative_url_tags,
            CAST(NULL AS STRING) AS creative_category,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_google_ads__creative") }}

    ),
{% endif %}

{% if var('include_google_ads_youtube', false) %}
    google_ads_youtube AS (

        SELECT

            '1' AS granularity,
            -- Creatives
            creative_id,
            creative_name,
            creative_name_harmonised,
            CAST(NULL AS STRING) AS creative_status,
            creative_type,
            CAST(NULL AS STRING) AS creative_tracking_url_template,
            CAST(NULL AS STRING) AS creative_text_uri,
            CAST(NULL AS STRING) AS creative_format,
            CAST(NULL AS STRING) AS creative_image,
            CAST(NULL AS STRING) AS creative_click_url,
            CAST(NULL AS STRING) AS creative_display_url,
            CAST(NULL AS STRING) AS creative_final_url,
            CAST(NULL AS STRING) AS creative_image_url,
            CAST(NULL AS STRING) AS creative_post_id,
            CAST(NULL AS STRING) AS creative_title_name,
            CAST(NULL AS STRING) AS creative_library_name,
            creative_height,
            creative_width,
            creative_size,
            CAST(NULL AS STRING) AS creative_concept,
            CAST(NULL AS STRING) AS title_part_1,
            CAST(NULL AS STRING) AS title_part_2,
            CAST(NULL AS STRING) AS title_part_3,
            creative_headline,
            creative_label,
            CAST(NULL AS STRING) AS creative_asset_id,
            CAST(NULL AS STRING) AS creative_url_tags,
            CAST(NULL AS STRING) AS creative_category,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_google_ads_youtube__creative") }}
        {% if var('include_google_ads', false) %}
        WHERE creative_id NOT IN (
            SELECT creative_id
            FROM {{ ref("dim_google_ads__creative") }}
        )
        {% endif %}

    ),
{% endif %}

{% if var('include_adform', false) %}
    adform AS (

        SELECT

            '1' AS granularity,
            -- Creatives
            creative_id,
            creative_name,
            creative_name_harmonised,
            CAST(NULL AS STRING) AS creative_status,
            creative_type,
            CAST(NULL AS STRING) AS creative_tracking_url_template,
            CAST(NULL AS STRING) AS creative_text_uri,
            CAST(NULL AS STRING) AS creative_format,
            CAST(NULL AS STRING) AS creative_image,
            CAST(NULL AS STRING) AS creative_click_url,
            CAST(NULL AS STRING) AS creative_display_url,
            CAST(NULL AS STRING) AS creative_final_url,
            CAST(NULL AS STRING) AS creative_image_url,
            CAST(NULL AS STRING) AS creative_post_id,
            CAST(NULL AS STRING) AS creative_title_name,
            CAST(NULL AS STRING) AS creative_library_name,
            CAST(NULL AS STRING) AS creative_height,
            CAST(NULL AS STRING) AS creative_width,
            creative_size,
            CAST(NULL AS STRING) AS creative_concept,
            CAST(NULL AS STRING) AS title_part_1,
            CAST(NULL AS STRING) AS title_part_2,
            CAST(NULL AS STRING) AS title_part_3,
            CAST(NULL AS STRING) AS creative_headline,
            CAST(NULL AS STRING) AS creative_label,
            CAST(NULL AS STRING) AS creative_asset_id,
            CAST(NULL AS STRING) AS creative_url_tags,
            creative_category,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_adform__creative") }}

    ),
{% endif %}

{% if var('include_adjust', false) %}
    adjust AS (

        SELECT

            '1' AS granularity,
            -- Creatives
            creative_id,
            creative_name,
            creative_name_harmonised,
            CAST(NULL AS STRING) AS creative_status,
            CAST(NULL AS STRING) AS creative_type,
            CAST(NULL AS STRING) AS creative_tracking_url_template,
            CAST(NULL AS STRING) AS creative_text_uri,
            CAST(NULL AS STRING) AS creative_format,
            CAST(NULL AS STRING) AS creative_image,
            CAST(NULL AS STRING) AS creative_click_url,
            CAST(NULL AS STRING) AS creative_display_url,
            CAST(NULL AS STRING) AS creative_final_url,
            CAST(NULL AS STRING) AS creative_image_url,
            CAST(NULL AS STRING) AS creative_post_id,
            CAST(NULL AS STRING) AS creative_title_name,
            CAST(NULL AS STRING) AS creative_library_name,
            CAST(NULL AS STRING) AS creative_height,
            CAST(NULL AS STRING) AS creative_width,
            CAST(NULL AS STRING) AS creative_size,
            CAST(NULL AS STRING) AS creative_concept,
            CAST(NULL AS STRING) AS title_part_1,
            CAST(NULL AS STRING) AS title_part_2,
            CAST(NULL AS STRING) AS title_part_3,
            CAST(NULL AS STRING) AS creative_headline,
            CAST(NULL AS STRING) AS creative_label,
            CAST(NULL AS STRING) AS creative_asset_id,
            CAST(NULL AS STRING) AS creative_url_tags,
            CAST(NULL AS STRING) AS creative_category,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_adjust__creative") }}

    ),
{% endif %}

{% if var('include_adglow', false) %}
    adglow AS (

        SELECT

            '1' AS granularity,
            -- Creatives
            creative_id,
            creative_name,
            creative_name AS creative_name_harmonised,
            CAST(NULL AS STRING) AS creative_status,
            CAST(NULL AS STRING) AS creative_type,
            CAST(NULL AS STRING) AS creative_tracking_url_template,
            CAST(NULL AS STRING) AS creative_text_uri,
            CAST(NULL AS STRING) AS creative_format,
            CAST(NULL AS STRING) AS creative_image,
            CAST(NULL AS STRING) AS creative_click_url,
            CAST(NULL AS STRING) AS creative_display_url,
            CAST(NULL AS STRING) AS creative_final_url,
            CAST(NULL AS STRING) AS creative_image_url,
            CAST(NULL AS STRING) AS creative_post_id,
            CAST(NULL AS STRING) AS creative_title_name,
            CAST(NULL AS STRING) AS creative_library_name,
            CAST(NULL AS STRING) AS creative_height,
            CAST(NULL AS STRING) AS creative_width,
            CAST(NULL AS STRING) AS creative_size,
            CAST(NULL AS STRING) AS creative_concept,
            CAST(NULL AS STRING) AS title_part_1,
            CAST(NULL AS STRING) AS title_part_2,
            CAST(NULL AS STRING) AS title_part_3,
            CAST(NULL AS STRING) AS creative_headline,
            CAST(NULL AS STRING) AS creative_label,
            CAST(NULL AS STRING) AS creative_asset_id,
            CAST(NULL AS STRING) AS creative_url_tags,
            CAST(NULL AS STRING) AS creative_category,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_adglow__creative") }}

    ),
{% endif %}

{% if var('include_amazon_dsp', false) %}
    amazon_dsp AS (

        SELECT

            '1' AS granularity,
            -- Creatives
            creative_id,
            creative_name,
            creative_name_harmonised,
            CAST(NULL AS STRING) AS creative_status,
            creative_type,
            CAST(NULL AS STRING) AS creative_tracking_url_template,
            CAST(NULL AS STRING) AS creative_text_uri,
            CAST(NULL AS STRING) AS creative_format,
            CAST(NULL AS STRING) AS creative_image,
            CAST(NULL AS STRING) AS creative_click_url,
            CAST(NULL AS STRING) AS creative_display_url,
            CAST(NULL AS STRING) AS creative_final_url,
            CAST(NULL AS STRING) AS creative_image_url,
            CAST(NULL AS STRING) AS creative_post_id,
            CAST(NULL AS STRING) AS creative_title_name,
            CAST(NULL AS STRING) AS creative_library_name,
            CAST(NULL AS STRING) AS creative_height,
            CAST(NULL AS STRING) AS creative_width,
            creative_size,
            CAST(NULL AS STRING) AS creative_concept,
            CAST(NULL AS STRING) AS title_part_1,
            CAST(NULL AS STRING) AS title_part_2,
            CAST(NULL AS STRING) AS title_part_3,
            CAST(NULL AS STRING) AS creative_headline,
            CAST(NULL AS STRING) AS creative_label,
            CAST(NULL AS STRING) AS creative_asset_id,
            CAST(NULL AS STRING) AS creative_url_tags,
            CAST(NULL AS STRING) AS creative_category,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_amazon_dsp__creative") }}

    ),
{% endif %}

{% if var('include_apple_search_ads', false) %}
    apple_search_ads AS (

        SELECT

            '1' AS granularity,
            -- Creatives
            creative_id,
            creative_name,
            creative_name_harmonised,
            CAST(NULL AS STRING) AS creative_status,
            creative_type,
            CAST(NULL AS STRING) AS creative_tracking_url_template,
            CAST(NULL AS STRING) AS creative_text_uri,
            CAST(NULL AS STRING) AS creative_format,
            CAST(NULL AS STRING) AS creative_image,
            CAST(NULL AS STRING) AS creative_click_url,
            CAST(NULL AS STRING) AS creative_display_url,
            CAST(NULL AS STRING) AS creative_final_url,
            CAST(NULL AS STRING) AS creative_image_url,
            CAST(NULL AS STRING) AS creative_post_id,
            CAST(NULL AS STRING) AS creative_title_name,
            CAST(NULL AS STRING) AS creative_library_name,
            CAST(NULL AS STRING) AS creative_height,
            CAST(NULL AS STRING) AS creative_width,
            CAST(NULL AS STRING) AS creative_size,
            CAST(NULL AS STRING) AS creative_concept,
            CAST(NULL AS STRING) AS title_part_1,
            CAST(NULL AS STRING) AS title_part_2,
            CAST(NULL AS STRING) AS title_part_3,
            CAST(NULL AS STRING) AS creative_headline,
            CAST(NULL AS STRING) AS creative_label,
            CAST(NULL AS STRING) AS creative_asset_id,
            CAST(NULL AS STRING) AS creative_url_tags,
            CAST(NULL AS STRING) AS creative_category,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_apple_search_ads__creative") }}

    ),
{% endif %}

{% if var('include_facebook_ads', false) %}
    facebook_ads AS (

        SELECT

            '1' AS granularity,
            -- Creatives
            creative_id,
            creative_name,
            creative_name_harmonised,
            creative_status,
            creative_type,
            CAST(NULL AS STRING) AS creative_tracking_url_template,
            CAST(NULL AS STRING) AS creative_text_uri,
            CAST(NULL AS STRING) AS creative_format,
            CAST(NULL AS STRING) AS creative_image,
            creative_click_url,
            CAST(NULL AS STRING) AS creative_display_url,
            CAST(NULL AS STRING) AS creative_final_url,
            creative_image_url,
            CAST(NULL AS STRING) AS creative_post_id,
            creative_title_name,
            creative_library_name,
            CAST(NULL AS STRING) AS creative_height,
            CAST(NULL AS STRING) AS creative_width,
            CAST(NULL AS STRING) AS creative_size,
            CAST(NULL AS STRING) AS creative_concept,
            CAST(NULL AS STRING) AS title_part_1,
            CAST(NULL AS STRING) AS title_part_2,
            CAST(NULL AS STRING) AS title_part_3,
            CAST(NULL AS STRING) AS creative_headline,
            CAST(NULL AS STRING) AS creative_label,
            creative_asset_id,
            creative_url_tags,
            CAST(NULL AS STRING) AS creative_category,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_facebook_ads__creative") }}

    ),
{% endif %}

{% if var('include_linkedin', false) %}
    linkedin AS (

        SELECT

            '1' AS granularity,
            -- Creatives
            creative_id,
            creative_name,
            creative_name_harmonised,
            CAST(NULL AS STRING) AS creative_status,
            creative_type,
            CAST(NULL AS STRING) AS creative_tracking_url_template,
            creative_text_uri,
            CAST(NULL AS STRING) AS creative_format,
            creative_image,
            creative_click_url,
            CAST(NULL AS STRING) AS creative_display_url,
            CAST(NULL AS STRING) AS creative_final_url,
            creative_image AS creative_image_url,
            CAST(NULL AS STRING) AS creative_post_id,
            CAST(NULL AS STRING) AS creative_title_name,
            CAST(NULL AS STRING) AS creative_library_name,
            CAST(NULL AS STRING) AS creative_height,
            CAST(NULL AS STRING) AS creative_width,
            CAST(NULL AS STRING) AS creative_size,
            CAST(NULL AS STRING) AS creative_concept,
            CAST(NULL AS STRING) AS title_part_1,
            CAST(NULL AS STRING) AS title_part_2,
            CAST(NULL AS STRING) AS title_part_3,
            CAST(NULL AS STRING) AS creative_headline,
            CAST(NULL AS STRING) AS creative_label,
            CAST(NULL AS STRING) AS creative_asset_id,
            CAST(NULL AS STRING) AS creative_url_tags,
            CAST(NULL AS STRING) AS creative_category,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_linkedin__creative") }}

    ),
{% endif %}

{% if var('include_microsoft_ads', false) %}
    microsoft_ads AS (

        SELECT

            '1' AS granularity,
            -- Creatives
            creative_id,
            creative_name,
            creative_name_harmonised,
            CAST(NULL AS STRING) AS creative_status,
            creative_type,
            CAST(NULL AS STRING) AS creative_tracking_url_template,
            CAST(NULL AS STRING) AS creative_text_uri,
            CAST(NULL AS STRING) AS creative_format,
            CAST(NULL AS STRING) AS creative_image,
            CAST(NULL AS STRING) AS creative_click_url,
            CAST(NULL AS STRING) AS creative_display_url,
            CAST(NULL AS STRING) AS creative_final_url,
            CAST(NULL AS STRING) AS creative_image_url,
            CAST(NULL AS STRING) AS creative_post_id,
            CAST(NULL AS STRING) AS creative_title_name,
            CAST(NULL AS STRING) AS creative_library_name,
            CAST(NULL AS STRING) AS creative_height,
            CAST(NULL AS STRING) AS creative_width,
            CAST(NULL AS STRING) AS creative_size,
            CAST(NULL AS STRING) AS creative_concept,
            title_part_1,
            title_part_2,
            title_part_3,
            creative_headline,
            creative_label,
            CAST(NULL AS STRING) AS creative_asset_id,
            CAST(NULL AS STRING) AS creative_url_tags,
            CAST(NULL AS STRING) AS creative_category,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_microsoft_ads__creative") }}

    ),
{% endif %}

{% if var('include_pinterest', false) %}
    pinterest AS (

        SELECT

            '1' AS granularity,
            -- Creatives
            creative_id,
            creative_name,
            creative_name_harmonised,
            creative_status,
            creative_type,
            CAST(NULL AS STRING) AS creative_tracking_url_template,
            CAST(NULL AS STRING) AS creative_text_uri,
            CAST(NULL AS STRING) AS creative_format,
            CAST(NULL AS STRING) AS creative_image,
            creative_click_url,
            CAST(NULL AS STRING) AS creative_display_url,
            CAST(NULL AS STRING) AS creative_final_url,
            CAST(NULL AS STRING) AS creative_image_url,
            CAST(NULL AS STRING) AS creative_post_id,
            CAST(NULL AS STRING) AS creative_title_name,
            CAST(NULL AS STRING) AS creative_library_name,
            CAST(NULL AS STRING) AS creative_height,
            CAST(NULL AS STRING) AS creative_width,
            CAST(NULL AS STRING) AS creative_size,
            CAST(NULL AS STRING) AS creative_concept,
            CAST(NULL AS STRING) AS title_part_1,
            CAST(NULL AS STRING) AS title_part_2,
            CAST(NULL AS STRING) AS title_part_3,
            CAST(NULL AS STRING) AS creative_headline,
            CAST(NULL AS STRING) AS creative_label,
            CAST(NULL AS STRING) AS creative_asset_id,
            CAST(NULL AS STRING) AS creative_url_tags,
            CAST(NULL AS STRING) AS creative_category,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_pinterest__creative") }}

    ),
{% endif %}

{% if var('include_sklik', false) %}
    sklik AS (

        SELECT

            '1' AS granularity,
            -- Creatives
            creative_id,
            creative_name,
            creative_name_harmonised,
            CAST(NULL AS STRING) AS creative_status,
            creative_type,
            CAST(NULL AS STRING) AS creative_tracking_url_template,
            CAST(NULL AS STRING) AS creative_text_uri,
            CAST(NULL AS STRING) AS creative_format,
            CAST(NULL AS STRING) AS creative_image,
            CAST(NULL AS STRING) AS creative_click_url,
            CAST(NULL AS STRING) AS creative_display_url,
            CAST(NULL AS STRING) AS creative_final_url,
            CAST(NULL AS STRING) AS creative_image_url,
            CAST(NULL AS STRING) AS creative_post_id,
            CAST(NULL AS STRING) AS creative_title_name,
            CAST(NULL AS STRING) AS creative_library_name,
            CAST(NULL AS STRING) AS creative_height,
            CAST(NULL AS STRING) AS creative_width,
            CAST(NULL AS STRING) AS creative_size,
            CAST(NULL AS STRING) AS creative_concept,
            CAST(NULL AS STRING) AS title_part_1,
            CAST(NULL AS STRING) AS title_part_2,
            CAST(NULL AS STRING) AS title_part_3,
            CAST(NULL AS STRING) AS creative_headline,
            CAST(NULL AS STRING) AS creative_label,
            CAST(NULL AS STRING) AS creative_asset_id,
            CAST(NULL AS STRING) AS creative_url_tags,
            CAST(NULL AS STRING) AS creative_category,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_sklik__creative") }}

    ),
{% endif %}

{% if var('include_snapchat', false) %}
    snapchat AS (

        SELECT

            '1' AS granularity,
            -- Creatives
            creative_id,
            creative_name,
            creative_name_harmonised,
            creative_status,
            creative_type,
            CAST(NULL AS STRING) AS creative_tracking_url_template,
            CAST(NULL AS STRING) AS creative_text_uri,
            CAST(NULL AS STRING) AS creative_format,
            CAST(NULL AS STRING) AS creative_image,
            CAST(NULL AS STRING) AS creative_click_url,
            CAST(NULL AS STRING) AS creative_display_url,
            CAST(NULL AS STRING) AS creative_final_url,
            CAST(NULL AS STRING) AS creative_image_url,
            CAST(NULL AS STRING) AS creative_post_id,
            CAST(NULL AS STRING) AS creative_title_name,
            CAST(NULL AS STRING) AS creative_library_name,
            CAST(NULL AS STRING) AS creative_height,
            CAST(NULL AS STRING) AS creative_width,
            CAST(NULL AS STRING) AS creative_size,
            CAST(NULL AS STRING) AS creative_concept,
            CAST(NULL AS STRING) AS title_part_1,
            CAST(NULL AS STRING) AS title_part_2,
            CAST(NULL AS STRING) AS title_part_3,
            CAST(NULL AS STRING) AS creative_headline,
            CAST(NULL AS STRING) AS creative_label,
            CAST(NULL AS STRING) AS creative_asset_id,
            CAST(NULL AS STRING) AS creative_url_tags,
            CAST(NULL AS STRING) AS creative_category,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_snapchat__creative") }}

    ),
{% endif %}

{% if var('include_tiktok', false) %}
    tiktok AS (

        SELECT

            '1' AS granularity,
            -- Advertisers
            creative_id,
            creative_name,
            creative_name_harmonised,
            CAST(NULL AS STRING) AS creative_status,
            creative_type,
            CAST(NULL AS STRING) AS creative_tracking_url_template,
            CAST(NULL AS STRING) AS creative_text_uri,
            creative_format,
            CAST(NULL AS STRING) AS creative_image,
            CAST(NULL AS STRING) AS creative_click_url,
            CAST(NULL AS STRING) AS creative_display_url,
            CAST(NULL AS STRING) AS creative_final_url,
            CAST(NULL AS STRING) AS creative_image_url,
            CAST(NULL AS STRING) AS creative_post_id,
            CAST(NULL AS STRING) AS creative_title_name,
            CAST(NULL AS STRING) AS creative_library_name,
            CAST(NULL AS STRING) AS creative_height,
            CAST(NULL AS STRING) AS creative_width,
            CAST(NULL AS STRING) AS creative_size,
            CAST(NULL AS STRING) AS creative_concept,
            CAST(NULL AS STRING) AS title_part_1,
            CAST(NULL AS STRING) AS title_part_2,
            CAST(NULL AS STRING) AS title_part_3,
            CAST(NULL AS STRING) AS creative_headline,
            CAST(NULL AS STRING) AS creative_label,
            CAST(NULL AS STRING) AS creative_asset_id,
            CAST(NULL AS STRING) AS creative_url_tags,
            CAST(NULL AS STRING) AS creative_category,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_tiktok__creative") }}

    ),
{% endif %}

{% if var('include_google_cm360', false) %}
    google_cm360 AS (

        SELECT

            '1' AS granularity,
            -- Advertisers
            creative_id,
            creative_name,
            creative_name_harmonised,
            CAST(NULL AS STRING) AS creative_status,
            creative_type,
            CAST(NULL AS STRING) AS creative_tracking_url_template,
            CAST(NULL AS STRING) AS creative_text_uri,
            CAST(NULL AS STRING) AS creative_format,
            CAST(NULL AS STRING) AS creative_image,
            CAST(NULL AS STRING) AS creative_click_url,
            CAST(NULL AS STRING) AS creative_display_url,
            CAST(NULL AS STRING) AS creative_final_url,
            CAST(NULL AS STRING) AS creative_image_url,
            CAST(NULL AS STRING) AS creative_post_id,
            CAST(NULL AS STRING) AS creative_title_name,
            CAST(NULL AS STRING) AS creative_library_name,
            CAST(NULL AS STRING) AS creative_height,
            CAST(NULL AS STRING) AS creative_width,
            creative_size,
            CAST(NULL AS STRING) AS creative_concept,
            CAST(NULL AS STRING) AS title_part_1,
            CAST(NULL AS STRING) AS title_part_2,
            CAST(NULL AS STRING) AS title_part_3,
            CAST(NULL AS STRING) AS creative_headline,
            CAST(NULL AS STRING) AS creative_label,
            CAST(NULL AS STRING) AS creative_asset_id,
            CAST(NULL AS STRING) AS creative_url_tags,
            CAST(NULL AS STRING) AS creative_category,


            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_google_cm360__creative") }}

    ),
{% endif %}

{% if var('include_google_dv360', false) %}
    google_dv360 AS (

        SELECT

            '1' AS granularity,
            -- Creatives
            creative_id,
            creative_name,
            creative_name_harmonised,
            CAST(NULL AS STRING) AS creative_status,
            creative_type,
            CAST(NULL AS STRING) AS creative_tracking_url_template,
            CAST(NULL AS STRING) AS creative_text_uri,
            CAST(NULL AS STRING) AS creative_format,
            CAST(NULL AS STRING) AS creative_image,
            CAST(NULL AS STRING) AS creative_click_url,
            CAST(NULL AS STRING) AS creative_display_url,
            CAST(NULL AS STRING) AS creative_final_url,
            CAST(NULL AS STRING) AS creative_image_url,
            CAST(NULL AS STRING) AS creative_post_id,
            CAST(NULL AS STRING) AS creative_title_name,
            CAST(NULL AS STRING) AS creative_library_name,
            creative_height,
            creative_width,
            creative_size,
            CAST(NULL AS STRING) AS creative_concept,
            CAST(NULL AS STRING) AS title_part_1,
            CAST(NULL AS STRING) AS title_part_2,
            CAST(NULL AS STRING) AS title_part_3,
            CAST(NULL AS STRING) AS creative_headline,
            CAST(NULL AS STRING) AS creative_label,
            CAST(NULL AS STRING) AS creative_asset_id,
            CAST(NULL AS STRING) AS creative_url_tags,
            CAST(NULL AS STRING) AS creative_category,


            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_google_dv360__creative") }}

        WHERE 1=1
        {{- dv360_youtube_trueview_exclusion() }}

    ),
{% endif %}

{% if var('include_google_dv360_youtube', false) %}
    google_dv360_youtube AS (

        SELECT

            '1' AS granularity,
            -- Creatives
            video_id AS creative_id,
            video_title AS creative_name,
            video_title AS creative_name_harmonised,
            CAST(NULL AS STRING) AS creative_status,
            CAST(NULL AS STRING) AS creative_type,
            CAST(NULL AS STRING) AS creative_tracking_url_template,
            CAST(NULL AS STRING) AS creative_text_uri,
            CAST(NULL AS STRING) AS creative_format,
            CAST(NULL AS STRING) AS creative_image,
            CAST(NULL AS STRING) AS creative_click_url,
            CAST(NULL AS STRING) AS creative_display_url,
            CAST(NULL AS STRING) AS creative_final_url,
            CAST(NULL AS STRING) AS creative_image_url,
            CAST(NULL AS STRING) AS creative_post_id,
            CAST(NULL AS STRING) AS creative_title_name,
            CAST(NULL AS STRING) AS creative_library_name,
            CAST(NULL AS STRING) AS creative_height,
            CAST(NULL AS STRING) AS creative_width,
            CAST(NULL AS STRING) AS creative_size,
            CAST(NULL AS STRING) AS creative_concept,
            CAST(NULL AS STRING) AS title_part_1,
            CAST(NULL AS STRING) AS title_part_2,
            CAST(NULL AS STRING) AS title_part_3,
            CAST(NULL AS STRING) AS creative_headline,
            CAST(NULL AS STRING) AS creative_label,
            CAST(NULL AS STRING) AS creative_asset_id,
            CAST(NULL AS STRING) AS creative_url_tags,
            CAST(NULL AS STRING) AS creative_category,


            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_google_dv360_youtube__video") }}

    ),
{% endif %}

{% if var('include_google_sa360', false) %}
    google_sa360 AS (

        SELECT

            '1' AS granularity,
            -- Creatives
            creative_id,
            creative_name,
            creative_name_harmonised,
            creative_status,
            creative_type,
            CAST(NULL AS STRING) AS creative_tracking_url_template,
            CAST(NULL AS STRING) AS creative_text_uri,
            CAST(NULL AS STRING) AS creative_format,
            CAST(NULL AS STRING) AS creative_image,
            CAST(NULL AS STRING) AS creative_click_url,
            CAST(NULL AS STRING) AS creative_display_url,
            CAST(NULL AS STRING) AS creative_final_url,
            CAST(NULL AS STRING) AS creative_image_url,
            CAST(NULL AS STRING) AS creative_post_id,
            CAST(NULL AS STRING) AS creative_title_name,
            CAST(NULL AS STRING) AS creative_library_name,
            CAST(NULL AS STRING) AS creative_height,
            CAST(NULL AS STRING) AS creative_width,
            CAST(NULL AS STRING) AS creative_size,
            CAST(NULL AS STRING) AS creative_concept,
            CAST(NULL AS STRING) AS title_part_1,
            CAST(NULL AS STRING) AS title_part_2,
            CAST(NULL AS STRING) AS title_part_3,
            creative_headline,
            creative_label,
            CAST(NULL AS STRING) AS creative_asset_id,
            CAST(NULL AS STRING) AS creative_url_tags,
            CAST(NULL AS STRING) AS creative_category,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_google_sa360__creative") }}
        WHERE
            1 = 1
            {{- sa360_site_exclusions(google_ads_table=google_ads_table, microsoft_ads_table=microsoft_ads_table) }}

    ),
{% endif %}

{% if var('include_criteo', false) %}
    criteo AS (

        SELECT

            '1' AS granularity,
            -- Creatives
            creative_id,
            creative_name,
            creative_name_harmonised,
            CAST(NULL AS STRING) AS creative_status,
            CAST(NULL AS STRING) AS creative_type,
            CAST(NULL AS STRING) AS creative_tracking_url_template,
            CAST(NULL AS STRING) AS creative_text_uri,
            CAST(NULL AS STRING) AS creative_format,
            CAST(NULL AS STRING) AS creative_image,
            CAST(NULL AS STRING) AS creative_click_url,
            CAST(NULL AS STRING) AS creative_display_url,
            CAST(NULL AS STRING) AS creative_final_url,
            CAST(NULL AS STRING) AS creative_image_url,
            CAST(NULL AS STRING) AS creative_post_id,
            CAST(NULL AS STRING) AS creative_title_name,
            CAST(NULL AS STRING) AS creative_library_name,
            CAST(NULL AS STRING) AS creative_height,
            CAST(NULL AS STRING) AS creative_width,
            CAST(NULL AS STRING) AS creative_size,
            CAST(NULL AS STRING) AS creative_concept,
            CAST(NULL AS STRING) AS title_part_1,
            CAST(NULL AS STRING) AS title_part_2,
            CAST(NULL AS STRING) AS title_part_3,
            CAST(NULL AS STRING) AS creative_headline,
            CAST(NULL AS STRING) AS creative_label,
            CAST(NULL AS STRING) AS creative_asset_id,
            CAST(NULL AS STRING) AS creative_url_tags,
            CAST(NULL AS STRING) AS creative_category,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_criteo__creative") }}

    ),
{% endif %}

{% if var('include_xandr', false) %}
    xandr AS (

        SELECT

            '1' AS granularity,
            -- Creatives
            creative_id,
            creative_name,
            creative_name_harmonised,
            CAST(NULL AS STRING) AS creative_status,
            CAST(NULL AS STRING) AS creative_type,
            CAST(NULL AS STRING) AS creative_tracking_url_template,
            CAST(NULL AS STRING) AS creative_text_uri,
            CAST(NULL AS STRING) AS creative_format,
            CAST(NULL AS STRING) AS creative_image,
            CAST(NULL AS STRING) AS creative_click_url,
            CAST(NULL AS STRING) AS creative_display_url,
            CAST(NULL AS STRING) AS creative_final_url,
            CAST(NULL AS STRING) AS creative_image_url,
            CAST(NULL AS STRING) AS creative_post_id,
            CAST(NULL AS STRING) AS creative_title_name,
            CAST(NULL AS STRING) AS creative_library_name,
            CAST(NULL AS STRING) AS creative_height,
            CAST(NULL AS STRING) AS creative_width,
            creative_size,
            CAST(NULL AS STRING) AS creative_concept,
            CAST(NULL AS STRING) AS title_part_1,
            CAST(NULL AS STRING) AS title_part_2,
            CAST(NULL AS STRING) AS title_part_3,
            CAST(NULL AS STRING) AS creative_headline,
            CAST(NULL AS STRING) AS creative_label,
            CAST(NULL AS STRING) AS creative_asset_id,
            CAST(NULL AS STRING) AS creative_url_tags,
            CAST(NULL AS STRING) AS creative_category,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_xandr__creative") }}

    ),
{% endif %}

{% if var('include_line_ads', false) %}
    line_ads AS (

        SELECT

            '1' AS granularity,
            -- Creatives
            creative_id,
            creative_name,
            creative_name_harmonised,
            CAST(NULL AS STRING) AS creative_status,
            CAST(NULL AS STRING) AS creative_type,
            CAST(NULL AS STRING) AS creative_tracking_url_template,
            CAST(NULL AS STRING) AS creative_text_uri,
            CAST(NULL AS STRING) AS creative_format,
            CAST(NULL AS STRING) AS creative_image,
            CAST(NULL AS STRING) AS creative_click_url,
            CAST(NULL AS STRING) AS creative_display_url,
            CAST(NULL AS STRING) AS creative_final_url,
            CAST(NULL AS STRING) AS creative_image_url,
            CAST(NULL AS STRING) AS creative_post_id,
            CAST(NULL AS STRING) AS creative_title_name,
            CAST(NULL AS STRING) AS creative_library_name,
            CAST(NULL AS STRING) AS creative_height,
            CAST(NULL AS STRING) AS creative_width,
            CAST(NULL AS STRING) AS creative_size,
            CAST(NULL AS STRING) AS creative_concept,
            CAST(NULL AS STRING) AS title_part_1,
            CAST(NULL AS STRING) AS title_part_2,
            CAST(NULL AS STRING) AS title_part_3,
            CAST(NULL AS STRING) AS creative_headline,
            CAST(NULL AS STRING) AS creative_label,
            CAST(NULL AS STRING) AS creative_asset_id,
            CAST(NULL AS STRING) AS creative_url_tags,
            CAST(NULL AS STRING) AS creative_category,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_line_ads__creative") }}

    ),
{% endif %}

{% if var('include_ttd', false) %}
    ttd AS (

        SELECT

            '1' AS granularity,
            -- Creatives
            creative_id,
            creative_name,
            creative_name_harmonised,
            CAST(NULL AS STRING) AS creative_status,
            CAST(NULL AS STRING) AS creative_type,
            CAST(NULL AS STRING) AS creative_tracking_url_template,
            CAST(NULL AS STRING) AS creative_text_uri,
            CAST(NULL AS STRING) AS creative_format,
            CAST(NULL AS STRING) AS creative_image,
            CAST(NULL AS STRING) AS creative_click_url,
            CAST(NULL AS STRING) AS creative_display_url,
            CAST(NULL AS STRING) AS creative_final_url,
            CAST(NULL AS STRING) AS creative_image_url,
            CAST(NULL AS STRING) AS creative_post_id,
            CAST(NULL AS STRING) AS creative_title_name,
            CAST(NULL AS STRING) AS creative_library_name,
            CAST(NULL AS STRING) AS creative_height,
            CAST(NULL AS STRING) AS creative_width,
            CAST(NULL AS STRING) AS creative_size,
            CAST(NULL AS STRING) AS creative_concept,
            CAST(NULL AS STRING) AS title_part_1,
            CAST(NULL AS STRING) AS title_part_2,
            CAST(NULL AS STRING) AS title_part_3,
            CAST(NULL AS STRING) AS creative_headline,
            CAST(NULL AS STRING) AS creative_label,
            CAST(NULL AS STRING) AS creative_asset_id,
            CAST(NULL AS STRING) AS creative_url_tags,
            CAST(NULL AS STRING) AS creative_category,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_ttd__creative") }}

    ),
{% endif %}

{% if var('include_flashtalking', false) %}
    flashtalking AS (

        SELECT

            '1' AS granularity,
            -- Creatives
            creative_id,
            creative_name,
            creative_name_harmonised,
            CAST(NULL AS STRING) AS creative_status,
            CAST(NULL AS STRING) AS creative_type,
            CAST(NULL AS STRING) AS creative_tracking_url_template,
            CAST(NULL AS STRING) AS creative_text_uri,
            CAST(NULL AS STRING) AS creative_format,
            CAST(NULL AS STRING) AS creative_image,
            CAST(NULL AS STRING) AS creative_click_url,
            CAST(NULL AS STRING) AS creative_display_url,
            CAST(NULL AS STRING) AS creative_final_url,
            CAST(NULL AS STRING) AS creative_image_url,
            CAST(NULL AS STRING) AS creative_post_id,
            CAST(NULL AS STRING) AS creative_title_name,
            CAST(NULL AS STRING) AS creative_library_name,
            CAST(NULL AS STRING) AS creative_height,
            CAST(NULL AS STRING) AS creative_width,
            CAST(NULL AS STRING) AS creative_size,
            CAST(NULL AS STRING) AS creative_concept,
            CAST(NULL AS STRING) AS title_part_1,
            CAST(NULL AS STRING) AS title_part_2,
            CAST(NULL AS STRING) AS title_part_3,
            CAST(NULL AS STRING) AS creative_headline,
            CAST(NULL AS STRING) AS creative_label,
            CAST(NULL AS STRING) AS creative_asset_id,
            CAST(NULL AS STRING) AS creative_url_tags,
            CAST(NULL AS STRING) AS creative_category,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_flashtalking__creative") }}

    ),
{% endif %}

{% if var('include_twitter_ads', false) %}
    twitter_ads AS (

        SELECT

            '1' AS granularity,
            -- Creatives
            creative_id,
            creative_name,
            creative_name_harmonised,
            CAST(NULL AS STRING) AS creative_status,
            creative_type,
            CAST(NULL AS STRING) AS creative_tracking_url_template,
            CAST(NULL AS STRING) AS creative_text_uri,
            CAST(NULL AS STRING) AS creative_format,
            CAST(NULL AS STRING) AS creative_image,
            CAST(NULL AS STRING) AS creative_click_url,
            CAST(NULL AS STRING) AS creative_display_url,
            CAST(NULL AS STRING) AS creative_final_url,
            CAST(NULL AS STRING) AS creative_image_url,
            CAST(NULL AS STRING) AS creative_post_id,
            CAST(NULL AS STRING) AS creative_title_name,
            CAST(NULL AS STRING) AS creative_library_name,
            CAST(NULL AS STRING) AS creative_height,
            CAST(NULL AS STRING) AS creative_width,
            CAST(NULL AS STRING) AS creative_size,
            CAST(NULL AS STRING) AS creative_concept,
            CAST(NULL AS STRING) AS title_part_1,
            CAST(NULL AS STRING) AS title_part_2,
            CAST(NULL AS STRING) AS title_part_3,
            CAST(NULL AS STRING) AS creative_headline,
            CAST(NULL AS STRING) AS creative_label,
            CAST(NULL AS STRING) AS creative_asset_id,
            CAST(NULL AS STRING) AS creative_url_tags,
            creative_category,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_twitter_ads__creative") }}

    ),
{% endif %}

{% if var('include_teads', false) %}
    teads AS (

        SELECT

            '1' AS granularity,
            -- Creatives
            creative_id,
            creative_name,
            creative_name_harmonised,
            CAST(NULL AS STRING) AS creative_status,
            CAST(NULL AS STRING) AS creative_type,
            CAST(NULL AS STRING) AS creative_tracking_url_template,
            CAST(NULL AS STRING) AS creative_text_uri,
            CAST(NULL AS STRING) AS creative_format,
            CAST(NULL AS STRING) AS creative_image,
            CAST(NULL AS STRING) AS creative_click_url,
            CAST(NULL AS STRING) AS creative_display_url,
            CAST(NULL AS STRING) AS creative_final_url,
            CAST(NULL AS STRING) AS creative_image_url,
            CAST(NULL AS STRING) AS creative_post_id,
            CAST(NULL AS STRING) AS creative_title_name,
            CAST(NULL AS STRING) AS creative_library_name,
            CAST(NULL AS STRING) AS creative_height,
            CAST(NULL AS STRING) AS creative_width,
            CAST(NULL AS STRING) AS creative_size,
            CAST(NULL AS STRING) AS creative_concept,
            CAST(NULL AS STRING) AS title_part_1,
            CAST(NULL AS STRING) AS title_part_2,
            CAST(NULL AS STRING) AS title_part_3,
            CAST(NULL AS STRING) AS creative_headline,
            CAST(NULL AS STRING) AS creative_label,
            CAST(NULL AS STRING) AS creative_asset_id,
            CAST(NULL AS STRING) AS creative_url_tags,
            CAST(NULL AS STRING) AS creative_category,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_teads__creative") }}

    ),
{% endif %}

{% if var('include_reddit', false) %}
    reddit AS (

        SELECT

            '1' AS granularity,
            -- Creatives
            creative_id,
            creative_name,
            creative_name_harmonised,
            CAST(NULL AS STRING) AS creative_status,
            CAST(NULL AS STRING) AS creative_type,
            CAST(NULL AS STRING) AS creative_tracking_url_template,
            CAST(NULL AS STRING) AS creative_text_uri,
            CAST(NULL AS STRING) AS creative_format,
            CAST(NULL AS STRING) AS creative_image,
            creative_click_url,
            CAST(NULL AS STRING) AS creative_display_url,
            CAST(NULL AS STRING) AS creative_final_url,
            CAST(NULL AS STRING) AS creative_image_url,
            creative_post_id,
            CAST(NULL AS STRING) AS creative_title_name,
            CAST(NULL AS STRING) AS creative_library_name,
            CAST(NULL AS STRING) AS creative_height,
            CAST(NULL AS STRING) AS creative_width,
            CAST(NULL AS STRING) AS creative_size,
            CAST(NULL AS STRING) AS creative_concept,
            CAST(NULL AS STRING) AS title_part_1,
            CAST(NULL AS STRING) AS title_part_2,
            CAST(NULL AS STRING) AS title_part_3,
            CAST(NULL AS STRING) AS creative_headline,
            CAST(NULL AS STRING) AS creative_label,
            CAST(NULL AS STRING) AS creative_asset_id,
            CAST(NULL AS STRING) AS creative_url_tags,
            CAST(NULL AS STRING) AS creative_category,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_reddit__creative") }}

    ),
{% endif %}

{% if var('include_gemius', false) %}
    gemius AS (

        SELECT

            '1' AS granularity,
            -- Creatives
            creative_id,
            creative_name,
            creative_name_harmonised,
            CAST(NULL AS STRING) AS creative_status,
            CAST(NULL AS STRING) AS creative_type,
            CAST(NULL AS STRING) AS creative_tracking_url_template,
            CAST(NULL AS STRING) AS creative_text_uri,
            CAST(NULL AS STRING) AS creative_format,
            CAST(NULL AS STRING) AS creative_image,
            CAST(NULL AS STRING) AS creative_click_url,
            CAST(NULL AS STRING) AS creative_display_url,
            CAST(NULL AS STRING) AS creative_final_url,
            CAST(NULL AS STRING) AS creative_image_url,
            CAST(NULL AS STRING) AS creative_post_id,
            CAST(NULL AS STRING) AS creative_title_name,
            CAST(NULL AS STRING) AS creative_library_name,
            CAST(NULL AS STRING) AS creative_height,
            CAST(NULL AS STRING) AS creative_width,
            CAST(NULL AS STRING) AS creative_size,
            CAST(NULL AS STRING) AS creative_concept,
            CAST(NULL AS STRING) AS title_part_1,
            CAST(NULL AS STRING) AS title_part_2,
            CAST(NULL AS STRING) AS title_part_3,
            CAST(NULL AS STRING) AS creative_headline,
            CAST(NULL AS STRING) AS creative_label,
            CAST(NULL AS STRING) AS creative_asset_id,
            CAST(NULL AS STRING) AS creative_url_tags,
            CAST(NULL AS STRING) AS creative_category,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_gemius__creative") }}

    ),
{% endif %}

{% if var('include_site_serve', false) %}
    site_serve AS (

        SELECT

            '2' AS granularity,
            -- Creatives
            creative_id,
            creative_name,
            creative_name AS creative_name_harmonised,
            CAST(NULL AS STRING) AS creative_status,
            CAST(NULL AS STRING) AS creative_type,
            CAST(NULL AS STRING) AS creative_tracking_url_template,
            CAST(NULL AS STRING) AS creative_text_uri,
            CAST(NULL AS STRING) AS creative_format,
            CAST(NULL AS STRING) AS creative_image,
            CAST(NULL AS STRING) AS creative_click_url,
            CAST(NULL AS STRING) AS creative_display_url,
            CAST(NULL AS STRING) AS creative_final_url,
            CAST(NULL AS STRING) AS creative_image_url,
            CAST(NULL AS STRING) AS creative_post_id,
            CAST(NULL AS STRING) AS creative_title_name,
            CAST(NULL AS STRING) AS creative_library_name,
            CAST(NULL AS STRING) AS creative_height,
            CAST(NULL AS STRING) AS creative_width,
            CAST(NULL AS STRING) AS creative_size,
            CAST(NULL AS STRING) AS creative_concept,
            CAST(NULL AS STRING) AS title_part_1,
            CAST(NULL AS STRING) AS title_part_2,
            CAST(NULL AS STRING) AS title_part_3,
            CAST(NULL AS STRING) AS creative_headline,
            CAST(NULL AS STRING) AS creative_label,
            CAST(NULL AS STRING) AS creative_asset_id,
            CAST(NULL AS STRING) AS creative_url_tags,
            CAST(NULL AS STRING) AS creative_category,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_site_serve__creative") }}

    ),
{% endif %}

unioned AS (

    {{ union_ctes(ctes = enabled_packages) }}

),

default_record AS (
    SELECT
        granularity,
        creative_id,
        creative_name,
        creative_name_harmonised,
        creative_status,
        creative_type,
        creative_tracking_url_template,
        creative_text_uri,
        creative_format,
        creative_image,
        creative_click_url,
        creative_display_url,
        creative_final_url,
        creative_image_url,
        creative_post_id,
        creative_title_name,
        creative_library_name,
        creative_height,
        creative_width,
        creative_size,
        creative_concept,
        title_part_1,
        title_part_2,
        title_part_3,
        creative_headline,
        creative_label,
        creative_asset_id,
        creative_url_tags,
        creative_category,
        insertion_timestamp
    FROM unioned
    UNION ALL
    SELECT
        'N/A' AS granularity,
        'N/A' AS creative_id,
        'N/A' AS creative_name,
        'N/A' AS creative_name_harmonised,
        'N/A' AS creative_status,
        'N/A' AS creative_type,
        'N/A' AS creative_tracking_url_template,
        'N/A' AS creative_text_uri,
        'N/A' AS creative_format,
        'N/A' AS creative_image,
        'N/A' AS creative_click_url,
        'N/A' AS creative_display_url,
        'N/A' AS creative_final_url,
        'N/A' AS creative_image_url,
        'N/A' AS creative_post_id,
        'N/A' AS creative_title_name,
        'N/A' AS creative_library_name,
        'N/A' AS creative_height,
        'N/A' AS creative_width,
        'N/A' AS creative_size,
        'N/A' AS creative_concept,
        'N/A' AS title_part_1,
        'N/A' AS title_part_2,
        'N/A' AS title_part_3,
        'N/A' AS creative_headline,
        'N/A' AS creative_label,
        'N/A' AS creative_asset_id,
        'N/A' AS creative_url_tags,
        'N/A' AS creative_category,
        CURRENT_TIMESTAMP() AS insertion_timestamp
),

dedup AS (
    SELECT
        * EXCEPT (insertion_timestamp),
        ROW_NUMBER() OVER (
            PARTITION BY creative_id
            ORDER BY granularity ASC, insertion_timestamp DESC   -- Prioritise all platforms over SSI.
        ) AS row_num
    FROM default_record
    QUALIFY row_num = 1
)

SELECT
    * EXCEPT (row_num, granularity),
    CURRENT_TIMESTAMP() AS insertion_timestamp
FROM dedup
WHERE creative_id IS NOT NULL
