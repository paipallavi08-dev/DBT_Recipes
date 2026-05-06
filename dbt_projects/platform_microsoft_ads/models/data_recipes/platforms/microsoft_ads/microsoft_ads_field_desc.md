/* Microsoft ads */

{% docs microsoft_event_date %}

The time period of each report row. You may not include this column if the Aggregation element of the request object is set to Summary. For more information; see Time Period Column.

{% enddocs %}

{% docs microsoft_advertiser_id %}

The Bing Ads assigned identifier of an account.

{% enddocs %}

{% docs microsoft_advertiser_name %}

The account name.

{% enddocs %}

{% docs microsoft_advertiser_name_harmonised %}

Harmonised advertiser name for consistent reporting across platforms.

{% enddocs %}

{% docs microsoft_account_number %}

The Bing Ads assigned number of an account.

{% enddocs %}

{% docs microsoft_advertiser_status %}

The account status.

{% enddocs %}

{% docs microsoft_campaign_id %}

The Bing Ads assigned identifier of a campaign.

{% enddocs %}

{% docs microsoft_campaign_name %}

The campaign name.

{% enddocs %}

{% docs microsoft_campaign_name_harmonised %}

Harmonised campaign name for consistent reporting across platforms.

{% enddocs %}

{% docs microsoft_campaign_type %}

The campaign type.

{% enddocs %}

{% docs microsoft_campaign_category %}

The account name.

{% enddocs %}

{% docs microsoft_campaign_goal_type %}



{% enddocs %}

{% docs microsoft_media_buy_id %}

The Bing Ads assigned identifier of an ad group.

{% enddocs %}

{% docs microsoft_media_buy_name %}

The ad group name.

{% enddocs %}

{% docs microsoft_media_buy_name_harmonised %}

Harmonised media buy name for consistent reporting across platforms.

{% enddocs %}

{% docs microsoft_media_buy_status %}

The ad group status.

{% enddocs %}

{% docs microsoft_ad_group_id %}

The Bing Ads assigned identifier of an ad group.

{% enddocs %}

{% docs microsoft_ad_group_name %}

The ad group name.

{% enddocs %}

{% docs microsoft_creative_id %}

The Bing Ads assigned identifier of an ad.

{% enddocs %}

{% docs microsoft_creative_name %}

The ad title.

{% enddocs %}

{% docs microsoft_creative_name_harmonised %}

Harmonised creative name for consistent reporting across platforms.

{% enddocs %}

{% docs microsoft_creative_type %}

The ad type.

{% enddocs %}

{% docs microsoft_creative_format %}

The ad format

{% enddocs %}

{% docs microsoft_conversion_id %}

A unique identifier for conversions, generated using a hash of the conversion_name.

{% enddocs %}

{% docs microsoft_conversion_name %}

Goal

{% enddocs %}

{% docs microsoft_conversion_name_harmonised %}

Harmonised conversion name for consistent reporting across platforms.

{% enddocs %}

{% docs microsoft_currency %}

The account currency type.

{% enddocs %}

{% docs microsoft_device_id %}

An ID generated based on the 'devicetype' column from the source.

{% enddocs %}

{% docs microsoft_device_category %}

The device name attribute of a device OS target bid. The type of device which showed ads. The possible values include Computer; Smartphone; Tablet; and Unknown.

{% enddocs %}

{% docs microsoft_device_category_harmonised %}

Harmonised device category for consistent reporting across platforms.

{% enddocs %}

{% docs microsoft_gender_id %}

A unique identifier for gender demographic, generated using a hash of the gender value.

{% enddocs %}

{% docs microsoft_gender %}

The gender demographic segment. Possible values include Male, Female, and Unknown.

{% enddocs %}

{% docs microsoft_age_group_id %}

A unique identifier for age group demographic, generated using a hash of the age group value.

{% enddocs %}

{% docs microsoft_age_group %}

The age group demographic segment. Possible values include ranges such as 18-24, 25-34, 35-44, 45-54, 55-64, 65+, and Unknown.

{% enddocs %}

{% docs microsoft_platform_attributes_id %}

A unique identifier combining multiple platform-specific attributes (e.g., age group and gender) into a single surrogate key for demographic analysis.

{% enddocs %}

