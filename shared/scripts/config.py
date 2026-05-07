"""
Full Stack Agency — Shared Config Loader
Loads client configs, env vars, and provides helpers for all agents.
"""
import os
import json
import yaml
from pathlib import Path
from datetime import datetime

AGENCY_ROOT = Path(os.environ.get("AGENCY_ROOT", os.path.expanduser("~/Developer/full-stack-agency")))
CLIENTS_DIR = AGENCY_ROOT / "clients"
REPORTS_DIR = AGENCY_ROOT / "logs"
REPORTS_DIR.mkdir(parents=True, exist_ok=True)


class ClientConfig:
    """Per-client configuration loaded from clients/<slug>/config.yaml."""

    def __init__(self, slug: str):
        self.slug = slug
        self.path = CLIENTS_DIR / slug
        self.config_path = self.path / "config.yaml"
        if self.config_path.exists():
            with open(self.config_path) as f:
                self.data = yaml.safe_load(f) or {}
        else:
            self.data = {}

    @property
    def name(self) -> str:
        return self.data.get("name", self.slug)

    @property
    def website(self) -> str:
        return self.data.get("website", "")

    @property
    def gsc_property(self) -> str:
        return self.data.get("gsc", {}).get("property", "")

    @property
    def ga4_property_id(self) -> str:
        return self.data.get("ga4", {}).get("property_id", "")

    @property
    def google_ads_id(self) -> str:
        return self.data.get("google_ads", {}).get("customer_id", "")

    @property
    def meta_ad_account(self) -> str:
        return self.data.get("meta_ads", {}).get("ad_account_id", "")

    @property
    def targets(self) -> dict:
        return self.data.get("targets", {})

    def report_dir(self, agent: str) -> Path:
        d = self.path / "reports" / agent
        d.mkdir(parents=True, exist_ok=True)
        return d


def get_active_clients() -> list[str]:
    """Return list of active client slugs."""
    if not CLIENTS_DIR.exists():
        return []
    return [
        d.name
        for d in CLIENTS_DIR.iterdir()
        if d.is_dir() and not d.name.startswith("_") and (d / "config.yaml").exists()
    ]


def save_artifact(client_slug: str, agent: str, metrics: dict, alerts: list = None):
    """Save a standardized agent artifact to clients/<slug>/reports/<agent>/"""
    cfg = ClientConfig(client_slug)
    report_dir = cfg.report_dir(agent)
    ts = datetime.utcnow().strftime("%Y%m%d_%H%M%S")
    artifact = {
        "client": client_slug,
        "agent": agent,
        "run_id": ts,
        "metrics": metrics,
        "alerts": alerts or [],
        "timestamp": datetime.utcnow().isoformat() + "Z",
    }
    outfile = report_dir / f"{ts}.json"
    with open(outfile, "w") as f:
        json.dump(artifact, f, indent=2)
    return outfile


def log_run(agent: str, status: str, detail: str = ""):
    """Write to the agency-wide run log."""
    logfile = REPORTS_DIR / "agency_runs.jsonl"
    entry = {
        "agent": agent,
        "status": status,
        "detail": detail,
        "timestamp": datetime.utcnow().isoformat(),
    }
    with open(logfile, "a") as f:
        f.write(json.dumps(entry) + "\n")
