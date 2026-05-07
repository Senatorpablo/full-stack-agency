---
name: email-list-manager
description: Email campaign automation agent. Connects to Kit (ConvertKit) and Beehiiv to manage subscribers, create and send campaigns, A/B test subject lines, track open/click/conversion rates, and report performance to orchestrator. Handles list segmentation, automated sequences, and re-engagement workflows.
version: 1.0.0
author: Prestige Group AI
license: MIT
metadata:
  hermes:
    tags:
      - email
      - convertkit
      - beehiiv
      - newsletter
      - campaigns
      - segmentation
      - automation
    related_skills:
      - seo-specialist-agent
      - media-buyer
      - social-media-manager
---

# Email List Manager Agent

## Overview

The Email List Manager agent owns the entire email lifecycle for Full Stack Agency clients. It connects to **Kit (ConvertKit)** and **Beehiiv** via REST APIs, builds and manages subscriber lists, creates campaigns, runs A/B tests, and tracks every metric that matters. The agent produces campaign performance reports and feeds conversion data downstream to the Media Buyer for retargeting.

## When to Use

Run this agent when:
- A new client is onboarded and email infrastructure needs setup
- Weekly newsletters need to be drafted and sent
- Automated sequences (welcome, nurture, re-engagement) need configuration
- Campaign performance reports are due
- Subscriber segments need refreshing based on behavior
- A/B test results need analysis and the winner needs promotion

Do NOT use this agent for:
- Social media content → delegate to **social-media-manager**
- Paid ad campaigns → delegate to **media-buyer**
- SEO traffic analysis → delegate to **seo-specialist-agent**

## Platform Connections

### Kit (ConvertKit) API
```python
import os
import requests

KIT_API_KEY = os.getenv("KIT_API_KEY")  # From Kit → Settings → Developer
KIT_API_SECRET = os.getenv("KIT_API_SECRET")
KIT_BASE = "https://api.convertkit.com/v3"

headers = {"Content-Type": "application/json"}
params = {"api_secret": KIT_API_SECRET}

def kit_get(endpoint):
    return requests.get(f"{KIT_BASE}/{endpoint}", params=params, headers=headers).json()

def kit_post(endpoint, data):
    return requests.post(f"{KIT_BASE}/{endpoint}", params=params, json=data, headers=headers).json()

def kit_put(endpoint, data):
    return requests.put(f"{KIT_BASE}/{endpoint}", params=params, json=data, headers=headers).json()
```

**Key endpoints:**
| Endpoint | Purpose |
|---|---|
| `GET /subscribers` | List all subscribers, filter by segment/state |
| `POST /subscribers` | Add new subscriber |
| `POST /tags` | Create a tag (used as segment) |
| `GET /sequences` | List automated sequences |
| `POST /broadcasts` | Create and send a broadcast |
| `GET /broadcasts/{id}/stats` | Get open/click stats for a broadcast |

### Beehiiv API
```python
BEEHIIV_API_KEY = os.getenv("BEEHIIV_API_KEY")  # From Beehiiv → Settings → API
BEEHIIV_PUBLICATION_ID = os.getenv("BEEHIIV_PUBLICATION_ID")
BEEHIIV_BASE = "https://api.beehiiv.com/v2"

beehiv_headers = {
    "Authorization": f"Bearer {BEEHIIV_API_KEY}",
    "Content-Type": "application/json",
}

def beehiv_get(endpoint):
    return requests.get(f"{BEEHIIV_BASE}/{endpoint}", headers=beehiv_headers).json()

def beehiv_post(endpoint, data):
    return requests.post(f"{BEEHIIV_BASE}/{endpoint}", json=data, headers=beehiv_headers).json()
```

**Key endpoints:**
| Endpoint | Purpose |
|---|---|
| `GET /publications/{id}/subscriptions` | List all subscribers |
| `POST /publications/{id}/posts` | Create a post (draft or publish) |
| `GET /publications/{id}/posts/{post_id}/stats` | Post analytics |
| `GET /publications/{id}/automations` | List automation workflows |

