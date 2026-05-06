/* Linkedin */

{% docs linkedin_creative_type %}

The type of the creative.

{% enddocs %}

{% docs linkedin_creative_click_url %}

The url of the creative landing page which the user has clicked.

{% enddocs %}

{% docs linkedin_event_date %}

The specific date the campaign ran.

{% enddocs %}

{% docs linkedin_advertiser_id %}

Id of the account

{% enddocs %}

{% docs linkedin_advertiser_name %}

A label for the account

{% enddocs %}

{% docs linkedin_advertiser_name_harmonised %}

Harmonised advertiser name for consistent reporting across platforms.

{% enddocs %}

{% docs linkedin_campaign_id %}

Id of the campaign. In Linkedin platform, campaign_group_id column gives this value.

{% enddocs %}

{% docs linkedin_campaign_name %}

The name of the Campaign; primarily used to make it easier to reference a Campaign and to recall its purpose. In Linkedin platform, campaign_group_name column gives this value.

{% enddocs %}

{% docs linkedin_campaign_name_harmonised %}

Harmonised campaign name for consistent reporting across platforms.

{% enddocs %}

{% docs linkedin_campaign_budget %}

Maximum amount to spend over the life of the Campaign. The currency must match that of the Account. The amount of money as a real number string.

{% enddocs %}

{% docs linkedin_campaign_category %}

CREATIVE_ENGAGEMENT- WEBSITE_TRAFFIC- or LEAD_GENERATION. - CREATIVE_ENGAGEMENT are actions directly accessible from the ad creative such as clicks- likes- shares- comments- etc.- WEBSITE_TRAFFIC are clicks that direct the user to the advertiser's website.- LEAD_GENERATION is the collection of contact information for potential leads.

{% enddocs %}

{% docs linkedin_campaign_status %}

Status of the campaign.

{% enddocs %}

{% docs linkedin_campaign_type %}

TEXT_AD - For the traditional short text with sponsored link advertisement SPONSORED_UPDATES - For sponsored linking to status updates on the profile page belonging to the member or company identified by the 'reference' field.

{% enddocs %}

{% docs linkedin_campaign_start_date %}

Scheduled date range to run associated creatives. The start date must be non-null. Represents the inclusive (greater than or equal to) value in which to start the range. This field is optional. An unset field here indicates an open range; for example- if end is 1455309628000 (Fri- 12 Feb 2016 20:40:28 GMT)- and start is not set- it would indicate times up to- but excluding- 1455309628000.

{% enddocs %}

{% docs linkedin_campaign_end_date %}

Scheduled date range to run associated creatives. The start date must be non-null. Represents the exclusive (strictly less than) value in which to end the range. This field is optional. An unset field here indicates an open range; for example- if start is 1455309628000 (Fri- 12 Feb 2016 20:40:28 GMT)- and end is not set- it would mean everything at- or after- 1455309628000.

{% enddocs %}

{% docs linkedin_media_buy_id %}

The id of the adgroup. In Linkedin platform, campaign_id column gives this value.

{% enddocs %}

{% docs linkedin_media_buy_name %}

The name of the adgroup. In Linkedin platform, campaign_name column gives this value.

{% enddocs %}

{% docs linkedin_media_buy_name_harmonised %}

Harmonised media buy name for consistent reporting across platforms.

{% enddocs %}

{% docs linkedin_creative_id %}

The ID of the creative.

{% enddocs %}

{% docs linkedin_creative_name %}

The name of the creative.

{% enddocs %}

{% docs linkedin_creative_name_harmonised %}

Harmonised creative name for consistent reporting across platforms.

{% enddocs %}

{% docs linkedin_creative_text_uri %}

The url of the creative landing page which the user has clicked.

{% enddocs %}

{% docs linkedin_creative_format %}

The format of the creative.

{% enddocs %}

{% docs linkedin_creative_image %}

The imagine of the creative.

{% enddocs %}

{% docs linkedin_conversion_id %}

The ID of the conversion action.

{% enddocs %}

{% docs linkedin_conversion_name %}

The name of the conversion action.

