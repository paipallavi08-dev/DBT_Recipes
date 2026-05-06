
{% docs google_ads_exchange_id %}

A unique identifier for exchange_name, generated using a hash of the network.

{% enddocs %}

{% docs google_ads_exchange_name %}

The Google Ad network type used across the account.

{% enddocs %}

{% docs google_ads_device_id %}

An ID generated based on the 'device' column from the source.

{% enddocs %}

{% docs google_ads_device_category %}

Account ad performance per unique device where the ads were served.

{% enddocs %}

{% docs google_ads_device_category_harmonised %}

Harmonised device category for consistent reporting across platforms.

{% enddocs %}

{% docs google_ads_creative_headline %}

Headlines, along with descriptions and other ad components, are treated as assets that can be reused across multiple ads.

{% enddocs %}

{% docs google_ads_advertiser_id %}

The ID of the Customer.

{% enddocs %}

{% docs google_ads_advertiser_name %}

The name of the Customer.

{% enddocs %}

{% docs google_ads_advertiser_name_harmonised %}

Harmonised advertiser name for consistent reporting across platforms.

{% enddocs %}

{% docs google_ads_campaign_id %}

The ID of the Campaign.

{% enddocs %}

{% docs google_ads_campaign_name %}

The name of the Campaign.

{% enddocs %}

{% docs google_ads_campaign_name_harmonised %}

Harmonised campaign name for consistent reporting across platforms.

{% enddocs %}

{% docs google_ads_campaign_status %}

The status of the Campaign.

{% enddocs %}

{% docs google_ads_campaign_start_date %}

The start date of the Campaign.

{% enddocs %}

{% docs google_ads_campaign_end_date %}

The end date of the Campaign.

{% enddocs %}

{% docs google_ads_campaign_type %}

The type of the Campaign.

{% enddocs %}

{% docs google_ads_campaign_budget %}

The budget of the Campaign.

{% enddocs %}

{% docs google_ads_media_buy_id %}

The ID of the Media Buy.

{% enddocs %}

{% docs google_ads_media_buy_name %}

The name of the Media Buy.

{% enddocs %}

{% docs google_ads_media_buy_name_harmonised %}

Harmonised media buy name for consistent reporting across platforms.

{% enddocs %}

{% docs google_ads_media_buy_type %}

The type of the Media Buy.

{% enddocs %}

{% docs google_ads_creative_id %}

The ID of the Creative.

{% enddocs %}

{% docs google_ads_creative_name %}

The name of the Creative.

{% enddocs %}

{% docs google_ads_creative_name_harmonised %}

Harmonised creative name for consistent reporting across platforms.

{% enddocs %}

{% docs google_ads_creative_status %}

The status of the Creative.

{% enddocs %}

{% docs google_ads_creative_type %}

The type of the Creative.

{% enddocs %}

{% docs google_ads_creative_display_url %}

The display URL of the impressions.

{% enddocs %}

{% docs google_ads_creative_final_url %}

The final URL of the impressions.

{% enddocs %}

{% docs google_ads_creative_title_name %}

The description of the Creative.

{% enddocs %}

{% docs google_ads_table_suffix %}

The table_suffix of the source table.

{% enddocs %}

{% docs google_ads_insertion_timestamp %}

The timestamp at record insertion.

{% enddocs %}

{% docs google_ads_event_date %}

The date being reported on.

{% enddocs %}

{% docs google_ads_currency %}

The currency of the Advertiser account.

{% enddocs %}

{% docs google_ads_costs %}

The sum of your cost-per-click (CPC) and cost-per-thousand impressions (CPM) costs during this period.

{% enddocs %}

{% docs google_ads_clicks %}

The number of clicks.

{% enddocs %}

{% docs google_ads_impressions %}

Count of how often your ad has appeared on a search results page or website on the Google Network.

{% enddocs %}

{% docs google_ads_impressions_viewable %}

Count of how often your ad impression is considered viewable by Google's Active View technology, meaning it was at least 50% on screen for a minimum duration.

{% enddocs %}

{% docs google_ads_interactions %}

The number of interactions. An interaction is the main user action associated with an ad format-clicks for text and shopping ads, views for video ads, and so on.

{% enddocs %}

{% docs google_ads_gmail_clicks_to_website %}

Clicks on ads from Gmail.

{% enddocs %}

{% docs google_ads_gmail_forwards %}



{% enddocs %}

{% docs google_ads_gmail_saves %}



{% enddocs %}

{% docs google_ads_conversions %}

The number of conversions. This only includes conversion actions which include_in_conversions_metric attribute is set to true. 

{% enddocs %}

{% docs google_ads_post_impression_conversions %}

The total number of view-through conversions. These happen when a impression leads to a conversion on your site without interacting with (e.g. clicking on) another ad.

