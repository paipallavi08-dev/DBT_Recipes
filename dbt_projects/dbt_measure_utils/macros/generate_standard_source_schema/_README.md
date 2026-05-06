# Generate Standard Source Schemas

This macros provides the creation of source tables using the metadata provided in your `.yml` file source definitions.
This is intended for manual once-off running, to "seed" the source tables with the expected metadata.

## Usage

```bash
dbt run-operation stage_sources \
--args "{select: ['raw_tiktok','raw_snapchat'], select_tag: ['cp-standard'], exclude: ['raw_tiktok.raw_tiktok-ads_age-and-gender_ross_test'], exclude_tag: []}" \
--profile validation_data \
--target sandbox \
--vars '{
"subunit": "validation_data",
"adverity_auth": "seed",
"ext_full_refresh": true
}'

```

## Selection Parameters

### Source Name Selection
```bash
# Single source
dbt run-operation stage_sources --args "{select: ['raw_google_ads'], select_tag: [], exclude: [], exclude_tag: []}"

# Multiple sources
dbt run-operation stage_sources --args "{select: ['raw_google_ads', 'raw_facebook_ads'], select_tag: [], exclude: [], exclude_tag: []}"
```

### Tag Selection
```bash
# Single tag
dbt run-operation stage_sources --args "{select: [], select_tag: ['cp-standard'], exclude: [], exclude_tag: []}"

# Multiple tags (OR logic)
dbt run-operation stage_sources --args "{select: [], select_tag: ['cp-standard', 'other'], exclude: [], exclude_tag: []}"
```

### Combined Selection (Cartesian Product)
When both `select` and `select_tag` are provided, sources match if they satisfy ANY combination of (tag AND source):

```bash
# (cp-standard AND raw_tiktok) OR (cp-standard AND raw_snapchat)
dbt run-operation stage_sources --args "{select: ['raw_tiktok', 'raw_snapchat'], select_tag: ['cp-standard'], exclude: [], exclude_tag: []}"
```

### Exclusion
Sources can be excluded by name (`exclude`) or tag (`exclude_tag`). Exclusions take precedence over selections:

```bash
# Exclude by name
dbt run-operation stage_sources --args "{select: [], select_tag: [], exclude: ['raw_google_ads'], exclude_tag: []}"

# Exclude by tag
dbt run-operation stage_sources --args "{select: [], select_tag: [], exclude: [], exclude_tag: ['other']}"

# Combined exclusion
dbt run-operation stage_sources --args "{select: [], select_tag: ['cp-standard'], exclude: ['raw_google_ads'], exclude_tag: ['other']}"
```

## Table Suffix

Source definitions use `var('adverity_auth')` for table naming:

```yml
# source.yml
- name: raw_platform_ad_{{ var('adverity_auth') }}
- name: raw_platform_keyword_{{ var('adverity_auth') }}
```

```bash
dbt run-operation stage_sources --vars '{"adverity_auth": "adverity_auth_one"}'
```

Results in: `raw_platform_ad_adverity_auth_one`, `raw_platform_keyword_adverity_auth_one`

## Refresh Modes

```bash
# Standard: create if missing, skip if existing
dbt run-operation stage_sources --vars '{"ext_full_refresh": false}'

# Full refresh: create if missing, replace if existing
dbt run-operation stage_sources --vars '{"ext_full_refresh": true}'
```

## Prerequisites

- Source metadata defined in `.yml` files
- Database/project and schema/dataset already created
