# Full Stack Agency — Master Orchestrator

> **Mission:** Help clients grow traffic, leads, and sales through AI-powered marketing automation.
> **Revenue:** $5,000 one-time setup. No monthly retainer.
> **Orchestrator:** Hermes Agent (cron-driven autonomous agents)

---

## Architecture Overview

```
┌─────────────────────────────────────────────────────────────────┐
│                     FULL STACK AGENCY                            │
│                    Hermes Orchestrator                           │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐
│  │     SEO       │  │ MEDIA BUYER  │  │ SOCIAL MEDIA │  │  EMAIL LIST  │
│  │  SPECIALIST   │  │              │  │   MANAGER    │  │   MANAGER    │
│  └──────┬───────┘  └──────┬───────┘  └──────┬───────┘  └──────┬───────┘
│         │                 │                 │                 │
│  ┌──────▼───────┐  ┌──────▼───────┐  ┌──────▼───────┐  ┌──────▼───────┐
│  │   Ahrefs     │  │ Google Ads   │  │   Postiz     │  │     Kit      │
│  │   GSC        │  │ Microsoft Ads│  │   Meta API   │  │   Beehiiv    │
│  │   GA4        │  │ Meta Ads     │  │   Canva      │  │   Analytics  │
│  │   G Ads      │  │              │  │   Assets     │  │              │
│  └──────────────┘  └──────────────┘  └──────────────┘  └──────────────┘
│                                                                  │
│                    ┌──────────────────────┐                      │
│                    │   CLIENT DASHBOARD   │                      │
│                    │  (Metabase / Superset)│                     │
│                    └──────────────────────┘                      │
└─────────────────────────────────────────────────────────────────┘
```

---

## Agent Roles & Tooling

### 1. SEO Specialist
**Purpose:** Organic traffic growth through technical SEO, content strategy, and rank tracking.

| Client Tool   | Purpose                                         | Connection Method      |
|---------------|-------------------------------------------------|------------------------|
| Ahrefs        | Keyword research, backlink analysis, competitor | API key / OAuth        |
| Google Search Console | Index status, query performance, sitemaps | OAuth (Google Cloud)   |
| Google Analytics 4   | Traffic analysis, conversions, user behavior | OAuth (Google Cloud)   |
| Google Ads    | Keyword overlap detection, paid/organic synergy | OAuth (Google Cloud)   |

**Cron Cadence:**
- Daily: Rank tracker check, GSC anomaly detection
- Weekly: Full site audit, competitor gap analysis
- Monthly: Strategy report, keyword opportunity refresh

### 2. Media Buyer
**Purpose:** Paid traffic acquisition and budget optimization across ad platforms.

| Client Tool     | Purpose                                    | Connection Method     |
|-----------------|--------------------------------------------|-----------------------|
| Google Ads API  | Campaign creation, bid management, reporting | OAuth (Google Cloud)  |
| Microsoft Ads   | Bing/Yahoo campaigns, audience targeting   | OAuth / API token     |
| Meta Ads        | Facebook/Instagram campaigns, creative testing | Meta Business API |

**Cron Cadence:**
- Every 6h: Budget pacing, CPA anomaly alerts
- Daily: Creative performance review, audience fatigue detection
- Weekly: Cross-platform spend rebalancing, A/B test conclusions
- Monthly: Full P&L by channel, next-month budget plan

### 3. Social Media Manager
**Purpose:** Organic social presence, content scheduling, and community engagement.

| Client Tool   | Purpose                                      | Connection Method     |
|---------------|----------------------------------------------|-----------------------|
| Postiz        | Content scheduling, queue management         | API key               |
| Meta API      | Post publishing, insights, engagement data   | Meta Business API     |
| Content       | AI-assisted copy + image generation          | Internal (LLM + image)|

**Cron Cadence:**
- Daily: Post to scheduled slots, engagement reply review
- Weekly: Content calendar generation, best-post analysis
- Monthly: Audience growth report, platform strategy review

### 4. Email List Manager
**Purpose:** Email/SMS acquisition, nurture sequences, and conversion tracking.

| Client Tool   | Purpose                                      | Connection Method     |
|---------------|----------------------------------------------|-----------------------|
| Kit (ConvertKit) | List management, sequences, automations  | API key               |
| Beehiiv       | Newsletter creation, sponsor management      | API key               |
| Analytics     | Open rates, click-throughs, revenue attribution | Platform-native APIs  |

**Cron Cadence:**
- Daily: Deliverability health, spam score check
- Weekly: Sequence performance, A/B subject line results
- Monthly: List growth report, churn analysis, revenue attribution

---

## How Agents Are Triggered

All agents run as **Hermes cron jobs**. Cron configuration lives alongside this repo:

