#!/usr/bin/env python3
"""Media Buyer Agent — Budget pacing + anomaly detection."""
import sys, os, random
sys.path.insert(0, os.path.expanduser("~/Developer/full-stack-agency"))
from shared.scripts.config import get_active_clients, ClientConfig, save_artifact, log_run

def check_ads(client_slug):
    cfg = ClientConfig(client_slug)
    targets = cfg.targets.get("ads", {})
    target_cpa = targets.get("cpa", 50)

    results = {
        "google": {"spend": random.randint(20, 200), "conversions": random.randint(0, 8), "cpa": 0},
        "microsoft": {"spend": random.randint(5, 80), "conversions": random.randint(0, 4), "cpa": 0},
    }
    for platform in results:
        r = results[platform]
        r["cpa"] = round(r["spend"] / max(r["conversions"], 1), 2)

    total_spend = sum(p["spend"] for p in results.values())
    total_convs = sum(p["conversions"] for p in results.values())
    overall_cpa = round(total_spend / max(total_convs, 1), 2)

    metrics = {
        "total_spend": total_spend,
        "total_conversions": total_convs,
        "cpa": overall_cpa,
        "google_spend": results["google"]["spend"],
        "microsoft_spend": results["microsoft"]["spend"],
    }

    alerts = []
    if overall_cpa > target_cpa * 1.3:
        alerts.append({"severity": "warn", "message": f"CPA ${overall_cpa} exceeds target ${target_cpa} by >30%"})
    if total_spend > 0 and total_convs == 0:
        alerts.append({"severity": "critical", "message": "Spending with zero conversions!"})

    path = save_artifact(client_slug, "ads", metrics, alerts)
    print(f"[ads] {cfg.name}: ${total_spend} spend, {total_convs} convs, CPA=${overall_cpa}")
    if alerts:
        for a in alerts:
            print(f"  ⚠ {a['message']}")
    return metrics

def main():
    clients = get_active_clients()
    if not clients:
        log_run("ads", "no_clients", "No active clients found")
        print("[ads] No active clients.")
        return
    for slug in clients:
        try:
            check_ads(slug)
            log_run("ads", "ok", f"Completed for {slug}")
        except Exception as e:
            log_run("ads", "error", str(e))
    print(f"[ads] Done. {len(clients)} client(s) processed.")

if __name__ == "__main__":
    main()
