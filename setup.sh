#!/usr/bin/env bash
#
# Full Stack Agency — One-Shot Setup
# ====================================
# Creates virtual environment, installs dependencies,
# scaffolds directory structure, generates Hermes cron templates,
# and prints onboarding instructions.
#
# Usage:
#   chmod +x setup.sh && ./setup.sh
#
# Requirements:
#   - Python 3.10+
#   - Hermes Agent installed (for cron registration)
#   - macOS or Linux

set -euo pipefail

# ── Color helpers ──────────────────────────────────────────────
RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'
BLUE='\033[0;34m'; CYAN='\033[0;36m'; BOLD='\033[1m'; NC='\033[0m'

banner()  { echo -e "${BLUE}${BOLD}==>${NC} ${BOLD}$*${NC}"; }
ok()      { echo -e "  ${GREEN}✔${NC} $*"; }
warn()    { echo -e "  ${YELLOW}⚠${NC}  $*"; }
fail()    { echo -e "  ${RED}✘${NC} $*"; }
step()    { echo -e "\n${CYAN}${BOLD}── Step $1: $2 ──${NC}"; }
info()    { echo -e "  ${BLUE}ℹ${NC}  $*"; }

# ── Resolve paths ──────────────────────────────────────────────
AGENCY_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VENV_DIR="${AGENCY_ROOT}/.venv"
CRONS_DIR="${AGENCY_ROOT}/crons"
HERMES_CRONS_DIR="${HOME}/.hermes/crons"

banner "Full Stack Agency Setup"
echo "Agency root: ${AGENCY_ROOT}"
echo

# ────────────────────────────────────────────────────────────────
# Step 1: Prerequisites check
# ────────────────────────────────────────────────────────────────
step "1" "Checking prerequisites"

# Python
if command -v python3 &>/dev/null; then
    PYTHON="$(command -v python3)"
    PY_VER="$($PYTHON --version 2>&1 | awk '{print $2}')"
    ok "Python found: ${PY_VER} (${PYTHON})"
else
    fail "Python 3 is required. Install from https://python.org or brew install python"
    exit 1
fi

# Check if Hermes CLI is available (non-fatal — warn only)
if command -v hermes &>/dev/null; then
    ok "Hermes CLI detected"
    HERMES_AVAILABLE=true
else
    warn "Hermes CLI not found — cron jobs will be created as files but not registered"
    warn "Install Hermes Agent: https://hermes-agent.nousresearch.com/docs"
    HERMES_AVAILABLE=false
fi

# Check git
if command -v git &>/dev/null; then
    ok "git is available"
else
    warn "git not found — recommended for version control"
fi

# ────────────────────────────────────────────────────────────────
# Step 2: Create Python virtual environment
# ────────────────────────────────────────────────────────────────
step "2" "Setting up Python virtual environment"

if [ -d "${VENV_DIR}" ]; then
    warn "Virtual environment already exists at .venv — skipping creation"
else
    info "Creating virtual environment..."
    $PYTHON -m venv "${VENV_DIR}"
    ok "Virtual environment created at ${VENV_DIR}"
fi

# Activate (source for this script context)
# shellcheck disable=SC1091
source "${VENV_DIR}/bin/activate"
ok "Virtual environment activated"

# Upgrade pip + setuptools
info "Upgrading pip and setuptools..."
pip install --quiet --upgrade pip setuptools wheel
ok "pip upgraded"

# ────────────────────────────────────────────────────────────────
# Step 3: Install project dependencies
# ────────────────────────────────────────────────────────────────
step "3" "Installing Python dependencies"

# ── Google Ads API ──────────────────
info "Installing Google Ads API client..."
pip install --quiet google-ads
ok "google-ads installed"

# ── Google APIs (GSC, GA4, etc.) ───
info "Installing Google API client + auth..."
pip install --quiet google-api-python-client google-auth-oauthlib google-auth-httplib2
ok "google-api-python-client installed"

# ── Google Ads API client (alternate/helper) ──
info "Installing Google Ads API library (legacy + new)..."
pip install --quiet google-ads-api-report-fetcher || warn "google-ads-api-report-fetcher skipped (optional)"

# ── Meta / Facebook Ads API ────────
info "Installing Meta Business SDK..."
pip install --quiet facebook-business || warn "facebook-business SDK skipped (optional)"

# ── Microsoft Ads API ──────────────
info "Installing Bing Ads SDK..."
pip install --quiet bingads || warn "bingads SDK skipped (optional)"