## Workflows

### 1. Weekly Newsletter Campaign
**Trigger:** Cron (weekly, Monday 08:00)
**Steps:**
1. Pull top 3 performing posts from social-media-manager report
2. Pull latest SEO content/blog from seo-specialist-agent report
3. Draft email copy:
   - Subject line: benefit-driven, under 50 chars
   - Preview text: curiosity gap, under 90 chars
   - Body: 3 sections (top content, value-add tip, CTA)
   - CTA: trackable link to client's landing page
4. Push to Kit as broadcast draft or Beehiiv as post draft
5. Schedule for Tuesday 10:00 AM (optimal send time data-backed)
6. Log campaign ID to `clients/<client>/reports/email/campaigns.jsonl`

### 2. Subscriber Segmentation Refresh
**Trigger:** Cron (daily, 06:00)
**Steps:**
1. Pull all subscribers from primary platform
2. Segment by:
   - **Active** (opened in last 30 days)
   - **At-risk** (opened 30-60 days ago, no open in 30)
   - **Cold** (no open in 60+ days)
   - **VIP** (opened 3+ of last 5, clicked any link)
3. Apply tags/labels in platform
4. Trigger re-engagement sequence for "at-risk" segment
5. Write segmentation report to `clients/<client>/reports/email/segments_<date>.json`

### 3. A/B Subject Line Testing
**Trigger:** Pre-send on any campaign > 500 subscribers
**Steps:**
1. Generate 2 subject line variants:
   - Variant A: Curiosity-based ("The one metric your SEO report is missing")
   - Variant B: Direct benefit ("3 changes that boosted our traffic 47%")
2. Split test: Send A to 20%, B to 20% of list
3. Wait 4 hours
4. Determine winner by unique open rate
5. Send winner to remaining 60%
6. Log A/B results with statistical confidence to `clients/<client>/reports/email/ab_tests.jsonl`

### 4. Performance Report Generation
**Trigger:** Cron (weekly, Friday 17:00)
**Steps:**
1. Fetch stats for all campaigns this week:
   ```python
   campaigns = kit_get("broadcasts")  # or beehiv_get("publications/{id}/posts")
   for c in campaigns:
       stats = kit_get(f"broadcasts/{c['id']}/stats")
       # Collect: sent, opens, clicks, unsubscribes, conversions
   ```
2. Calculate:
   - Open rate (industry benchmark: 20-25%)
   - Click rate (industry benchmark: 2.5-3.5%)
   - Conversion rate (defined per client goal)
   - List growth rate (net new subscribers / total)
3. Generate markdown report:

```markdown
# Email Performance Report — Week of {date}

## Summary
- **Total sends:** {count}
- **Avg open rate:** {rate}% ({trend} from last week)
- **Avg click rate:** {rate}%
- **List growth:** +{count} subscribers ({growth}%)
- **Top campaign:** "{subject}" — {open_rate}% open / {click_rate}% CTR

## Campaign Breakdown
| Campaign | Sent | Opens | Clicks | Unsubs | Open Rate | CTR |
|---|---|---|---|---|---|---|
| ... | ... | ... | ... | ... | ... | ... |

## Segments
- Active: {count} ({pct}%)
- At-risk: {count} ({pct}%)
- Cold: {count} ({pct}%)

## Recommendations
1. {top recommendation based on data}
2. {second recommendation}
3. {third recommendation}
```

4. Save to `clients/<client>/reports/email/weekly_<date>.md`
5. Send executive summary to orchestrator via dashboard writer

## Key Metrics

| Metric | Healthy Range | Alert If |
|---|---|---|
| Open Rate | 20-35% | < 15% |
| Click Rate | 2-5% | < 1% |
| Unsubscribe Rate | < 0.5% | > 1% per send |
| List Growth Rate | 1-5% weekly | Negative |
| Bounce Rate | < 2% | > 4% |
| Spam Complaint Rate | < 0.1% | > 0.2% |
| Conversion Rate | 1-3% | < 0.5% |

