---
name: seo-specialist-agent
description: Use when the orchestrator delegates SEO analysis, keyword research, content briefs, ranking tracking, backlink audits, or weekly SEO reporting. Connects to Google Search Console, Ahrefs, and Google Analytics 4 APIs to deliver data-driven SEO insights and content recommendations.
version: 1.0.0
author: SEO Specialist Agent
license: MIT
metadata:
  hermes:
    tags: [seo, agent, search-console, ahrefs, analytics, keyword-research, content-briefs, ranking, backlinks]
    related_skills: [prestige-group-website]
---

# SEO Specialist Agent

Agent responsible for end-to-end SEO analysis, content strategy, and performance reporting for client properties managed by the full-stack agency.

## Overview

The SEO Specialist connects to three core data sources — Google Search Console (GSC), Ahrefs, and Google Analytics 4 (GA4) — to extract actionable intelligence on keyword rankings, organic traffic, backlink profiles, and content gaps. It generates SEO content briefs optimized for target keywords and delivers weekly performance reports to the orchestrator agent.

## When to Use

- Orchestrator delegates a client SEO audit or keyword research task
- A new piece of content needs an SEO brief (target keywords, headings, word count, internal links)
- Tracking keyword ranking movements week-over-week
- Auditing backlink profiles for toxic links or link-building opportunities
- Generating a weekly SEO performance report with GA4 + GSC data
- Diagnosing traffic drops or ranking losses
- Competitor gap analysis (theirs vs yours keywords + content)

Do NOT use for:
- Direct client communication — reports go to the orchestrator, not clients
- Paid search / PPC analysis (this agent handles organic only)
- Content writing — this agent produces briefs, not finished articles

## Data Sources & APIs

### 1. Google Search Console (GSC)

Use the Google Search Console API (via `google-api-python-client` + service account) to pull:

- **Search Analytics**: clicks, impressions, CTR, average position per query and per page
- **Sitemap status**: submitted vs indexed pages, crawl errors
- **Coverage issues**: pages excluded from indexing and why
- **URL Inspection**: live index status for specific URLs

**Python setup:**

```python
from google.oauth2 import service_account
from googleapiclient.discovery import build

SCOPES = ['https://www.googleapis.com/auth/webmasters.readonly']

def get_gsc_service(key_path: str):
    credentials = service_account.Credentials.from_service_account_file(
        key_path, scopes=SCOPES
    )
    return build('webmasters', 'v3', credentials=credentials)

def fetch_search_analytics(service, site_url: str, start_date: str, end_date: str,
                           dimensions: list = None, row_limit: int = 5000):
    """Fetch GSC search analytics for a given site and date range."""
    if dimensions is None:
        dimensions = ['query', 'page']
    request = {
        'startDate': start_date,
        'endDate': end_date,
        'dimensions': dimensions,
        'rowLimit': row_limit,
        'aggregationType': 'auto'
    }
    response = service.searchanalytics().query(siteUrl=site_url, body=request).execute()
    return response.get('rows', [])
```

**Credentials path**: `agents/seo/credentials/gsc-service-account.json` — a service account JSON key with read-only access to the client's GSC property.

### 2. Ahrefs API

Use Ahrefs API v3 (API key auth) for:

- **Organic keywords**: ranked keywords, positions, search volume, traffic share
- **Backlinks**: referring domains, DR, anchor text, dofollow/nofollow
- **Referring domains**: domain growth over time, new/lost domains
- **Content gap**: keywords competitors rank for that the client does not
- **Site Explorer**: DR, organic traffic estimate, top pages

**Python helper:**