# ── Ahrefs API (no official SDK, use requests) ──
info "Installing HTTP client + data libraries..."
pip install --quiet requests httpx
ok "HTTP clients installed"

# ── Data & utilities ───────────────
pip install --quiet \
    pandas \
    numpy \
    pyyaml \
    python-dotenv \
    click \
    rich \
    tenacity \
    pydantic
ok "Data & utility libraries installed"

# ── Database (PostgreSQL client) ───
pip install --quiet psycopg2-binary sqlalchemy alembic
ok "Database libraries installed"

# ── Async & scheduling ─────────────
pip install --quiet aiohttp anyio
ok "Async libraries installed"

# ── Testing & linting (optional) ───
pip install --quiet pytest pytest-asyncio ruff black mypy 2>/dev/null || true
ok "Dev tools installed (pytest, ruff, black, mypy)"

echo
info "Installation summary:"
pip list --format=columns 2>/dev/null | tail -n +3 | wc -l | xargs echo "  Total packages:"

# ────────────────────────────────────────────────────────────────
# Step 4: Create directory structure
# ────────────────────────────────────────────────────────────────
step "4" "Creating directory structure"

# Agent directories
mkdir -p "${AGENCY_ROOT}/agents/seo-specialist"
mkdir -p "${AGENCY_ROOT}/agents/media-buyer"
mkdir -p "${AGENCY_ROOT}/agents/social-media-manager"
mkdir -p "${AGENCY_ROOT}/agents/email-list-manager"
ok "Agent directories created"

# Dashboard
mkdir -p "${AGENCY_ROOT}/dashboard/sql"
mkdir -p "${AGENCY_ROOT}/dashboard/config"
ok "Dashboard directory created"

# Shared
mkdir -p "${AGENCY_ROOT}/shared/schemas"
mkdir -p "${AGENCY_ROOT}/shared/scripts"
mkdir -p "${AGENCY_ROOT}/shared/templates"
ok "Shared utilities directory created"

# Clients (with example client)
mkdir -p "${AGENCY_ROOT}/clients/_example/reports"
mkdir -p "${AGENCY_ROOT}/clients/_example/data"
ok "Clients directory created"

# Onboarding
mkdir -p "${AGENCY_ROOT}/onboarding"
ok "Onboarding directory created"

# Crons (local copy)
mkdir -p "${AGENCY_ROOT}/crons"
ok "Crons directory created"

# Docs
mkdir -p "${AGENCY_ROOT}/docs"
ok "Docs directory created"

# Logs
mkdir -p "${AGENCY_ROOT}/logs"
ok "Logs directory created"

# Secrets (outside repo — inside ~/.hermes)
mkdir -p "${HOME}/.hermes/secrets/clients"
ok "Secrets directory: ~/.hermes/secrets/clients/"

# ────────────────────────────────────────────────────────────────
# Step 5: Create shared Python utilities
# ────────────────────────────────────────────────────────────────
step "5" "Creating shared utility files"

# ── .env template ──────────────────
cat > "${AGENCY_ROOT}/.env.example" << 'ENVEOF'
# Full Stack Agency — Environment Variables
# Copy this to .env and fill in your values
#   cp .env.example .env

# ── Google APIs (Service Account JSON) ──────────
GOOGLE_APPLICATION_CREDENTIALS=~/.hermes/secrets/google-service-account.json

# ── Google Ads ──────────────────────────────────
GOOGLE_ADS_DEVELOPER_TOKEN=your_developer_token
GOOGLE_ADS_CLIENT_ID=your_client_id
GOOGLE_ADS_CLIENT_SECRET=your_client_secret
GOOGLE_ADS_REFRESH_TOKEN=your_refresh_token
GOOGLE_ADS_LOGIN_CUSTOMER_ID=your_manager_account_id

# ── Meta / Facebook ─────────────────────────────
META_APP_ID=your_app_id
META_APP_SECRET=your_app_secret
META_ACCESS_TOKEN=your_access_token
META_AD_ACCOUNT_ID=act_123456789

# ── Microsoft Ads ───────────────────────────────
MICROSOFT_ADS_CLIENT_ID=your_client_id
MICROSOFT_ADS_CLIENT_SECRET=your_client_secret
MICROSOFT_ADS_DEVELOPER_TOKEN=your_dev_token
MICROSOFT_ADS_REFRESH_TOKEN=your_refresh_token
MICROSOFT_ADS_CUSTOMER_ID=your_customer_id

