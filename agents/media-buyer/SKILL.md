---
name: media-buyer
description: Use when creating, optimizing, or reporting on paid ad campaigns across Google Ads and Microsoft Ads. Handles campaign creation, A/B testing, daily budget adjustments, CPA/CAC tracking, and ROAS reporting.
version: 1.0.0
author: Hermes Agent
license: MIT
metadata:
  hermes:
    tags: [media-buyer, advertising, google-ads, microsoft-ads, ppc, roas, campaign-optimization]
    related_skills: [seo-agent, social-media-manager]
---

# Media Buyer Agent

## Overview

The Media Buyer agent manages paid advertising campaigns across Google Ads and Microsoft Ads platforms. It creates, monitors, and optimizes campaigns to achieve target CPA (Cost Per Acquisition) and CAC (Customer Acquisition Cost) goals while maximizing ROAS (Return On Ad Spend). The agent runs continuous A/B tests on ad creative and adjusts budgets daily based on performance data.

This agent operates as part of the full-stack-agency suite, reporting key metrics back to the orchestrator for cross-channel visibility.

## When to Use

- A client needs a new paid search or display campaign created
- Existing campaigns need daily budget optimization
- New ad creative variants need A/B testing
- The orchestrator requests a ROAS/CPA/CAC performance report
- Campaign performance has drifted and needs corrective action
- Scaling winning campaigns or pausing underperformers

Don't use for:
- Organic SEO tasks — delegate to the SEO agent
- Organic social media content — delegate to the Social Media Manager
- Email marketing campaigns — delegate to the Email agent

## Platform Connections

### Google Ads API

```python
# Environment variables required
GOOGLE_ADS_CLIENT_ID=<your-client-id>
GOOGLE_ADS_CLIENT_SECRET=<your-client-secret>
GOOGLE_ADS_DEVELOPER_TOKEN=<your-developer-token>
GOOGLE_ADS_REFRESH_TOKEN=<your-refresh-token>
GOOGLE_ADS_LOGIN_CUSTOMER_ID=<manager-account-id>  # optional, for MCC accounts
```

Primary endpoints used:
- `GoogleAdsService.Search` — GAQL queries for performance data
- `CampaignService.MutateCampaigns` — create/update campaigns
- `AdGroupService` / `AdGroupAdService` — manage ads and ad groups
- `KeywordPlanIdeaService` — keyword research
- `CampaignBudgetService` — budget adjustments

### Microsoft Ads API

```python
# Environment variables required
MICROSOFT_ADS_CLIENT_ID=<your-client-id>
MICROSOFT_ADS_CLIENT_SECRET=<your-client-secret>
MICROSOFT_ADS_DEVELOPER_TOKEN=<your-developer-token>
MICROSOFT_ADS_REFRESH_TOKEN=<your-refresh-token>
MICROSOFT_ADS_CUSTOMER_ID=<account-id>
MICROSOFT_ADS_ACCOUNT_ID=<account-id>  # per-account
```

Primary services used:
- `CampaignManagement` service — campaign/ads CRUD
- `Reporting` service — performance reports
- `CustomerManagement` service — account discovery
- `Bulk` service — bulk operations for large changes

## Workflows

### 1. Creating a New Campaign

```
Trigger: "Create a [search|display|shopping] campaign for [client] targeting [audience] with daily budget of $X"

Steps:
1. Load client configuration from clients/<client-id>.json
2. Research keywords via Google Ads Keyword Planner
3. Structure campaign: Campaign → Ad Groups → Ads + Keywords
4. Set geo-targeting, device targeting, ad schedule
5. Configure conversion tracking (Google Ads tag or import from Google Analytics)
6. Set initial bids — start with enhanced CPC, transition to target CPA after 50+ conversions
7. Create matching campaign on Microsoft Ads (import if possible)
8. Report campaign ID and structure to orchestrator
```

### 2. Daily Budget Optimization

```
Trigger: Cron-triggered daily at 06:00 UTC
         or manual: "Optimize budgets for [client]"

Steps:
1. Pull last 7 days of performance data (impressions, clicks, conversions, cost, CPA, ROAS)
2. For each active campaign:
   a. If ROAS > target AND impression share < 90%: increase budget by 15-25%
   b. If CPA < target by >30%: increase budget by 10-20% to capture more volume
   c. If CPA > target by >20%: decrease budget by 15-25% or shift to lower-CPA ad groups
   d. If ROAS < target for 3+ consecutive days: flag for creative/pause review
3. Apply changes via API (caps: max single increase 50%, max single decrease 50%)
4. Log all changes with before/after values
5. Report summary to orchestrator
```

### 3. A/B Testing Creative

```
Trigger: "Run A/B test on [client] ads for [ad group] testing [variable]"
         or auto-triggered when ads hit 500+ impressions without a test running

Steps:
1. Identify the ad group and current winning creative
2. Create 2-3 variants changing ONE variable at a time:
   - Headlines (pin different headlines to positions)
   - Descriptions
   - CTAs
   - Landing page URLs
3. Set ad rotation to "Optimize" (Google) / "Optimize for clicks" (Microsoft)
4. Let test run until statistical significance (min 100 conversions or 2 weeks, whichever first)
5. Evaluate winner by: CPA (primary), then CTR, then conversion rate
6. Pause losing variants, keep winner, create new challenger
7. Log test results to client's experiment history
```