{% enddocs %}

{% docs google_ads_conversion_id %}

A unique identifier for conversions, generated using a hash of the conversion_name.
Defaults to a hashed empty string if the conversion_name is missing.

{% enddocs %}

{% docs google_ads_conversion_name %}

The name of the conversion action.

{% enddocs %}

{% docs google_ads_conversion_name_harmonised %}

Harmonised conversion name for consistent reporting across platforms.

{% enddocs %}

{% docs google_ads_conversion_category %}

The category of conversions reported for this conversion action.

{% enddocs %}

{% docs google_ads_revenue %}

Revenue is the total amount you made from orders attributed to your ads. This metric is only available if you report conversions with cart data.

{% enddocs %}

{% docs google_ads_conversions_value %}

The value of conversions.

{% enddocs %}

{% docs google_ads_all_conversions %}

The total number of conversions. This includes all conversions regardless of the value of include_in_conversions_metric.

{% enddocs %}

{% docs google_ads_all_conversions_value %}

The value of all conversions.

{% enddocs %}

{% docs google_ads_cross_device_conversions %}

Conversions from when a customer clicks on a Google Ads ad on one device, then converts on a different device or browser.

{% enddocs %}

{% docs google_ads_keyword_id %}

The ID of the criterion.

{% enddocs %}

{% docs google_ads_keyword_name %}

The name of the criterion. 

{% enddocs %}

{% docs google_ads_keyword_status %}

The status of the criterion.

{% enddocs %}

{% docs google_ads_keyword_type %}

The type of the criterion.

{% enddocs %}

{% docs google_ads_keyword_quality_score %}

The performance of the ad compared to other advertisers.

{% enddocs %}

{% docs google_ads_keyword_match_type %}

The match type of the keyword.

{% enddocs %}

{% docs google_ads_landing_page_experience %}

The quality score of the landing page.

{% enddocs %}

{% docs google_ads_search_impression_share %}

The impressions you've received on the Search Network divided by the estimated number of impressions you were eligible to receive. 

{% enddocs %}

{% docs google_ads_search_lost_impression_share_rank %}

The estimated percentage of impressions on the Search Network that your ads didn't receive due to poor Ad Rank. 

{% enddocs %}

{% docs google_ads_search_lost_impression_share_budget %}



{% enddocs %}

{% docs google_ads_search_lost_absolute_top_impression_share_budget %}

The number estimating how often your ad wasn't the very first ad among the top ads in the search results due to a low budget.

{% enddocs %}

{% docs google_ads_search_lost_top_impression_share_budget %}

The estimated percent of times that your ad was eligible to show on the Search Network but didn't because your budget was too low.

{% enddocs %}

{% docs google_ads_total_impression %}

The value of impressions divided by search_impression_share.

{% enddocs %}

{% docs google_ads_total_impression_lost_by_rank %}

The value of total_impression multiplied by search_lost_impression_share_rank.

{% enddocs %}

{% docs google_ads_total_impression_lost_by_budget %}

The value of total_impression multiplied by search_lost_top_impression_share_budget.

{% enddocs %}

{% docs google_ads_advertiser_budget_id %}

Account Budget ID

{% enddocs %}

{% docs google_ads_advertiser_budget_name %}

Account Budget name

{% enddocs %}

{% docs google_ads_advertiser_budget_proposed_start_date_time %}

Account Budget proposed start date time

{% enddocs %}

{% docs google_ads_advertiser_budget_proposed_end_date_time %}

Account Budget proposed end date time

{% enddocs %}

{% docs google_ads_advertiser_budget_proposed_end_time_type %}

Account Budget proposed end time type

{% enddocs %}

{% docs google_ads_advertiser_budget %}

Account Budget proposed spending limit

{% enddocs %}

{% docs google_ads_advertiser_budget_approved_start_date_time %}

Account Budget approved start date time

{% enddocs %}

{% docs google_ads_advertiser_budget_approved_end_date_time %}

Account Budget approved end date time

{% enddocs %}

{% docs google_ads_advertiser_budget_approved_end_time_type %}

Account Budget approved end time type

{% enddocs %}

{% docs google_ads_advertiser_budget_approved_spending_limit %}

Account Budget approved spending limit

{% enddocs %}

{% docs google_ads_content_impression_share %}



{% enddocs %}

{% docs google_ads_content_lost_impression_share_rank %}



{% enddocs %}

{% docs google_ads_content_lost_impression_share_budget %}



{% enddocs %}

{% docs google_ads_video_views %}



{% enddocs %}

{% docs google_ads_campaign_goal_type %}



{% enddocs %}

{% docs google_ads_creative_height %}

The height of the Creative.