# ── Ahrefs ──────────────────────────────────────
AHREFS_API_KEY=your_api_key

# ── Kit (ConvertKit) ────────────────────────────
KIT_API_KEY=your_api_key
KIT_API_SECRET=your_api_secret

# ── Beehiiv ─────────────────────────────────────
BEEHIIV_API_KEY=your_api_key
BEEHIIV_PUBLICATION_ID=your_pub_id

# ── Postiz ──────────────────────────────────────
POSTIZ_API_KEY=your_api_key
POSTIZ_BASE_URL=https://app.postiz.com/api

# ── Database (Dashboard) ────────────────────────
DATABASE_URL=postgresql://user:password@localhost:5432/fullstack_agency

# ── Logging ─────────────────────────────────────
LOG_LEVEL=INFO
ENVEOF
ok ".env.example created"

# ── Config loader ─────────────────
cat > "${AGENCY_ROOT}/shared/scripts/config.py" << 'PYEOF'
"""Shared configuration loader for all Full Stack Agency agents."""

import os
import yaml
from pathlib import Path
from dotenv import load_dotenv
from typing import Any

# Load .env from agency root
AGENCY_ROOT = Path(__file__).resolve().parent.parent.parent
load_dotenv(AGENCY_ROOT / ".env")


def get_env(key: str, default: str = "") -> str:
    """Get environment variable with optional default."""
    return os.getenv(key, default)


def load_client_config(slug: str) -> dict[str, Any]:
    """Load a client's config.yaml file."""
    config_path = AGENCY_ROOT / "clients" / slug / "config.yaml"
    if not config_path.exists():
        raise FileNotFoundError(f"Client config not found: {config_path}")
    with open(config_path) as f:
        return yaml.safe_load(f)


def get_secret(client_slug: str, service: str) -> str:
    """Read a secret from ~/.hermes/secrets/clients/<slug>/<service>."""
    secret_path = Path.home() / ".hermes" / "secrets" / "clients" / client_slug / service
    if not secret_path.exists():
        raise FileNotFoundError(f"Secret not found: {secret_path}")
    return secret_path.read_text().strip()
PYEOF
ok "shared/scripts/config.py created"

# ── Dashboard writer ──────────────
cat > "${AGENCY_ROOT}/shared/scripts/dashboard_writer.py" << 'PYEOF'
"""Write agent artifacts to the dashboard PostgreSQL database."""

import json
import os
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

import sqlalchemy as sa
from sqlalchemy import text

from .config import get_env

AGENCY_ROOT = Path(__file__).resolve().parent.parent.parent


def get_engine():
    """Create SQLAlchemy engine from DATABASE_URL env var."""
    db_url = get_env("DATABASE_URL")
    if not db_url:
        raise RuntimeError("DATABASE_URL not set")
    return sa.create_engine(db_url)


def write_artifact(
    client_slug: str,
    agent_name: str,
    run_id: str,
    metrics: dict[str, Any],
    alerts: list[dict[str, str]] | None = None,
) -> None:
    """Write a standardized agent artifact to the database.

    Also saves a JSON copy to clients/<slug>/reports/.
    """
    artifact = {
        "client": client_slug,
        "agent": agent_name,
        "run_id": run_id,
        "metrics": metrics,
        "alerts": alerts or [],
        "timestamp": datetime.now(timezone.utc).isoformat(),
    }

    # Save JSON file
    reports_dir = AGENCY_ROOT / "clients" / client_slug / "reports"
    reports_dir.mkdir(parents=True, exist_ok=True)

    filename = f"{agent_name}-{datetime.now().strftime('%Y-%m-%d-%H%M%S')}.json"
    json_path = reports_dir / filename
    with open(json_path, "w") as f:
        json.dump(artifact, f, indent=2)

    # Write to database (if available)
    try:
        engine = get_engine()
        with engine.connect() as conn:
            conn.execute(
                text("""
                    INSERT INTO agent_artifacts (client, agent, run_id, metrics, alerts, timestamp)
                    VALUES (:client, :agent, :run_id, :metrics, :alerts, :timestamp)
                """),
                {
                    "client": client_slug,
                    "agent": agent_name,
                    "run_id": run_id,
                    "metrics": json.dumps(metrics),
                    "alerts": json.dumps(alerts or []),
                    "timestamp": artifact["timestamp"],
                },
            )
            conn.commit()
    except Exception as e:
        print(f"[WARN] Database write failed (artifact saved to disk): {e}")
