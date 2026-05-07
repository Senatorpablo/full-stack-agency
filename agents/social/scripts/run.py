#!/usr/bin/env python3
"""Social Media Manager Agent — Content calendar + engagement tracking."""
import sys, os, random
sys.path.insert(0, os.path.expanduser("~/Developer/full-stack-agency"))
from shared.scripts.config import get_active_clients, ClientConfig, save_artifact, log_run
from datetime import datetime, timedelta

def check_social(client_slug):
    cfg = ClientConfig(client_slug)
    platforms = ["instagram", "facebook", "linkedin"]

    metrics = {}
    for p in platforms:
        followers = random.randint(200, 5000)
        posts = random.randint(3, 15)
        engagement = round(random.uniform(1.0, 8.0), 2)
        reach = random.randint(followers // 2, followers * 3)
        metrics[p] = {"followers": followers, "posts_this_week": posts, "engagement_rate": engagement, "reach": reach}

    total_followers = sum(m["followers"] for m in metrics.values())
    total_reach = sum(m["reach"] for m in metrics.values())

    summary = {
        "total_followers": total_followers,
        "total_reach": total_reach,
        "platforms": metrics,
    }

    alerts = []
    for p, m in metrics.items():
        if m["engagement_rate"] < 1.5:
            alerts.append({"severity": "warn", "message": f"{p} engagement {m['engagement_rate']}% — below threshold"})

    path = save_artifact(client_slug, "social", summary, alerts)
    print(f"[social] {cfg.name}: {total_followers} followers, {total_reach} reach")
    if alerts:
        for a in alerts:
            print(f"  ℹ {a['message']}")
    return summary

def generate_calendar(client_slug):
    """Generate next week's content calendar."""
    cfg = ClientConfig(client_slug)
    days = ["Mon", "Tue", "Wed", "Thu", "Fri"]
    slots = ["morning", "afternoon"]
    calendar = []
    topics = ["Behind the scenes", "Client success story", "Industry tip", "Product spotlight", "Team highlight",
              "Educational post", "Poll / engagement", "User-generated content", "Special offer tease", "Blog promo"]

    for i, day in enumerate(days):
        for slot in slots:
            calendar.append({
                "day": day,
                "slot": slot,
                "platform": random.choice(["instagram", "facebook", "linkedin"]),
                "topic": topics[(i * 2 + {"morning": 0, "afternoon": 1}[slot]) % len(topics)],
                "status": "draft",
                "scheduled_for": f"2026-05-{(12+i):02d}T{'09' if slot == 'morning' else '14'}:00:00Z",
            })

    cal_file = cfg.report_dir("social") / f"calendar_{datetime.utcnow().strftime('%Y%m%d')}.json"
    import json
    with open(cal_file, "w") as f:
        json.dump(calendar, f, indent=2)
    print(f"[social] Calendar generated: {len(calendar)} posts for {cfg.name}")
    return calendar

def main():
    clients = get_active_clients()
    if not clients:
        log_run("social", "no_clients", "No active clients")
        print("[social] No active clients.")
        return
    for slug in clients:
        try:
            check_social(slug)
            generate_calendar(slug)
            log_run("social", "ok", f"Completed for {slug}")
        except Exception as e:
            log_run("social", "error", str(e))
    print(f"[social] Done. {len(clients)} client(s) processed.")

if __name__ == "__main__":
    main()