{% enddocs %}

{% docs linkedin_conversion_name_harmonised %}

Harmonised conversion name for consistent reporting across platforms.

{% enddocs %}

{% docs linkedin_conversion_category %}

The name of the conversion category.

{% enddocs %}

{% docs linkedin_currency %}

The ISO 4217 currency code of the account- such as 'USD' for United States dollar

{% enddocs %}

{% docs linkedin_clicks %}

The count of chargeable clicks. Despite not charging for clicks for CPM campaigns- this field still represents those clicks for which we would otherwise charge advertisers (for example- clicks to view the landing page or company page).

{% enddocs %}

{% docs linkedin_social_follows %}

The count of follows. Sponsored Updates only.

{% enddocs %}

{% docs linkedin_full_screen_video_plays %}

The count of taps on the video- going into video view mode.

{% enddocs %}

{% docs linkedin_impressions %}

The count of impressions.

{% enddocs %}

{% docs linkedin_costs_usd %}

Cost in USD based on the pivot and timeGranularity. For example- this would be spend by campaign on a given day if the pivot is CAMPAIGN and timeGranularity is DAILY.

{% enddocs %}

{% docs linkedin_costs %}

Cost in the account's local currency based on the pivot and timeGranularity. For example- this would be spend by member company size per month if the pivot is MEMBER_COMPANY_SIZE and timeGranularity is MONTHLY.

{% enddocs %}

{% docs linkedin_leads %}

A potential customer who has shown interest in the product or service by interacting with an ad and providing their contact information, often through a Lead Gen Form.

{% enddocs %}

{% docs linkedin_social_post_comments %}

The count of comments. Sponsored Updates only.

{% enddocs %}

{% docs linkedin_social_post_likes %}

The count of likes. Sponsored Updates only.

{% enddocs %}

{% docs linkedin_social_post_shares %}

Number of Shares

{% enddocs %}

{% docs linkedin_social_post_reactions %}

Number of Reactions

{% enddocs %}

{% docs linkedin_engagements %}

The count of all user interactions with the ad unit.

{% enddocs %}

{% docs linkedin_post_click_conversions %}

The count of post-click conversions indicated by pixel loads on an external advertiser website.

{% enddocs %}

{% docs linkedin_post_impression_conversions %}

The count of post-view conversions indicated by pixel loads on an external advertiser website.

{% enddocs %}

{% docs linkedin_revenue %}

Value of the conversions in the account's local currency based on rules defined by the advertiser. Conversion value is set by the advertiser at a per conversion level- and aggregated across the query time range.

{% enddocs %}

{% docs linkedin_conversions %}

The count of conversions

{% enddocs %}

{% docs linkedin_video_completions %}

The count of video ads that played 97-100% of the video. This includes watches that skipped to this point if the serving location is ON_SITE.

{% enddocs %}

{% docs linkedin_video_completions_25_perc %}

The count of video ads that played through the first quartile of the video. This includes watches that skipped to this point if the serving location is ON_SITE.

{% enddocs %}

{% docs linkedin_video_completions_50_perc %}

The count of video ads that played through the midpoint of the video. This includes watches that skipped to this point if the serving location is ON_SITE.

{% enddocs %}

{% docs linkedin_video_completions_75_perc %}

The count of video ads that played through the third quartile of the video. This includes watches that skipped to this point if the serving location is ON_SITE.

{% enddocs %}

{% docs linkedin_video_starts %}

The count of video ads that were started by users.

{% enddocs %}

{% docs linkedin_video_views %}

A video ad playing for at least 2 continuous seconds 50% in-view- or a click on the CTA- whichever comes first. An interaction with the video (like going to fullscreen mode) does not count as a view.

{% enddocs %}

{% docs linkedin_engagements_viral %}

The count of all user interactions with a viral ad unit. See viral impressions definition. Sponsored Updates only.

{% enddocs %}

{% docs linkedin_table_suffix %}

The table_suffix of the source table.

{% enddocs %}

{% docs linkedin_insertion_timestamp %}

The timestamp at record insertion.

{% enddocs %}

