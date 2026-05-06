{% docs taxonomy_rule_id %}

An identifier assigned to each taxonomy rule record.
This key is generated based on the combination of;
rule_platform, rule_entity_field, rule_entity_id, rule_activity_type, rule_pattern, rule_start_date, and rule_end_date

{% enddocs %}

{% docs taxonomy_rule_platform %}

The platform for which the taxonomy rule applies (e.g., meta_ads, google_ads)

{% enddocs %}

{% docs taxonomy_rule_entity_field %}

The entity field that the taxonomy rule targets (e.g., advertiser_name, campaign_name, media_buy_name, creative_name)

{% enddocs %}

{% docs taxonomy_rule_entity_id %}

The specific entity ID that the rule applies to, or NULL for general rules

{% enddocs %}

{% docs taxonomy_rule_activity_type %}

The activity type that the rule applies to, or NULL for general rules

{% enddocs %}

{% docs taxonomy_rule_pattern %}

The original pattern string that gets split by the delimiter

{% enddocs %}

{% docs taxonomy_rule_start_date %}

The start date when the taxonomy rule becomes effective

{% enddocs %}

{% docs taxonomy_rule_end_date %}

The end date when the taxonomy rule expires, or NULL if no end date

{% enddocs %}

{% docs taxonomy_rule_delimiter %}

The delimiter character used to split the rule pattern into segments

{% enddocs %}

{% docs taxonomy_rule_pattern_validation_status %}

The validation status of the taxonomy rule pattern (VALID, NULL_RULE, NULL_DELIMITER, NULL_PLATFORM, NULL_FIELD, NULL_START_DATE, NULL_END_DATE, EMPTY_RULE, EMPTY_DELIMITER, INVALID_DATE_RANGE)

{% enddocs %}

{% docs taxonomy_rule_taxonomy_label %}

The individual taxonomy label extracted from the split pattern

{% enddocs %}

{% docs taxonomy_rule_position %}

The position of the taxonomy label within the split pattern (1-based index)

{% enddocs %}

{% docs taxonomy_rule_priority %}

The priority level for rule matching: 1=EXACT_MATCH, 2=ACTIVITY_DEFAULT, 3=GENERAL_DEFAULT, 9=FALLBACK

{% enddocs %}

{% docs taxonomy_insertion_timestamp %}

The timestamp when the record was inserted into the system

{% enddocs %}

{% docs taxonomy_table_suffix %}

The table_suffix of the source table.

{% enddocs %}

{% docs taxonomy_logical_field_name %}

The entity field that the taxonomy rule targets (e.g., advertiser_name, campaign_name, media_buy_name, creative_name) taken from a seed table.

{% enddocs %}