{% docs microsoft_site_name %}

The site name

{% enddocs %}

{% docs microsoft_site_name_search %}

The site name

{% enddocs %}

{% docs microsoft_position %}

The average position of the ad on a webpage.

{% enddocs %}

{% docs microsoft_vendor_id %}

Vendor ID

{% enddocs %}

{% docs microsoft_impressions %}

The number of times an ad has been displayed on search results pages. Without impressions there are no clicks or conversions.

{% enddocs %}

{% docs microsoft_clicks %}

Clicks are what you pay for. Clicks typically include a customer clicking an ad on a search results page or on a website on the search network. Clicks can also come from other sources (for example; spiders; robots; and test servers). For more information; see Bing Ads click measurement: description of methodology.

{% enddocs %}

{% docs microsoft_costs %}

The cost per click (CPC) summed for each click.

{% enddocs %}

{% docs microsoft_search_impr_share %}

Search Impression Share

{% enddocs %}

{% docs microsoft_conversions %}

The number of conversions. A conversion is the completion of an action by a customer after viewing your ad. The action could be purchasing your product; registering for your webinar; joining an organization; or whatever you consider your goal and best measure of the ad's success.

{% enddocs %}

{% docs microsoft_conversions_total %}

All Conversions

{% enddocs %}

{% docs microsoft_post_click_conversions %}

Post Click Conversions

{% enddocs %}

{% docs microsoft_revenue %}

The revenue optionally reported by the advertiser as a result of conversions. Corresponds to the optional revenue parameter of a Bing Ads campaign analytics tracking script.

{% enddocs %}

{% docs microsoft_revenue_total %}

All revenue

{% enddocs %}

{% docs microsoft_post_click_revenue %}

Post Click revenue

{% enddocs %}

{% docs microsoft_keyword_id %}

Keyword ID

{% enddocs %}

{% docs microsoft_keyword_name %}

Keyword Name

{% enddocs %}

{% docs microsoft_keyword_match_type %}

Key word match type

{% enddocs %}

{% docs microsoft_keyword_status %}

Keyword status

{% enddocs %}

{% docs microsoft_delivered_match_type %}

The match type used to deliver an ad. This can be different from the BidMatchType column; for example if you bid on a broad match and the search term was an exact match. For more information; see Budget and Bid Strategies. The possible values are Broad; Exact; Phrase; and Unknown.

{% enddocs %}

{% docs microsoft_insertion_timestamp %}

The timestamp at record insertion.

{% enddocs %}

{% docs microsoft_title_part_1 %}

The title part 1 attribute of an ad.

{% enddocs %}

{% docs microsoft_title_part_2 %}

The title part 2 attribute of an ad.

{% enddocs %}

{% docs microsoft_title_part_3 %}

The title part 3 attribute of an ad.

{% enddocs %}

{% docs microsoft_creative_headline %}

The headline of an ad.

{% enddocs %}

{% docs microsoft_creative_label %}

A label applied to a specific ad within an ad group.

{% enddocs %}

{% docs microsoft_exchange_id %}

The ID of the exchange where through which the ad is served.

{% enddocs %}

{% docs microsoft_exchange_name %}

The name of the exchange where through which the ad is served.

{% enddocs %}

{% docs microsoft_table_suffix %}

The table_suffix of the source table.

{% enddocs %}

{% docs microsoft_entity_hierarchy_id %}

A unique identifier generated for each entity hierarchy record.
This key is generated based on the combination of;
advertiser_id, campaign_id, media_buy_id, and creative_id

{% enddocs %}


{% docs microsoft_rule_id %}

The unique identifier of the taxonomy rule that was applied

{% enddocs %}

{% docs microsoft_rule_split_id %}

The unique identifier of the taxonomy rule split by the delimiter 

{% enddocs %}

{% docs microsoft_rule_entity_field %}

The entity field (advertiser_name, campaign_name, media_buy_name, or creative_name) that the taxonomy rule was applied to

{% enddocs %}

{% docs microsoft_rule_taxonomy_label %}

The taxonomy label assigned based on the applied rule

{% enddocs %}

{% docs microsoft_entity_value_segment %}

The entity value of the specific segment that matches the taxonomy rule position

{% enddocs %}