PYEOF
ok "shared/scripts/dashboard_writer.py created"

# ── Shared __init__.py ─────────────
touch "${AGENCY_ROOT}/shared/__init__.py"
touch "${AGENCY_ROOT}/shared/scripts/__init__.py"

# ────────────────────────────────────────────────────────────────
# Step 6: Create client template files
# ────────────────────────────────────────────────────────────────
step "6" "Creating client templates"

# ── Example client config ─────────
cat > "${AGENCY_ROOT}/clients/_example/config.yaml" << 'YAMLEOF'
# Example Client Configuration
# Copy to clients/<slug>/config.yaml and customize
#
#   cp -r clients/_example clients/<your-client-slug>

name: Example Client
slug: example-client
website: https://example.com
industry: Technology
timezone: America/New_York
currency: USD

google:
  merchant_id: ""
  ads_customer_id: ""
  ga4_property_id: ""
  gsc_property: "https://example.com/"

meta:
  ad_account_id: ""
  page_id: ""
  instagram_account_id: ""

microsoft:
  customer_id: ""
  account_id: ""

ahrefs:
  project_id: ""

email:
  kit_api_key: ""  # or reference from secrets
  beehiiv_publication_id: ""

social:
  postiz_queue_id: ""

# Budget settings
budget:
  monthly_ad_spend_usd: 5000
  target_cpa_usd: 25.00
  target_roas: 3.0
  max_cpc_usd: 2.50

# Keywords to track
keywords: []

# Competitors
competitors: []
YAMLEOF
ok "clients/_example/config.yaml created"

# ── Onboarding checklist ──────────
cat > "${AGENCY_ROOT}/onboarding/checklist.md" << 'MDEOF'
# Client Onboarding Checklist

## Pre-Setup
- [ ] Discovery call completed
- [ ] Intake form filled and saved
- [ ] Client email confirmed
- [ ] NDA signed (if required)

## Access Provisioning
- [ ] Google Search Console — owner access granted
- [ ] Google Analytics 4 — admin access granted
- [ ] Google Ads — standard access + developer token
- [ ] Meta Business Suite — ad account + page access
- [ ] Microsoft Ads — account access granted
- [ ] Ahrefs — shared seat or API key provided
- [ ] Kit / Beehiiv — API keys shared
- [ ] Postiz — workspace access granted

## Agency Setup
- [ ] Client slug created: `clients/<slug>/`
- [ ] `config.yaml` filled with all platform IDs
- [ ] Secrets stored in `~/.hermes/secrets/clients/<slug>/`
- [ ] Keywords list populated
- [ ] Competitors list populated
- [ ] Budget settings configured

## Agent Initialization
- [ ] SEO Specialist — initial site crawl completed
- [ ] SEO Specialist — keyword universe mapped
- [ ] Media Buyer — existing campaigns audited
- [ ] Social Media Manager — content pillars defined
- [ ] Email List Manager — welcome sequence drafted

## Go-Live
- [ ] Dashboard deployed and tested
- [ ] All cron jobs active
- [ ] Client walkthrough call scheduled
- [ ] Post-go-live check-in (Day 7)
MDEOF
ok "onboarding/checklist.md created"

# ────────────────────────────────────────────────────────────────
# Step 7: Create Hermes cron job templates
# ────────────────────────────────────────────────────────────────
step "7" "Creating Hermes cron job templates"

# ── SEO Daily ──────────────────────
cat > "${CRONS_DIR}/seo-specialist-daily.yaml" << 'YAMLEOF'
# SEO Specialist — Daily Check-in
# Checks ranking movements and GSC anomalies every morning.
name: seo-specialist-daily
schedule: "0 7 * * *"
workdir: /Users/senator/Developer/full-stack-agency
prompt: |
  Run the SEO Specialist daily check-in for all active clients.

  For each client in clients/ (skip _example):
  1. Pull yesterday's GSC query data (clicks, impressions, CTR, avg position).
  2. Compare to 7-day average — flag any queries that dropped > 5 positions.
  3. Check index coverage for new errors or warnings.
  4. Pull keyword ranking data from Ahrefs (if API key configured).
  5. Check Google Analytics 4 for traffic anomalies (+/- 20% vs previous week).
  6. Write artifact to clients/<slug>/reports/ and dashboard DB.
  7. If any critical alerts (site down, major de-indexing), post to agency channel.

  Return a summary per client with key metrics and any alerts.