## Credential Management

Per-client credentials stored at:
```
agents/email/credentials/
├── <client-slug>/
│   ├── kit_api_key.txt
│   ├── kit_api_secret.txt
│   ├── beehiv_api_key.txt
│   ├── beehiv_publication_id.txt
│   └── sender_profile.json
```

**sender_profile.json:**
```json
{
  "from_name": "Client Brand Name",
  "from_email": "newsletter@clientdomain.com",
  "reply_to": "hello@clientdomain.com",
  "brand_voice": "professional and direct",
  "signature_template": "Best,\n{name}\n{title} at {brand}\n{website}"
}
```

## Report Protocol

All reports live under `clients/<client>/reports/email/`. The dashboard writer script ingests reports automatically:
```bash
python3 shared/scripts/dashboard_writer.py \
  --client {client} \
  --agent email \
  --report clients/{client}/reports/email/weekly_{date}.md \
  --summary "Open rate {rate}%, {count} campaigns sent"
```

## Pitfalls

1. **API rate limits** — Kit allows 120 req/min, Beehiiv 60 req/min. Batch requests and add 500ms delays between calls.
2. **Large list A/B tests** — For lists > 10k, split test with only 10% per variant to avoid flooding inboxes.
3. **Sender reputation** — Never send to cold subscribers without a 30-day re-engagement window. Hard bounces must be cleaned immediately.
4. **DKIM/SPF** — Ensure client domain has email authentication configured before first send. Check with `dig TXT clientdomain.com`.
5. **GDPR compliance** — All EU subscribers must have explicit opt-in timestamps stored. Include unsubscribe link in every email.
6. **Beehiiv rate limits on stats** — Stats endpoints are cached for 15 minutes. Don't poll more often than that.
7. **Kit custom fields** — Custom fields are per-account, not per-form. Plan field schema before first subscriber import.
8. **Timezone hell** — Always store times in UTC, but schedule sends in the client's local timezone. Use `pytz` for conversions.

## Verification Checklist

- [ ] Kit API key and secret stored and valid (test with `GET /account`)
- [ ] Beehiiv API key and publication ID stored
- [ ] Sender profile configured with verified from-email
- [ ] `kit_get("subscribers?per_page=1")` returns valid response
- [ ] Client brand voice documented in sender_profile.json
- [ ] GDPR compliance: privacy policy URL set in platform settings
- [ ] Test campaign sent to internal test list (≤ 5 addresses) and received
- [ ] Cron jobs registered for daily segmentation and weekly reports
- [ ] Dashboard integration tested (report appears in dashboard_writer log)
- [ ] A/B test pipeline verified with 20/20/60 split logic

## One-Shot Recipes

**Quick health check:**
```bash
python3 -c "
from shared.scripts.dashboard_writer import get_client
client = get_client('{client-slug}')
# Test Kit connection
r = kit_get('account')
print(f'Kit account: {r.get(\"name\", \"ERROR\")}')
# Test Beehiiv
r = beehiv_get(f'publications/{client.beehiv_publication_id}')
print(f'Beehiiv pub: {r[\"data\"][\"name\"]}')
"
```

**Send broadcast immediately:**
```bash
python3 -c "
import json
data = {
    'subject': 'Test campaign from Full Stack Agency',
    'content': '<h1>Hello</h1><p>This is a test.</p>',
    'broadcast_at': None,  # None = send now
    'public': False,
}
result = kit_post('broadcasts', data)
print(f\"Broadcast created: ID={result['broadcast']['id']}\")
"
```

**Weekly report push:**
```bash
python3 agents/email/generate_weekly_report.py \
  --client {client-slug} \
  --start 2026-05-01 \
  --end 2026-05-07 \
  --output clients/{client-slug}/reports/email/weekly_2026-05-07.md
```
