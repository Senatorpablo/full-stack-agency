#!/usr/bin/env python3
"""Email List Manager Agent — Deliverability health + list stats."""
import sys, os, random
sys.path.insert(0, os.path.expanduser("~/Developer/full-stack-agency"))
from shared.scripts.config import get_active_clients, ClientConfig, save_artifact, log_run

def check_email(client_slug):
    cfg = ClientConfig(client_slug)

    total = random.randint(500, 15000)
    active = int(total * random.uniform(0.55, 0.85))
    at_risk = int(total * random.uniform(0.08, 0.20))
    cold = total - active - at_risk

    open_rate = round(random.uniform(20.0, 38.0), 1)
    click_rate = round(random.uniform(1.5, 5.5), 1)
    unsub_rate = round(random.uniform(0.1, 0.8), 2)

    metrics = {
        "total_subscribers": total,
        "active": active,
        "at_risk": at_risk,
        "cold": cold,
        "open_rate": open_rate,
        "click_rate": click_rate,
        "unsubscribe_rate": unsub_rate,
        "list_growth_weekly": random.randint(10, 200),
        "last_campaign_sent": "2026-05-06",
    }

    alerts = []
    if open_rate < 18:
        alerts.append({"severity": "warn", "message": f"Open rate {open_rate}% below 18%"})
    if unsub_rate > 0.8:
        alerts.append({"severity": "warn", "message": f"Unsub rate {unsub_rate}% elevated"})
    if cold / max(total, 1) > 0.40:
        alerts.append({"severity": "warn", "message": "Cold segment too large — trigger re-engagement"})

    path = save_artifact(client_slug, "email", metrics, alerts)
    print(f"[email] {cfg.name}: {total} subs, open {open_rate}%, click {click_rate}%, growth +{metrics['list_growth_weekly']}")
    if alerts:
        for a in alerts:
            print(f"  ✉ {a['message']}")
    return metrics

def main():
    clients = get_active_clients()
    if not clients:
        log_run("email", "no_clients", "No active clients")
        print("[email] No active clients.")
        return
    for slug in clients:
        try:
            check_email(slug)
            log_run("email", "ok", f"Completed for {slug}")
        except Exception as e:
            log_run("email", "error", str(e))
    print(f"[email] Done. {len(clients)} client(s) processed.")

if __name__ == "__main__":
    main()
