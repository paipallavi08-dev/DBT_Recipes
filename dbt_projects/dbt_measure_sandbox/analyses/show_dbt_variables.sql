
{# Displays all dbt variables and their resolved values for this project (ensure new variables are added to the output). #}

/*
=== GENERAL VARIABLES ===
subunit: {{ var("subunit") }}

=== DATE VARIABLES ===
start_date: {{ var("start_date") }}
end_date: {{ var("end_date") }}

=== CONFIGURATION VARIABLES ===
base_currency: {{ var("base_currency") }}
include_default_cm360_site_exclusion: {{ var("include_default_cm360_site_exclusion") }}

=== FEATURE FLAGS ===
include_taxonomy: {{ var("include_taxonomy") }}
include_data_mapping_data_hygiene: {{ var("include_data_mapping_data_hygiene") }}
include_data_mapping_report_friendly_names: {{ var("include_data_mapping_report_friendly_names") }}
include_data_classification_data_grouping: {{ var("include_data_classification_data_grouping") }}
include_exchange_rate: {{ var("include_exchange_rate") }}

=== PLATFORM INCLUSION FLAGS ===
include_adform: {{ var("include_adform") }}
include_adglow: {{ var("include_adglow") }}
include_adjust: {{ var("include_adjust") }}
include_amazon_dsp: {{ var("include_amazon_dsp") }}
include_apple_search_ads: {{ var("include_apple_search_ads") }}
include_criteo: {{ var("include_criteo") }}
include_double_verify: {{ var("include_double_verify") }}
include_facebook_ads: {{ var("include_facebook_ads") }}
include_flashtalking: {{ var("include_flashtalking") }}
include_google_ads: {{ var("include_google_ads") }}
include_google_ads_youtube: {{ var("include_google_ads_youtube") }}
include_google_analytics_4: {{ var("include_google_analytics_4") }}
include_google_cm360: {{ var("include_google_cm360") }}
include_google_dv360: {{ var("include_google_dv360") }}
include_google_dv360_youtube: {{ var("include_google_dv360_youtube") }}
include_google_sa360: {{ var("include_google_sa360") }}
include_ias: {{ var("include_ias") }}
include_line_ads: {{ var("include_line_ads") }}
include_linkedin: {{ var("include_linkedin") }}
include_microsoft_ads: {{ var("include_microsoft_ads") }}
include_pinterest: {{ var("include_pinterest") }}
include_reddit: {{ var("include_reddit") }}
include_snapchat: {{ var("include_snapchat") }}
include_teads: {{ var("include_teads") }}
include_tiktok: {{ var("include_tiktok") }}
include_twitter_ads: {{ var("include_twitter_ads") }}
include_ttd: {{ var("include_ttd") }}
include_xandr: {{ var("include_xandr") }}

=== PLATFORM SNAPCHAT CONFIGURATION ===
platform_snapchat.advertiser_lookup_dimension: {{ var("platform_snapchat").advertiser_lookup_dimension }}
platform_snapchat.advertiser_lookup_source_column: {{ var("platform_snapchat").advertiser_lookup_source_column }}

====== BUDGET-CSS FLAGS ======

=== CSS PROVIDER FLAGS ===
include_planning_spreadsheet: {{ var("include_planning_spreadsheet") }}
include_xaxis: {{ var("include_xaxis") }}
include_olive: {{ var("include_olive") }}
include_prisma: {{ var("include_prisma") }}
include_spain: {{ var("include_spain") }}
include_lumina: {{ var("include_lumina") }}
include_halo: {{ var("include_halo") }}
include_media_plan: {{ var("include_media_plan") }}

=== CSS MAPPING CONFIGURATIONS ===
css_mapping.adform.enabled: {{ var("css_mapping").adform.enabled }}
css_mapping.amazon_dsp.enabled: {{ var("css_mapping").amazon_dsp.enabled }}
css_mapping.google_cm360.enabled: {{ var("css_mapping").google_cm360.enabled }}
css_mapping.google_dv360.enabled: {{ var("css_mapping").google_dv360.enabled }}
css_mapping.google_ads.enabled: {{ var("css_mapping").google_ads.enabled }}
css_mapping.google_sa360.enabled: {{ var("css_mapping").google_sa360.enabled }}
css_mapping.facebook.enabled: {{ var("css_mapping").facebook.enabled }}
css_mapping.linkedin.enabled: {{ var("css_mapping").linkedin.enabled }}
css_mapping.pinterest.enabled: {{ var("css_mapping").pinterest.enabled }}
css_mapping.reddit.enabled: {{ var("css_mapping").reddit.enabled }}
css_mapping.snapchat.enabled: {{ var("css_mapping").snapchat.enabled }}
css_mapping.tiktok.enabled: {{ var("css_mapping").tiktok.enabled }}
css_mapping.ttd.enabled: {{ var("css_mapping").ttd.enabled }}
css_mapping.twitter.enabled: {{ var("css_mapping").twitter.enabled }}
css_mapping.xandr.enabled: {{ var("css_mapping").xandr.enabled }}
css_mapping.amendments.enabled: {{ var("css_mapping").amendments.enabled }}

=== CALCULATED SPEND CONFIGURATION ===
calculated_spend.enabled: {{ var("calculated_spend").enabled }}
calculated_spend.process_unreconciled_plans_only: {{ var("calculated_spend").process_unreconciled_plans_only }}
calculated_spend.source_model: {{ var("calculated_spend").source_model }}

=== CENTRALIZED LOCATION ===
centralized_location.olive: {{ var("centralized_location").olive }}
centralized_location.prisma: {{ var("centralized_location").prisma }}

*/