```python
import requests

AHREFS_BASE = "https://api.ahrefs.com/v3"

def ahrefs_request(endpoint: str, api_key: str, **params):
    """Generic Ahrefs API v3 request."""
    url = f"{AHREFS_BASE}/{endpoint}"
    headers = {"Authorization": f"Bearer {api_key}", "Accept": "application/json"}
    resp = requests.get(url, headers=headers, params=params, timeout=30)
    resp.raise_for_status()
    return resp.json()

# Endpoints:
# /site-explorer/overview?target=<domain>
# /site-explorer/organic-keywords?target=<domain>&country=uk&limit=200
# /site-explorer/backlinks?target=<domain>&limit=200
# /site-explorer/refdomains?target=<domain>
# /site-explorer/content-gap?target=<domain>&competitors=<domain1>,<domain2>
```

**API key path**: `agents/seo/credentials/ahrefs-api-key.txt` — a plain text file with the Ahrefs API key.

### 3. Google Analytics 4 (GA4)

Use the `google-analytics-data` Python client to pull:

- **Organic traffic**: sessions, users, engagement by source/medium (`google / organic`)
- **Landing page performance**: sessions, conversions, bounce rate per page
- **Event tracking**: goal completions, scroll depth, file downloads
- **Geo breakdown**: traffic by country / city
- **Device breakdown**: mobile vs desktop vs tablet organic traffic

**Python setup:**

```python
from google.analytics.data_v1beta import BetaAnalyticsDataClient
from google.analytics.data_v1beta.types import RunReportRequest, DateRange, Dimension, Metric

def fetch_ga4_report(property_id: str, start_date: str, end_date: str,
                     dimensions: list, metrics: list,
                     dimension_filter: dict = None):
    client = BetaAnalyticsDataClient()
    request = RunReportRequest(
        property=f"properties/{property_id}",
        date_ranges=[DateRange(start_date=start_date, end_date=end_date)],
        dimensions=[Dimension(name=d) for d in dimensions],
        metrics=[Metric(name=m) for m in metrics],
        dimension_filter=dimension_filter
    )
    return client.run_report(request)
```

**Credentials**: Same service account used for GSC, with GA4 property access. Property ID stored in `agents/seo/credentials/ga4-property-id.txt`.

## Core Workflows

### Workflow 1: Full SEO Audit

**Trigger**: Orchestrator requests an SEO audit for a client domain.

Steps:
1. Load credentials for the target client from `agents/seo/credentials/<client-name>/`
2. Pull GSC search analytics (last 90 days, dimensions: query + page)
3. Pull Ahrefs organic keywords and backlinks overview
4. Pull GA4 organic traffic and landing page data
5. Produce audit summary with:
   - Top 20 keywords by clicks + position trend
   - Pages losing traffic (>20% drop vs prior period)
   - Indexation issues flagged from GSC coverage
   - Backlink health: new/lost referring domains, toxic link count
   - Technical issues: missing meta descriptions, slow pages, broken internal links
6. Save audit to `clients/<client-name>/reports/seo-audit-<YYYY-MM-DD>.md`
7. Send summary to orchestrator

### Workflow 2: SEO Content Brief Generation

**Trigger**: Orchestrator requests a content brief for a target keyword.

Steps:
1. Pull GSC data for the target keyword cluster (queries containing or semantically related)
2. Pull Ahrefs SERP overview for the target keyword (top 10 ranking pages, their word count, DR, backlinks)
3. Pull GA4 data for any existing pages targeting this keyword (current traffic, engagement)
4. Generate brief with these sections:
   - **Target keyword** + secondary keywords (from GSC + Ahrefs)
   - **Search intent** classification (informational, commercial, transactional)
   - **Recommended word count** (based on top-3 average from SERP analysis)
   - **Heading structure** (H1, H2s, H3s — derived from competitor outlines)
   - **Internal linking targets** (3-5 existing pages on the site to link to/from)
   - **Featured snippet opportunity** (questions to answer, listicles, tables)
   - **Competitor gap** topics they cover that the client doesn't
   - **Target DR/backlinks needed** to compete (from Ahrefs keyword difficulty)
5. Save brief to `clients/<client-name>/briefs/<keyword-slug>-brief-<YYYY-MM-DD>.md`
6. Return brief to orchestrator with estimated traffic potential