{% docs linkedin_updated_at %}

Updated Timestamp of record. 

{% enddocs %}

{% docs linkedin_created_at %}

Created Timestamp of record.

{% enddocs %}

{% docs linkedin_campaign_start_time_date %}

Campaign start timestamp.

{% enddocs %}

{% docs linkedin_campaign_end_time_date %}

Campaign end timestamp.

{% enddocs %}

{% docs linkedin_change_audit_stamps_created_date %}

Source created date.

{% enddocs %}

{% docs linkedin_change_audit_stamps_created_time %}

Source created timestamp.

{% enddocs %}

{% docs linkedin_advertiser_currency %}

Advertiser currency.

{% enddocs %}

{% docs linkedin_advertiser_status %}

Advertiser status.

{% enddocs %}

{% docs linkedin_campaign_start_time %}

Campaign start timestamp.

{% enddocs %}

{% docs linkedin_campaign_end_time %}

Campaign end timestamp.

{% enddocs %}

{% docs linkedin_campaign_serving_statuses %}

Campaign serving status.

{% enddocs %}

{% docs linkedin_campaign_locale_country %}

Campaign local country.

{% enddocs %}

{% docs linkedin_campaign_locale_language %}

Campaign local language.

{% enddocs %}

{% docs linkedin_campaign_daily_budget_currency %}

Campaign daily budget currency.

{% enddocs %}

{% docs linkedin_campaign_cost_type %}

Campaign cost type.

{% enddocs %}

{% docs linkedin_campaign_unit_cost %}

Campaign campaign unit cost.

{% enddocs %}

{% docs linkedin_campaign_unit_cost_currency %}

Campaign campaign unit cost currency.

{% enddocs %}

{% docs linkedin_created_time %}

Created timestamp.

{% enddocs %}

{% docs linkedin_created_date %}

Created date.

{% enddocs %}

{% docs linkedin_campaign_targeting_criteria_excluded %}

The targeting criteria that are excluded from the campaign, defining which audiences or demographics should not see the ads.

{% enddocs %}

{% docs linkedin_campaign_targeting_criteria_included %}

The targeting criteria that are included in the campaign, defining which audiences or demographics should see the ads.

{% enddocs %}

{% docs linkedin_action_clicks %}

The count of clicks on actionable elements within the ad, such as call-to-action buttons, forms, or other interactive components.

{% enddocs %}

{% docs linkedin_lead_generation_mail_contact_info_shares %}

The count of lead generation actions where users share their email contact information through LinkedIn lead generation forms.

{% enddocs %}

{% docs linkedin_entity_hierarchy_id %}

A unique identifier generated for each entity hierarchy record.
This key is generated based on the combination of;
advertiser_id, campaign_id, media_buy_id, and creative_id

{% enddocs %}

{% docs linkedin_reach %}

The number of unique individuals who have seen your ad content.

{% enddocs %}

{% docs linkedin_approximate_unique_impressions %}

The estimated number of distinct LinkedIn members who have seen your ad at least once.

{% enddocs %}

{% docs linkedin_frequency %}

The average number of times a unique user sees an ad from a particular campaign within a specific time period. Calculated by dividing the total number of ad impressions by the approximate unique impressions.

{% enddocs %}

{% docs linkedin_rule_id %}

The unique identifier of the taxonomy rule that was applied

{% enddocs %}

{% docs linkedin_rule_split_id %}

The unique identifier of the taxonomy rule split by the delimiter 

{% enddocs %}

{% docs linkedin_rule_entity_field %}

The entity field (advertiser_name, campaign_name, media_buy_name, or creative_name) that the taxonomy rule was applied to

{% enddocs %}

{% docs linkedin_rule_taxonomy_label %}

The taxonomy label assigned based on the applied rule

{% enddocs %}

{% docs linkedin_entity_value_segment %}

The entity value of the specific segment that matches the taxonomy rule position

{% enddocs %}

{% docs linkedin_lead_form_opens %}

Number of times a LinkedIn Lead Gen Form was opened through a one-click interaction with the ad.

{% enddocs %}
