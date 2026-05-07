# Full Stack Agency

> **AI Marketing Agency in a Box** — Install once, sell repeatedly. $5,000 setup fee. No monthly retainers.

An autonomous 4-agent marketing system powered by Hermes AI. Each agent connects to real client tools, runs campaigns, and relentlessly optimizes to hit CPA/CAC targets. Clients get an entire agency that works while they sleep.

---

## What It Does

| Agent | Tools | Delivers |
|---|---|---|
| **SEO Specialist** | Search Console, Ahrefs, GA4 | Rankings, content briefs, traffic growth |
| **Media Buyer** | Google Ads, Microsoft Ads | Campaigns, ROAS, CPA optimization |
| **Social Media Manager** | Postiz, Meta Graph API | Content calendars, engagement, growth |
| **Email List Manager** | Kit (ConvertKit), Beehiiv | Newsletters, automations, list growth |

All 4 agents feed data into a unified dashboard. The orchestrator coordinates everything via Hermes cron jobs.

---

## Install

```bash
git clone https://github.com/Senatorpablo/full-stack-agency.git
cd full-stack-agency
bash setup.sh
```

**Requirements:** Python 3.10+, Hermes Agent, git

The setup script handles:
- Virtual environment + all dependencies
- Directory scaffolding
- Cron job templates
- Client onboarding templates

---

## Architecture

```
full-stack-agency/
├── AGENTS.md              # Master orchestrator blueprint
├── README.md              # You are here
├── setup.sh               # One-shot install script
├── agents/
│   ├── seo/SKILL.md       # SEO agent workflows
│   ├── media-buyer/SKILL.md   # Paid ads agent
│   ├── social/SKILL.md    # Social media agent
│   └── email/SKILL.md     # Email marketing agent
├── skills/                # Hermes-compatible skill files
├── scripts/               # Utility scripts
├── templates/             # Client templates
└── clients/               # Per-client data (gitignored)
```

---

## How to Sell

1. **Demo it** — record a 90-second video of agents running live
2. **Show results** — real metrics from a test client account
3. **Close** — $5,000 one-time setup. No monthly fees.

The client gets an agency that costs less than one junior hire and never calls in sick.

---

## Revenue Model

- **Setup fee:** $5,000 (one-time)
- **No retainer** — the AI does the work
- **Client pays ad spend directly** through their own accounts
- **Target:** 4 clients/month = $240,000/year

---

## Stack

Hermes Agent · Python 3.10+ · Google Ads API · Meta Graph API · Microsoft Ads API · Postiz · Kit/ConvertKit · Beehiiv · Search Console · Ahrefs · GA4 · PostgreSQL · Metabase

---

Built by **Prestige Group**