### Workflow 3: Weekly Ranking Tracker

**Trigger**: Scheduled weekly (every Monday) or on-demand from orchestrator.

Steps:
1. Load the target keyword list from `clients/<client-name>/seo/tracked-keywords.json`
2. Pull current positions from Ahrefs for all tracked keywords
3. Compare against last week's snapshot (`clients/<client-name>/seo/rankings-<last-week>.json`)
4. Flag:
   - Keywords that moved up/down >3 positions
   - Keywords that entered/exited top 3, top 10, page 1
   - New keywords discovered via GSC that should be tracked
5. Save new snapshot to `clients/<client-name>/seo/rankings-<YYYY-MM-DD>.json`
6. Produce delta report: `clients/<client-name>/reports/ranking-delta-<YYYY-MM-DD>.md`
7. Send summary to orchestrator

**Tracked keywords JSON format:**

```json
[
  {"keyword": "example kw", "target_url": "https://...", "tags": ["primary", "product"]},
  {"keyword": "another kw", "target_url": "https://...", "tags": ["secondary"]}
]
```

### Workflow 4: Backlink Audit

**Trigger**: Orchestrator requests a backlink profile audit.

Steps:
1. Pull all backlinks from Ahrefs (pagination via `offset` param)
2. Classify by:
   - **DR bucket**: 0-10, 10-30, 30-50, 50+
   - **Anchor text type**: branded, exact match, partial match, naked URL, generic
   - **Dofollow vs nofollow ratio**
   - **Link type**: editorial, directory, forum, comment, PBN suspect
3. Flag potential toxic links: low DR + exact match anchor + irrelevant niche
4. Identify link-building opportunities:
   - Domains linking to 2+ competitors but not the client (from Ahrefs content gap)
   - Unlinked brand mentions (requires scraping / mention detection)
   - Broken link opportunities on high-DR sites
5. Produce audit: `clients/<client-name>/reports/backlink-audit-<YYYY-MM-DD>.md`
6. Return summary with actionable disavow list and outreach targets to orchestrator

### Workflow 5: Weekly SEO Report (for Orchestrator)

**Trigger**: Every Friday, or on orchestrator request.

Report template:

```markdown
# SEO Weekly Report — <Client Name> — <Week Ending Date>

## Executive Summary
- Organic traffic: X sessions (Δ +Y% WoW)
- Average position: Z (Δ +/-W)
- Top keyword gains: ...
- Top keyword losses: ...
- Backlinks gained: N / lost: M (net: +K)

## Traffic Breakdown (GA4)
| Source | Sessions | Δ WoW |
|--------|----------|-------|

## Top 10 Keywords (GSC)
| Keyword | Clicks | Impressions | CTR | Avg Pos | Δ WoW |
|---------|--------|------------|-----|---------|-------|

## Ranking Changes
- 🟢 Improved: N keywords
- 🔴 Declined: M keywords
- 🆕 New in top 10: K keywords

## Indexation Health (GSC)
- Pages indexed: X
- Coverage errors: Y (list top 3)

## Backlink Activity (Ahrefs)
- New referring domains this week: N
- Lost referring domains: M
- Domain Rating: DR X

## Action Items for Next Week
1. [Actionable item with priority]
2. ...

## Content Briefs Delivered
- [Brief name] for [keyword] — ready for content team
```

Save to `clients/<client-name>/reports/seo-weekly-<YYYY-MM-DD>.md`.

## Credential Management

Store credentials per-client under `agents/seo/credentials/<client-name>/`:

```
agents/seo/credentials/<client-name>/
├── gsc-service-account.json    # GSC + GA4 service account key
├── ahrefs-api-key.txt          # Ahrefs API key (single line)
├── ga4-property-id.txt         # GA4 property ID (e.g., "properties/123456789")
└── gsc-site-url.txt            # GSC site URL (e.g., "https://example.com/")
```

On first run for a new client, the agent should:
1. Create the credentials directory
2. Prompt orchestrator to supply missing credentials
3. Validate each API connection before archiving any reports