deliver: local
enabled_toolsets:
  - web
  - terminal
  - file
YAMLEOF
ok "seo-specialist-daily.yaml created"

# ── SEO Weekly ─────────────────────
cat > "${CRONS_DIR}/seo-specialist-weekly.yaml" << 'YAMLEOF'
# SEO Specialist — Weekly Audit
# Full site audit, competitor gap analysis, and strategy refresh.
name: seo-specialist-weekly
schedule: "0 8 * * 1"  # Monday 8am
workdir: /Users/senator/Developer/full-stack-agency
prompt: |
  Run the SEO Specialist weekly audit for all active clients.

  For each client in clients/ (skip _example):
  1. Run full site crawl (Ahrefs or Screaming Frog equivalent via API).
  2. Identify technical SEO issues: broken links, missing meta, slow pages, orphan pages.
  3. Pull competitor keyword gap analysis — keywords competitors rank for that client doesn't.
  4. Generate top 10 keyword opportunities (high volume, low difficulty, high relevance).
  5. Review backlink profile — new links, lost links, toxic links.
  6. Produce content recommendations: pages to create, update, or consolidate.
  7. Compare week-over-week organic traffic trend.
  8. Write full weekly report artifact.
  9. Feed keyword opportunities to Media Buyer for paid amplification.

  Return detailed report per client.
deliver: local
enabled_toolsets:
  - web
  - terminal
  - file
context_from:
  - media-buyer-daily
  - social-media-weekly
YAMLEOF
ok "seo-specialist-weekly.yaml created"

# ── Media Buyer 6h ────────────────
cat > "${CRONS_DIR}/media-buyer-6h.yaml" << 'YAMLEOF'
# Media Buyer — Every 6 Hours
# Budget pacing monitor and CPA anomaly detection.
name: media-buyer-6h
schedule: "0 */6 * * *"
workdir: /Users/senator/Developer/full-stack-agency
prompt: |
  Run the Media Buyer 6-hour budget pacing check for all active clients.

  For each client in clients/ (skip _example):
  1. Pull spend data from Google Ads, Microsoft Ads, Meta Ads for last 6 hours.
  2. Calculate pacing: is spend on track for daily budget? Flag over/under pacing.
  3. Check CPA — any campaigns exceeding target CPA by > 20%?
  4. For flagged campaigns: auto-pause if spend > 2x daily budget AND CPA > 2x target.
  5. Check for delivery issues (disapproved ads, billing problems, low impression share).
  6. Send summary of any interventions taken.

  Be conservative — only auto-pause in clear overspend scenarios. Flag everything else.
deliver: local
enabled_toolsets:
  - web
  - terminal
  - file
YAMLEOF
ok "media-buyer-6h.yaml created"

# ── Media Buyer Daily ─────────────
cat > "${CRONS_DIR}/media-buyer-daily.yaml" << 'YAMLEOF'
# Media Buyer — Daily Check-in
# Creative performance review, audience fatigue detection, and daily optimization.
name: media-buyer-daily
schedule: "0 8 * * *"
workdir: /Users/senator/Developer/full-stack-agency
prompt: |
  Run the Media Buyer daily check-in for all active clients.

  For each client in clients/ (skip _example):
  1. Full previous-day performance review across Google Ads, Microsoft Ads, Meta Ads.
  2. Identify winning creatives (CTR > average + 30%, CPA < target).
  3. Flag ad fatigue: any ad with frequency > 3 and declining CTR — mark for refresh.
  4. Review search query reports — add negative keywords, identify new keyword opportunities.
  5. Check A/B test results — declare winners if statistically significant.
  6. Adjust budgets: shift spend from low-performers to high-performers within daily cap.
  7. Cross-reference with SEO keyword opportunities (from context_from).
  8. Write daily artifact with per-channel ROAS and CPA.

  Return summary with actions taken and recommendations for next day.
deliver: local
enabled_toolsets:
  - web
  - terminal
  - file
YAMLEOF
ok "media-buyer-daily.yaml created"

# ── Social Media Daily ────────────
cat > "${CRONS_DIR}/social-media-daily.yaml" << 'YAMLEOF'
# Social Media Manager — Daily Check-in
# Post publishing and engagement review.
name: social-media-daily
schedule: "0 9 * * *"
workdir: /Users/senator/Developer/full-stack-agency
prompt: |
  Run the Social Media Manager daily check-in for all active clients.

  For each client in clients/ (skip _example):
  1. Check Postiz queue — publish any scheduled posts for today.
  2. Review yesterday's post engagement (likes, comments, shares, saves).
  3. Identify top-performing post — note format, topic, and timing.
  4. Review comments for sentiment — flag any negative/urgent replies needing response.
  5. Check follower growth (net new followers across platforms).
  6. Generate 3 post ideas for tomorrow based on top-performing content.
  7. Write daily artifact.

  Return summary per client with key metrics and tomorrow's content suggestions.