{% enddocs %}

{% docs google_ads_creative_width %}

The width of the Creative.

{% enddocs %}

{% docs google_ads_creative_size %}

The width and height of the Creative.

{% enddocs %}

{% docs google_ads_creative_label %}

A label applied to a specific ad within an ad group.

{% enddocs %}

{% docs google_ads_creative_tracking_url_template %}

Defines a custom URL used to track ad clicks with dynamic parameters before redirecting to the final landing page.

{% enddocs %}

{% docs google_ads_campaign_criterion_id %}

A unique identifier for the specific campaign criterion.

{% enddocs %}

{% docs google_ads_campaign_criterion_is_negative %}

A boolean flag (TRUE or FALSE) indicating whether the criterion is negative (i.e., an exclusion).

{% enddocs %}

{% docs google_ads_campaign_criterion_country_code %}

Country code associated with the campaign criterion.

{% enddocs %}

{% docs google_ads_campaign_criterion_type %}

The type of criterion being applied.

{% enddocs %}

{% docs google_ads_mcc_id %}

The Customer ID of a Manager Account (also known as an MCC – My Client Center).

{% enddocs %}

{% docs google_ads_can_manage_clients %}

A boolean flag indicating whether the account has the ability to manage other accounts.

{% enddocs %}

{% docs google_ads_time_zone %}

Time zone.

{% enddocs %}

{% docs google_ads_entity_hierarchy_id %}

A unique identifier generated for each entity hierarchy record.
This key is generated based on the combination of;
advertiser_id, campaign_id, media_buy_id, and creative_id

{% enddocs %}

{% docs google_ads_client %}

The client name.

{% enddocs %}

{% docs google_ads_olive_placement_id %}

The ID of the Olive Placement extracted from the Google Ads AD Name.

{% enddocs %}

{% docs google_ads_dcm_placement_id %}

The ID of the Campaign Manager Placement extracted from the Google Ads Ad tracking URL template.

{% enddocs %}

{% docs google_ads_rule_id %}

The unique identifier of the taxonomy rule that was applied

{% enddocs %}

{% docs google_ads_rule_split_id %}

The unique identifier of the taxonomy rule split by the delimiter 

{% enddocs %}

{% docs google_ads_rule_entity_field %}

The entity field (advertiser_name, campaign_name, media_buy_name, or creative_name) that the taxonomy rule was applied to

{% enddocs %}

{% docs google_ads_rule_taxonomy_label %}

The taxonomy label assigned based on the applied rule

{% enddocs %}

{% docs google_ads_entity_value_segment %}

The entity value of the specific segment that matches the taxonomy rule position

{% enddocs %}

{% docs google_ads_campaign_bid_strategy_type %}



{% enddocs %}

{% docs google_ads_campaign_bid_strategy_type_harmonised %}

Harmonised campaign bid strategy type for consistent reporting across platforms.

{% enddocs %}

{% docs google_ads_platform_attributes_id %}

An ID generated for platform-specific attribute groupings (e.g., age buckets, gender),
used to uniquely identify the attribute combination within a record.

{% enddocs %}

{% docs google_ads_age %}

The Google Ads audience age bucket for the ad group performance row (e.g.,
AGE_RANGE_18_24, AGE_RANGE_25_34).

{% enddocs %}

{% docs google_ads_gender %}

The Google Ads audience gender bucket for the ad group performance row (e.g.,
GENDER_FEMALE, GENDER_MALE, GENDER_UNDETERMINED).

{% enddocs %}

{% docs google_ads_video_completions_25_perc %}

Percentage of impressions where the viewer watched 25% of your video.

{% enddocs %}

{% docs google_ads_video_completions_25 %}

Impressions where the viewer watched 25% of your video.

{% enddocs %}

{% docs google_ads_video_completions_50_perc %}

Percentage of impressions where the viewer watched 50% of your video.

{% enddocs %}

{% docs google_ads_video_completions_50 %}

Impressions where the viewer watched 50% of your video.

{% enddocs %}

{% docs google_ads_video_completions_75_perc %}

Percentage of impressions where the viewer watched 75% of your video.

{% enddocs %}

{% docs google_ads_video_completions_75 %}

Impressions where the viewer watched 75% of your video.

{% enddocs %}

{% docs google_ads_video_completions_perc %}

Percentage of impressions where the viewer watched all of your video.

{% enddocs %}

{% docs google_ads_video_completions %}

Impressions where the viewer watched all of your video.

{% enddocs %}

{% docs google_ads_audience_id %}



{% enddocs %}

{% docs google_ads_audience_name %}



{% enddocs %}

{% docs google_ads_audience_type %}



{% enddocs %}

{% docs google_ads_audience_view_resource_name %}



{% enddocs %}