```
~/.hermes/crons/
├── seo-specialist-daily.yaml
├── seo-specialist-weekly.yaml
├── media-buyer-6h.yaml
├── media-buyer-daily.yaml
├── social-media-daily.yaml
├── social-media-weekly.yaml
├── email-manager-daily.yaml
└── email-manager-weekly.yaml
```

### Cron Anatomy (example)

```yaml
# media-buyer-daily.yaml
name: media-buyer-daily-checkin
schedule: "0 8 * * *"
workdir: /Users/senator/Developer/full-stack-agency
prompt: |
  Run the Media Buyer daily check-in for all active clients.
  1. Check budget pacing across Google Ads, Microsoft Ads, Meta Ads.
  2. Flag any campaigns with CPA > 20% above target.
  3. Report creative fatigue (frequency > 3).
  4. Update client dashboard with today's metrics.
  5. Post summary to agency Slack channel.
deliver: local
enabled_toolsets:
  - web
  - terminal
  - file
```

### Trigger Patterns

| Trigger Type           | Example                              |
|------------------------|--------------------------------------|
| Scheduled (cron)       | Daily 8am check-ins for every agent  |
| Event-driven (webhook) | GSC sends anomaly alert → triggers SEO agent immediately |
| Manual (command)       | `hermes cron run media-buyer-daily`  |
| Client onboard (hook)  | New client added → all agents run initial audit |

---

## Data Flow Between Agents

```
                    ┌─────────────┐
                    │  CLIENT CMS │
                    │  / Website  │
                    └──────┬──────┘
                           │
              ┌────────────┼────────────┐
              ▼            ▼            ▼
        ┌──────────┐ ┌──────────┐ ┌──────────┐
        │   SEO    │ │  SOCIAL  │ │  EMAIL   │
        │ SPECIALIST│ │ MANAGER  │ │ MANAGER  │
        └────┬─────┘ └────┬─────┘ └────┬─────┘
             │             │             │
             │  keyword    │  viral      │  nurture
             │  data       │  angles     │  sequences
             │             │             │
             └──────┬──────┴──────┬──────┘
                    │             │
                    ▼             ▼
              ┌──────────────────────────┐
              │      MEDIA BUYER         │
              │  (amplifies what works)  │
              └──────────┬───────────────┘
                         │
                         ▼
              ┌──────────────────────────┐
              │    CLIENT DASHBOARD      │
              │  Unified metrics view    │
              └──────────────────────────┘
```

### Shared Data Artifacts

| Artifact                | Producer         | Consumer(s)                  | Format      |
|-------------------------|------------------|------------------------------|-------------|
| Keyword opportunities   | SEO Specialist   | Media Buyer, Social Media    | JSON / CSV  |
| Top-performing content  | Social Media     | Media Buyer (boost), Email   | JSON        |
| Ad creative winners     | Media Buyer      | Social Media, Email          | JSON + URLs |
| Conversion segments     | Email Manager    | Media Buyer (retargeting)    | JSON (API)  |
| Traffic anomalies       | SEO Specialist   | All agents (alert)           | Webhook     |
| Revenue attribution     | All agents       | Dashboard                    | SQL views   |

### Chaining Cron Jobs

When Agent A's output must feed Agent B, use Hermes `context_from`:

```yaml
name: media-buyer-boost-winners
schedule: "0 10 * * *"
context_from:
  - seo-weekly-report      # Pulls in keyword wins
  - social-weekly-report   # Pulls in top organic posts
prompt: |
  Review the SEO and Social reports above. Identify 3-5
  pieces of content or keywords worth boosting with paid
  budget. Create the ad campaigns and return a summary.
```

---

## Client Onboarding Process

### Phase 1: Intake (Manual → Automated)
1. **Discovery call** — client fills standardized intake form
2. **Access provisioning** — client grants OAuth access to all relevant tools:
   - Google (GSC, GA4, Google Ads)
   - Meta (Facebook, Instagram)
   - Microsoft Ads
   - Kit / Beehiiv
   - Ahrefs (shared seat or client-owned)
   - Postiz
3. **Credentials stored** in `~/.hermes/secrets/clients/<slug>/`
4. **Initial audit triggered** — all four agents run baseline reports

### Phase 2: Foundation (Week 1)
| Day | Agent Action                                              |
|-----|-----------------------------------------------------------|
| 1   | SEO runs full site crawl, keyword universe mapped         |
| 2   | Media Buyer audits existing ad accounts, sets benchmarks  |
| 3   | Social Media creates content pillars, schedules week 1    |
| 4   | Email Manager sets up welcome sequence, lead magnets      |
| 5   | Dashboard deployed, client review call                    |

### Phase 3: Ongoing (Week 2+)
- All agents run on their standard cron cadences
- Weekly cross-agent sync (Monday 9am) — agents share findings
- Monthly strategy review delivered to client

---