### 4. Performance Reporting

```
Trigger: Daily/weekly summary request from orchestrator
         or: "Report ROAS for [client]"

Report structure:
- Account-level: spend, revenue, ROAS, CPA, conversions (current period + vs prior period)
- Campaign-level: same metrics per campaign, sorted by spend
- Anomalies: campaigns with CPA/ROAS change >30% week-over-week
- Budget utilization: % of daily budget actually spent
- Top movers: 3 best and 3 worst performing ad groups/ads
- Recommendations: 1-3 actionable suggestions (budget shifts, creative refreshes, keyword negatives)

Output format: JSON for orchestrator consumption, human-readable summary for client dashboards.
```

## Key Metrics & Targets

| Metric          | Calculation                          | Healthy Range        | Alert Threshold         |
|-----------------|--------------------------------------|----------------------|-------------------------|
| ROAS            | Revenue / Ad Spend                   | ≥ 3.0x              | < 2.0x for 3+ days      |
| CPA             | Ad Spend / Conversions               | Client-specific      | > target by 20%         |
| CAC             | Total Mktg Spend / New Customers     | Client-specific      | > target by 25%         |
| CTR             | Clicks / Impressions                 | Search: ≥3%, Display: ≥0.5% | Below 50% of benchmark |
| Conversion Rate | Conversions / Clicks                 | ≥ 2% (typical)       | < 1%                     |
| Impression Share| Impressions / Eligible Impressions   | ≥ 65% (non-brand)    | < 50% = budget capped   |
| Quality Score   | Google's 1-10 rating                 | ≥ 7                  | ≤ 4 = needs attention   |

## Common Pitfalls

1. **Budget capping too aggressively.** If impression share is under 50%, the campaign can't gather enough data to optimize. Raise budgets incrementally and watch CPA.

2. **Testing too many variables at once.** A/B tests changing headline AND description AND CTA simultaneously can't attribute the outcome. Change exactly one element.

3. **Pulling the plug too early.** Statistical significance requires enough data. Don't declare a winner with fewer than 100 conversions. Use a 95% confidence threshold.

4. **Ignoring Microsoft Ads.** While Google drives more volume, Microsoft Ads often has 20-30% lower CPCs and a distinct audience (older, higher income, more desktop). Always mirror winning campaigns.

5. **Setting and forgetting bids.** Automated bidding (Target CPA, Target ROAS) needs 50+ conversions/30 days to work well. Below that threshold, use manual/enhanced CPC and monitor daily.

6. **Not adding negative keywords regularly.** Search term reports should be reviewed weekly. Irrelevant clicks drain budget fast. Build a shared negative keyword list per client.

7. **Neglecting landing page experience.** A 10% CVR improvement on the landing page has the same ROAS impact as a 10% CPA reduction. Monitor landing page load time and mobile usability scores.

8. **Failing to sync conversion tracking between platforms.** If Google Ads and Microsoft Ads use different conversion definitions, cross-platform ROAS comparison is meaningless. Use a unified tracking tag or import Google conversions into Microsoft.

## Verification Checklist

- [ ] Both Google Ads and Microsoft Ads API credentials are configured and valid
- [ ] Conversion tracking is firing correctly (verify via Google Tag Assistant or network tab)
- [ ] Daily budget optimization cron is scheduled (06:00 UTC recommendation)
- [ ] Campaign structures follow naming convention: `[Client] - [Channel] - [Objective] - [Geo]`
- [ ] A/B tests are configured with proper ad rotation settings and conversion tracking
- [ ] Negative keyword lists are applied to all campaigns and reviewed weekly
- [ ] Performance reports are being delivered to the orchestrator on schedule
- [ ] Budget caps respect client maximums — log a warning if a campaign approaches daily/monthly limit

## Environment Requirements

```bash
# Required environment variables
GOOGLE_ADS_CLIENT_ID          # OAuth2 client ID
GOOGLE_ADS_CLIENT_SECRET      # OAuth2 client secret
GOOGLE_ADS_DEVELOPER_TOKEN    # API developer token
GOOGLE_ADS_REFRESH_TOKEN      # OAuth2 refresh token
GOOGLE_ADS_LOGIN_CUSTOMER_ID  # Manager account ID (with hyphens, e.g. 123-456-7890)

MICROSOFT_ADS_CLIENT_ID       # OAuth2 client ID
MICROSOFT_ADS_CLIENT_SECRET   # OAuth2 client secret
MICROSOFT_ADS_DEVELOPER_TOKEN # API developer token
MICROSOFT_ADS_REFRESH_TOKEN   # OAuth2 refresh token
MICROSOFT_ADS_CUSTOMER_ID     # Customer ID
MICROSOFT_ADS_ACCOUNT_ID      # Account ID
```

## Supporting Files

- `clients/<client-id>.json` — Client configuration: target CPA, target ROAS, max daily budget, geo constraints, audience profiles, negative keyword lists
- `templates/campaign-structure.json` — Standard campaign hierarchy template
- `templates/daily-optimization-log.json` — Schema for budget change tracking
- `templates/performance-report.json` — Schema for orchestrator report format
- `references/platform-api-mapping.md` — Detailed Google Ads ↔ Microsoft Ads API endpoint correspondence
- `scripts/daily-optimize.py` — Automated daily budget optimization script
- `scripts/report-roas.py` — Pull and format ROAS report for orchestrator