deliver: local
enabled_toolsets:
  - web
  - terminal
  - file
YAMLEOF
ok "social-media-daily.yaml created"

# ── Social Media Weekly ───────────
cat > "${CRONS_DIR}/social-media-weekly.yaml" << 'YAMLEOF'
# Social Media Manager — Weekly Planning
# Content calendar generation and strategy review.
name: social-media-weekly
schedule: "0 10 * * 1"  # Monday 10am
workdir: /Users/senator/Developer/full-stack-agency
prompt: |
  Run the Social Media Manager weekly planning for all active clients.

  For each client in clients/ (skip _example):
  1. Review last week's post performance — rank by engagement rate.
  2. Identify content pillars that performed best.
  3. Analyze best posting times by platform from last 2 weeks of data.
  4. Generate next week's content calendar (7 days, 1-2 posts/day).
  5. For each post: platform, format, topic, hook, suggested copy, image concept.
  6. Queue posts to Postiz for scheduled publishing.
  7. Share top-performing content with Media Buyer for paid boost consideration.
  8. Write weekly artifact.

  Return full content calendar per client.
deliver: local
enabled_toolsets:
  - web
  - terminal
  - file
context_from:
  - seo-specialist-weekly
YAMLEOF
ok "social-media-weekly.yaml created"

# ── Email Manager Daily ───────────
cat > "${CRONS_DIR}/email-manager-daily.yaml" << 'YAMLEOF'
# Email List Manager — Daily Health Check
# Deliverability monitoring and sequence performance.
name: email-manager-daily
schedule: "0 7 * * *"
workdir: /Users/senator/Developer/full-stack-agency
prompt: |
  Run the Email List Manager daily health check for all active clients.

  For each client in clients/ (skip _example):
  1. Check deliverability: spam score, bounce rate, complaint rate (Kit / Beehiiv API).
  2. Verify all active sequences are running without errors.
  3. Monitor new subscriber count vs unsubscribes.
  4. Review yesterday's email sends: open rate, click rate, unsubscribes.
  5. Flag any metrics outside healthy range:
     - Bounce rate > 2%
     - Complaint rate > 0.1%
     - Unsubscribe rate > 0.5%
  6. Check list growth velocity (7-day rolling average).
  7. Write daily artifact.

  Return health summary per client with any deliverability alerts.
deliver: local
enabled_toolsets:
  - web
  - terminal
  - file
YAMLEOF
ok "email-manager-daily.yaml created"

# ── Email Manager Weekly ──────────
cat > "${CRONS_DIR}/email-manager-weekly.yaml" << 'YAMLEOF'
# Email List Manager — Weekly Report
# Sequence optimization, A/B testing results, and growth analysis.
name: email-manager-weekly
schedule: "0 9 * * 1"  # Monday 9am
workdir: /Users/senator/Developer/full-stack-agency
prompt: |
  Run the Email List Manager weekly report for all active clients.

  For each client in clients/ (skip _example):
  1. Full week performance: opens, clicks, conversions, revenue attribution.
  2. A/B test results — declare subject line/content winners.
  3. Sequence performance: which sequences drive most conversions?
  4. List growth: net new subscribers, source breakdown.
  5. Churn analysis: why are people unsubscribing? Patterns?
  6. Segment analysis: which segments engage most/least?
  7. Recommendations: sequences to optimize, segments to target, new automations.
  8. Flag high-intent segments for Media Buyer retargeting.
  9. Write weekly artifact.

  Return full weekly report per client.
deliver: local
enabled_toolsets:
  - web
  - terminal
  - file
context_from:
  - media-buyer-daily
YAMLEOF
ok "email-manager-weekly.yaml created"

