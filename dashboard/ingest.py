#!/usr/bin/env python3
"""Full Stack Agency — Dashboard ingest pipeline. Aggregates all agent artifacts into a unified view."""
import sys, os, json, glob
from pathlib import Path
from datetime import datetime
from collections import defaultdict

AGENCY_ROOT = Path(os.environ.get("AGENCY_ROOT", os.path.expanduser("~/Developer/full-stack-agency")))
CLIENTS_DIR = AGENCY_ROOT / "clients"
DASHBOARD_DIR = AGENCY_ROOT / "dashboard" / "data"
DASHBOARD_DIR.mkdir(parents=True, exist_ok=True)

def collect_artifacts():
    """Scan all clients and collect latest artifacts from each agent."""
    data = defaultdict(lambda: defaultdict(dict))
    today = datetime.utcnow().strftime("%Y%m%d")

    for client_dir in CLIENTS_DIR.iterdir():
        if not client_dir.is_dir() or client_dir.name.startswith("_"):
            continue
        slug = client_dir.name
        reports_dir = client_dir / "reports"
        if not reports_dir.exists():
            continue

        for agent_dir in reports_dir.iterdir():
            if not agent_dir.is_dir():
                continue
            agent = agent_dir.name
            artifacts = sorted(agent_dir.glob("*.json"))
            # Pick the latest artifact that has 'metrics' (skip calendars etc)
            agent_data = None
            for art_file in reversed(artifacts):
                with open(art_file) as f:
                    try:
                        candidate = json.load(f)
                        if isinstance(candidate, dict) and "metrics" in candidate:
                            agent_data = candidate
                            break
                    except json.JSONDecodeError:
                        continue
            if agent_data:
                data[slug][agent] = agent_data

    return data

def build_overview(data):
    """Produce unified overview JSON for the dashboard."""
    overview = {
        "generated_at": datetime.utcnow().isoformat() + "Z",
        "clients": {},
        "agency_summary": {
            "total_clients": len(data),
            "total_organic_traffic": 0,
            "total_ad_spend": 0,
            "total_conversions": 0,
            "total_followers": 0,
            "total_subscribers": 0,
            "alerts": [],
        },
    }

    for slug, agents in data.items():
        client_view = {"slug": slug, "alerts": []}

        seo = agents.get("seo", {}).get("metrics", {})
        ads = agents.get("ads", {}).get("metrics", {})
        social = agents.get("social", {}).get("metrics", {})
        email = agents.get("email", {}).get("metrics", {})

        client_view["seo"] = {"traffic": seo.get("organic_traffic", 0), "position": seo.get("avg_position", 0)}
        client_view["ads"] = {"spend": ads.get("total_spend", 0), "conversions": ads.get("total_conversions", 0), "cpa": ads.get("cpa", 0)}
        client_view["social"] = {"followers": social.get("total_followers", 0), "reach": social.get("total_reach", 0)}
        client_view["email"] = {"subscribers": email.get("total_subscribers", 0), "open_rate": email.get("open_rate", 0), "click_rate": email.get("click_rate", 0)}

        for agent_name in agents:
            for a in agents[agent_name].get("alerts", []):
                client_view["alerts"].append({"agent": agent_name, **a})
                overview["agency_summary"]["alerts"].append({"client": slug, "agent": agent_name, **a})

        overview["agency_summary"]["total_organic_traffic"] += seo.get("organic_traffic", 0)
        overview["agency_summary"]["total_ad_spend"] += ads.get("total_spend", 0)
        overview["agency_summary"]["total_conversions"] += ads.get("total_conversions", 0)
        overview["agency_summary"]["total_followers"] += social.get("total_followers", 0)
        overview["agency_summary"]["total_subscribers"] += email.get("total_subscribers", 0)

        overview["clients"][slug] = client_view

    return overview

def main():
    data = collect_artifacts()
    overview = build_overview(data)

    ts = datetime.utcnow().strftime("%Y%m%d_%H%M%S")
    outfile = DASHBOARD_DIR / f"overview_{ts}.json"
    with open(outfile, "w") as f:
        json.dump(overview, f, indent=2)

    print(f"[dashboard] Overview saved: {outfile}")
    print(f"  Clients: {overview['agency_summary']['total_clients']}")
    print(f"  Traffic: {overview['agency_summary']['total_organic_traffic']}")
    print(f"  Ad Spend: ${overview['agency_summary']['total_ad_spend']}")
    print(f"  Alerts: {len(overview['agency_summary']['alerts'])}")

    # Print alert summary
    for alert in overview["agency_summary"]["alerts"]:
        print(f"  ⚠ [{alert['client']}/{alert['agent']}] {alert['message']}")

if __name__ == "__main__":
    main()