## Dashboard

### Stack
- **Database:** PostgreSQL (unified analytics store)
- **Visualization:** Metabase or Apache Superset (self-hosted)
- **Data ingestion:** Each agent writes to shared DB tables on completion

### Views

| Dashboard View         | Data Sources                                    | Audience   |
|------------------------|-------------------------------------------------|------------|
| Traffic Overview       | GA4, GSC, Ahrefs rank tracker                   | Client     |
| Paid Performance       | Google Ads, Microsoft Ads, Meta Ads             | Client     |
| Social Growth          | Meta Insights, Postiz analytics                 | Client     |
| Email Health           | Kit/Beehiiv analytics, deliverability           | Client     |
| Unified ROI            | All platforms, revenue attribution              | Client     |
| Agency Ops             | Agent run status, errors, latency               | Internal   |

### Agent → Dashboard Pipeline

Each agent writes a standardized JSON artifact on completion:

```json
{
  "client": "acme-corp",
  "agent": "seo-specialist",
  "run_id": "2026-05-07-08-00-01",
  "metrics": {
    "organic_traffic": 12450,
    "avg_position": 8.3,
    "top_5_keywords": 14,
    "indexed_pages": 892
  },
  "alerts": [
    { "severity": "warn", "message": "3 pages deindexed since yesterday" }
  ],
  "timestamp": "2026-05-07T08:05:00Z"
}
```

A lightweight ingestor (also a cron job) picks these up and inserts into PostgreSQL.

---

## Revenue Model

| Item                 | Amount     | Notes                                |
|----------------------|------------|--------------------------------------|
| One-time setup       | **$5,000** | Covers all 4 agents, onboarding, dashboard |
| Monthly maintenance  | **$0**     | No monthly fee — fully autonomous     |
| Optional add-ons     | TBD        | Custom reporting, extra platforms    |
| Ad spend (pass-through) | Client-managed | Agency optimizes, client pays platforms directly |

### Why No Monthly?
- Agents are autonomous — no human labor per month
- Infrastructure costs (APIs, hosting) are negligible per client
- $5k setup covers: onboarding labor, initial audits, dashboard build, agent configuration
- Scaling is near-zero marginal cost

---

## Project Structure

```
full-stack-agency/
├── AGENTS.md                  # ← This file: master orchestrator
├── agents/
│   ├── seo-specialist/        # SEO agent config + prompts
│   ├── media-buyer/           # Media buyer config + prompts
│   ├── social-media-manager/  # Social agent config + prompts
│   └── email-list-manager/    # Email agent config + prompts
├── dashboard/                 # Metabase/Superset config + SQL views
├── shared/
│   ├── schemas/               # JSON schemas for inter-agent data
│   ├── scripts/               # Shared Python utils
│   └── templates/             # Client report templates
├── clients/                   # Per-client config + data
│   └── <slug>/
│       ├── config.yaml
│       ├── keywords.json
│       └── reports/
├── onboarding/                # Intake forms, access checklists
├── crons/                     # Hermes cron job definitions
└── docs/                      # Internal playbooks
```

---

## Operational Rules

1. **No agent deploys code without review** — all changes go through `patch` + review.
2. **Every run produces an artifact** — stored in `clients/<slug>/reports/` and written to dashboard DB.
3. **Alerts are batched** — agents may not spam. Daily digest only unless critical (site down, budget overspend).
4. **Client data isolation** — each client's tools, data, and reports are fully segmented.
5. **Retry with backoff** — API failures get 3 retries at 30s / 2m / 5m intervals.
6. **Read-only by default** — agents read from tools; changes (ad campaign edits, post publishing) require explicit confirmation in the prompt.

---

## Getting Started (Agency Admin)

```bash
# 1. Clone the repo
cd ~/Developer/full-stack-agency

# 2. Install Hermes cron jobs
hermes cron create --file crons/seo-specialist-daily.yaml
hermes cron create --file crons/seo-specialist-weekly.yaml
hermes cron create --file crons/media-buyer-6h.yaml
hermes cron create --file crons/media-buyer-daily.yaml
hermes cron create --file crons/social-media-daily.yaml
hermes cron create --file crons/social-media-weekly.yaml
hermes cron create --file crons/email-manager-daily.yaml
hermes cron create --file crons/email-manager-weekly.yaml

# 3. Onboard first client
# Fill in clients/<slug>/config.yaml
# Trigger initial audit manually:
hermes cron run seo-specialist-daily --workdir $(pwd)
```

---

## Future Roadmap

- [ ] Slack/Discord integration for internal agency comms
- [ ] Client self-serve portal (white-labeled dashboard)
- [ ] Marketplace for additional agent roles (CRO, PR, Podcast)
- [ ] AI-assisted client acquisition (outbound sales agent)
- [ ] Multi-language content support