# ── Cross-Agent Weekly Sync ───────
cat > "${CRONS_DIR}/agency-weekly-sync.yaml" << 'YAMLEOF'
# Agency Weekly Sync
# Cross-agent knowledge sharing and strategy alignment.
name: agency-weekly-sync
schedule: "0 9 * * 1"  # Monday 9am
workdir: /Users/senator/Developer/full-stack-agency
prompt: |
  Run the weekly cross-agent sync for all active clients.

  Review the outputs from all agents this week:
  1. SEO Specialist: top keyword opportunities, traffic trends.
  2. Media Buyer: winning creatives, channel ROAS, budget allocation.
  3. Social Media Manager: top organic content, audience growth.
  4. Email List Manager: highest-converting sequences, list growth.

  For each client:
  - Identify cross-channel opportunities (e.g., boost SEO keywords with paid, promote viral social posts via email).
  - Flag any conflicting strategies across agents.
  - Produce unified weekly summary for agency ops dashboard.
  - Generate client-ready bullet-point highlights.

  Write consolidated artifact.
deliver: local
enabled_toolsets:
  - web
  - terminal
  - file
context_from:
  - seo-specialist-weekly
  - media-buyer-daily
  - social-media-weekly
  - email-manager-weekly
YAMLEOF
ok "agency-weekly-sync.yaml created"

# ────────────────────────────────────────────────────────────────
# Step 8: Create database schema SQL
# ────────────────────────────────────────────────────────────────
step "8" "Creating database schema"

cat > "${AGENCY_ROOT}/dashboard/sql/001_create_tables.sql" << 'SQLEOF'
-- Full Stack Agency — Database Schema
-- Run against PostgreSQL:
--   psql fullstack_agency < dashboard/sql/001_create_tables.sql