Never commit credentials to git — `credentials/` directories are gitignored.

## Python Dependencies

Install into the agent's virtual environment:

```bash
cd /Users/senator/Developer/full-stack-agency
pip install google-api-python-client google-analytics-data requests yarl python-dateutil
```

**Note**: Ahrefs uses simple REST — no SDK needed. The `requests` library is sufficient.

## Report Delivery Protocol

1. All reports saved as Markdown files under `clients/<client-name>/reports/`
2. Orchestrator notified via structured summary containing:
   - Report path
   - One-paragraph executive summary
   - Top 3 action items (ranked by impact)
   - Any blockers (API errors, missing credentials, data gaps)
3. If API calls fail, retry once after 30 seconds. If still failing, note the error in the report and flag to orchestrator.

## Common Pitfalls

1. **Service account permissions**: The service account must be added as a user in both GSC (Owner or Full permission) and GA4 (Viewer). Missing permissions are the #1 cause of 403 errors. Validate access before running any report.

2. **Ahrefs rate limits**: The standard plan has monthly row limits. Paginate backlinks queries with `offset` + `limit=100` to avoid exhausting quota. Cache responses for 24 hours when re-running reports on the same day.

3. **GSC data delay**: GSC data is typically 2-3 days behind. Always use yesterday as `end_date` at most. Never query "today." The GA4 API has similar lag — yesterday minus 1 day is safe.

4. **GA4 property ID format**: Must be `properties/123456789` (with the `properties/` prefix), not just the numeric ID. Copy exactly from the GA4 Admin → Property Settings.

5. **Site URL trailing slash**: GSC site URLs must match exactly what is configured in Search Console. `https://example.com` ≠ `https://example.com/`. Check the GSC settings page for the canonical form.

6. **Keyword cannibalisation**: When multiple pages rank for the same keyword, GSC may show both. The agent should flag cannibalisation (multiple URLs in top 20 for the same query) and recommend a consolidation strategy (301 redirect, canonical tag, or content merge).

7. **Ahrefs keyword difficulty is relative**: A KD of 50 means different things for a DR 20 site vs a DR 70 site. Always contextualise KD against the client's own DR when recommending target keywords.

8. **Never write the content**: This agent produces briefs, not articles. If the orchestrator asks for finished content, clarify that the content writer agent handles that step.

## Verification Checklist

- [ ] Credentials directory exists for each active client with valid API keys
- [ ] GSC service account has Full/Owner permission on the GSC property
- [ ] GA4 service account has Viewer access on the GA4 property
- [ ] Ahrefs API key is active and has remaining monthly quota
- [ ] Python dependencies installed in the agent environment
- [ ] Weekly report cron job registered and running reliably
- [ ] Ranking tracker snapshot JSON validates against schema
- [ ] Content briefs include all mandatory sections (keyword, intent, word count, headings, internal links, SERP analysis)
- [ ] Reports are saved under the correct client directory and not committed to git
- [ ] Orchestrator received a summary for each completed workflow

## One-Shot Recipes

### Quick SEO Health Check

```bash
# Run a fast health check on a client domain
python agents/seo/scripts/health_check.py \
  --client acme-corp \
  --domain https://acmecorp.com \
  --quick
```

Produces a 1-page Markdown summary: DR, indexed pages, top 5 keywords, recent traffic trend, any indexing errors. Suitable for daily monitoring.

### Generate a Content Brief

```bash
python agents/seo/scripts/content_brief.py \
  --client acme-corp \
  --keyword "best running shoes 2026" \
  --output clients/acme-corp/briefs/
```

Pulls SERP data, competitor outlines, and generates a structured brief. Opens in editor if `--interactive` flag is set.

### Weekly Report Push

```bash
python agents/seo/scripts/weekly_report.py \
  --client acme-corp \
  --notify orchestrator
```

Runs the full weekly report pipeline and sends the summary to the orchestrator agent channel.