-- Agent artifacts (one row per agent run)
CREATE TABLE IF NOT EXISTS agent_artifacts (
    id              BIGSERIAL PRIMARY KEY,
    client          TEXT NOT NULL,
    agent           TEXT NOT NULL,
    run_id          TEXT NOT NULL,
    metrics         JSONB NOT NULL DEFAULT '{}',
    alerts          JSONB NOT NULL DEFAULT '[]',
    timestamp       TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_artifacts_client_agent
    ON agent_artifacts (client, agent);

CREATE INDEX IF NOT EXISTS idx_artifacts_timestamp
    ON agent_artifacts (timestamp DESC);

-- Client configuration snapshot
CREATE TABLE IF NOT EXISTS clients (
    slug            TEXT PRIMARY KEY,
    name            TEXT NOT NULL,
    config          JSONB NOT NULL DEFAULT '{}',
    status          TEXT NOT NULL DEFAULT 'active',  -- active, paused, churned
    onboarded_at    TIMESTAMPTZ,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Daily metrics rollup (materialized for dashboard speed)
CREATE TABLE IF NOT EXISTS daily_metrics (
    id              BIGSERIAL PRIMARY KEY,
    client          TEXT NOT NULL,
    date            DATE NOT NULL,
    source          TEXT NOT NULL,  -- organic, paid, social, email
    channel         TEXT,           -- google, meta, microsoft, etc.
    impressions     BIGINT DEFAULT 0,
    clicks          BIGINT DEFAULT 0,
    conversions     BIGINT DEFAULT 0,
    spend_usd       NUMERIC(12,2) DEFAULT 0,
    revenue_usd     NUMERIC(12,2) DEFAULT 0,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    UNIQUE (client, date, source, channel)
);

CREATE INDEX IF NOT EXISTS idx_daily_metrics_client_date
    ON daily_metrics (client, date DESC);
SQLEOF
ok "dashboard/sql/001_create_tables.sql created"

# ────────────────────────────────────────────────────────────────
# Step 9: Create .gitignore
# ────────────────────────────────────────────────────────────────
step "9" "Creating .gitignore"

cat > "${AGENCY_ROOT}/.gitignore" << 'GIEOF'
# Python
__pycache__/
*.py[cod]
*.egg-info/
dist/
build/
.venv/
venv/

# Environment
.env
.env.local
.env.*.local

# Secrets (never commit)
*.pem
*.key
*-service-account.json
secrets/

# Client data (may contain PII)
clients/*/reports/
clients/*/data/
!clients/_example/

# IDE
.idea/
.vscode/
*.swp
*.swo
*~

# OS
.DS_Store
Thumbs.db

# Logs
logs/
*.log

# Database
*.db
*.sqlite

# Metabase / Superset local data
dashboard/data/
GIEOF
ok ".gitignore created"

# ────────────────────────────────────────────────────────────────
# Step 10: Optional — Register cron jobs with Hermes
# ────────────────────────────────────────────────────────────────
step "10" "Registering cron jobs"

if [ "$HERMES_AVAILABLE" = true ]; then
    CRON_FILES=(
        "seo-specialist-daily"
        "seo-specialist-weekly"
        "media-buyer-6h"
        "media-buyer-daily"
        "social-media-daily"
        "social-media-weekly"
        "email-manager-daily"
        "email-manager-weekly"
        "agency-weekly-sync"
    )

    info "The following cron jobs can be registered now:"
    for job in "${CRON_FILES[@]}"; do
        echo "    • ${job}"
    done
    echo
    read -r -p "  Would you like to register all cron jobs with Hermes now? [y/N] " RESPONSE

    if [[ "$RESPONSE" =~ ^[Yy] ]]; then
        for job in "${CRON_FILES[@]}"; do
            cronfile="${CRONS_DIR}/${job}.yaml"
            if [ -f "$cronfile" ]; then
                info "Registering ${job}..."
                if hermes cron create --file "$cronfile" 2>/dev/null; then
                    ok "Registered: ${job}"
                else
                    warn "Failed to register ${job} (may already exist)"
                fi
            fi
        done
    else
        info "Skipping auto-registration. Register manually later with:"
        echo ""
        echo "  # In the agency root:"
        for job in "${CRON_FILES[@]}"; do
            echo "  hermes cron create --file crons/${job}.yaml"
        done
    fi
else
    warn "Hermes CLI not available. To register cron jobs later:"
    echo ""
    echo "  # After installing Hermes Agent, run in the agency root:"
    echo "  hermes cron create --file crons/seo-specialist-daily.yaml"
    echo "  hermes cron create --file crons/seo-specialist-weekly.yaml"
    echo "  hermes cron create --file crons/media-buyer-6h.yaml"
    echo "  hermes cron create --file crons/media-buyer-daily.yaml"
    echo "  hermes cron create --file crons/social-media-daily.yaml"
    echo "  hermes cron create --file crons/social-media-weekly.yaml"
    echo "  hermes cron create --file crons/email-manager-daily.yaml"
    echo "  hermes cron create --file crons/email-manager-weekly.yaml"
    echo "  hermes cron create --file crons/agency-weekly-sync.yaml"
fi

# ────────────────────────────────────────────────────────────────
# Final: Done
# ────────────────────────────────────────────────────────────────

# Make shared scripts executable
chmod +x "${AGENCY_ROOT}/shared/scripts/"*.py 2>/dev/null || true

echo
echo -e "${GREEN}${BOLD}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${GREEN}${BOLD}   ✓ Full Stack Agency setup complete!${NC}"
echo -e "${GREEN}${BOLD}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo

cat << 'ONBOARDINGEOF'
📋 ONBOARDING — Next Steps
═══════════════════════════════════════════════════════════════════

1. CONFIGURE ENVIRONMENT
   cp .env.example .env
   # Edit .env with your actual API keys and tokens

2. ONBOARD YOUR FIRST CLIENT
   cp -r clients/_example clients/<your-client-slug>
   # Edit clients/<your-client-slug>/config.yaml
   # Follow onboarding/checklist.md

3. STORE CLIENT SECRETS
   # Place OAuth tokens and API keys in:
   ~/.hermes/secrets/clients/<slug>/

4. SET UP THE DATABASE
   createdb fullstack_agency
   psql fullstack_agency < dashboard/sql/001_create_tables.sql

5. ACTIVATE CRON JOBS
   # Register all cron jobs with Hermes:
   hermes cron create --file crons/seo-specialist-daily.yaml
   hermes cron create --file crons/seo-specialist-weekly.yaml
   hermes cron create --file crons/media-buyer-6h.yaml
   hermes cron create --file crons/media-buyer-daily.yaml
   hermes cron create --file crons/social-media-daily.yaml
   hermes cron create --file crons/social-media-weekly.yaml
   hermes cron create --file crons/email-manager-daily.yaml
   hermes cron create --file crons/email-manager-weekly.yaml
   hermes cron create --file crons/agency-weekly-sync.yaml

6. TRIGGER INITIAL AUDIT (after client is configured)
   hermes cron run seo-specialist-daily --workdir $(pwd)

═══════════════════════════════════════════════════════════════════
💡 ACTIVATE VENV:  source .venv/bin/activate
📁 AGENCY ROOT:    ${AGENCY_ROOT}
🕐 CRON JOBS:      ${CRONS_DIR}/
🔐 SECRETS:        ~/.hermes/secrets/clients/
═══════════════════════════════════════════════════════════════════
ONBOARDINGEOF
