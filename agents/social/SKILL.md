---
name: social-media-manager
description: Use when the orchestrator delegates organic social media management — content calendar creation, AI-powered post/caption generation, scheduling via Postiz, publishing through Meta Graph API (Instagram/Facebook), engagement tracking, best-post analysis, and weekly growth reporting. Connects to Postiz and Meta Business API to automate end-to-end social presence for client properties.
version: 1.0.0
author: Social Media Manager Agent
license: MIT
metadata:
  hermes:
    tags: [social-media, agent, postiz, meta-api, instagram, facebook, content-calendar, engagement, analytics, scheduling]
    related_skills: [seo-specialist-agent, media-buyer]
---

# Social Media Manager Agent

Agent responsible for end-to-end organic social media management — content planning, AI-assisted creation, scheduling, publishing, and performance analysis for client accounts across Instagram and Facebook.

## Overview

The Social Media Manager connects to two core platforms — Postiz (social scheduling and queue management) and the Meta Graph API (Instagram + Facebook publishing and insights) — to automate the full social media lifecycle. It generates AI-powered captions and post copy, schedules content into optimal time slots, publishes to live accounts, tracks engagement metrics (likes, comments, shares, saves, reach), identifies top-performing content, and delivers weekly growth reports to the orchestrator.

## When to Use

- Orchestrator delegates content calendar generation for a client
- AI-powered captions and post copy need to be generated for a batch of content
- Posts need scheduling into Postiz queues for Instagram and/or Facebook
- Publishing live posts via Meta Graph API (images, carousels, reels metadata)
- Tracking engagement metrics for published posts (likes, comments, shares, saves, impressions, reach)
- Analysing which content types and topics perform best
- Generating a weekly social growth report with follower delta, engagement rate, top posts
- Diagnosing engagement drops or audience growth plateaus
- Repurposing top-performing organic content for paid amplification (handoff to Media Buyer)

Do NOT use for:
- Direct client communication — reports go to orchestrator, not clients
- Paid social / Meta Ads campaigns — delegate to the Media Buyer agent
- SEO content strategy — delegate to the SEO Specialist agent
- Email marketing — delegate to the Email List Manager agent
- Responding to individual comments/DMs (future scope — currently report-only)

## Data Sources & APIs

### 1. Postiz API

Postiz is the content scheduling and queue management platform. All posts are created and queued here before publishing. Use the Postiz REST API for:

- **Content queues**: create, read, update, delete queued posts
- **Calendar views**: retrieve scheduled content by date range
- **Platform channel management**: link/delink Instagram and Facebook accounts
- **Tag and category management**: organise content by campaign, pillar, or theme

**Python helper:**

```python
import requests

POSTIZ_BASE = "https://api.postiz.com/v1"

def postiz_request(endpoint: str, api_key: str, method: str = "GET", data: dict = None):
    """Generic Postiz API request."""
    url = f"{POSTIZ_BASE}/{endpoint}"
    headers = {
        "Authorization": f"Bearer {api_key}",
        "Content-Type": "application/json",
        "Accept": "application/json"
    }
    resp = requests.request(method, url, headers=headers, json=data, timeout=30)
    resp.raise_for_status()
    return resp.json()

# Key endpoints:
# GET    /queues                          — list all content queues
# POST   /queues                          — create a new queue
# GET    /queues/{queue_id}/posts         — list scheduled posts in a queue
# POST   /queues/{queue_id}/posts         — schedule a new post
# PUT    /posts/{post_id}                 — update a scheduled post
# DELETE /posts/{post_id}                 — remove a scheduled post
# GET    /calendar?start=YYYY-MM-DD&end=YYYY-MM-DD  — calendar view
# GET    /channels                        — list connected social accounts
# POST   /posts/{post_id}/publish-now     — immediate publish (bypass schedule)
```

**API key path**: `agents/social/credentials/postiz-api-key.txt` — a plain text file with the Postiz API key.

### 2. Meta Graph API (Instagram + Facebook)

Use the Meta Graph API (v19.0+) for publishing content and pulling insights. Requires a Meta Business App with `instagram_basic`, `instagram_content_publish`, `instagram_manage_insights`, `pages_read_engagement`, and `pages_manage_posts` permissions.

**Capabilities by platform:**

| Capability              | Instagram                              | Facebook Page                          |
|-------------------------|----------------------------------------|----------------------------------------|
| Publish image post      | `/{ig-user-id}/media` + `/media_publish` | `/{page-id}/photos`                  |
| Publish carousel        | `/{ig-user-id}/media` (children param) | `/{page-id}/feed` (attached_media)    |
| Publish video/reel      | `/{ig-user-id}/media` (media_type=REELS)| `/{page-id}/videos`                  |
| Post insights           | `/{ig-media-id}/insights`              | `/{post-id}/insights`                 |
| Account insights        | `/{ig-user-id}/insights`               | `/{page-id}/insights`                 |
| Audience demographics   | `/{ig-user-id}/insights` (metric=audience_*) | `/{page-id}/insights`           |
| Comments (read)         | `/{ig-media-id}/comments`              | `/{post-id}/comments`                 |

**Python helper:**

```python
import requests

META_BASE = "https://graph.facebook.com/v19.0"

def meta_request(endpoint: str, access_token: str, method: str = "GET",
                 params: dict = None, data: dict = None):
    """Generic Meta Graph API request."""
    if params is None:
        params = {}
    params["access_token"] = access_token
    url = f"{META_BASE}/{endpoint}"
    resp = requests.request(method, url, params=params, json=data, timeout=60)
    resp.raise_for_status()
    return resp.json()

def publish_instagram_image(ig_user_id: str, image_url: str, caption: str,
                            access_token: str) -> dict:
    """Publish a single image to Instagram via Graph API (two-step)."""
    # Step 1: Create media container
    container = meta_request(
        f"{ig_user_id}/media",
        access_token,
        method="POST",
        data={
            "image_url": image_url,
            "caption": caption
        }
    )
    creation_id = container["id"]

    # Step 2: Publish the container
    result = meta_request(
        f"{ig_user_id}/media_publish",
        access_token,
        method="POST",
        data={"creation_id": creation_id}
    )
    return result

def fetch_post_insights(media_id: str, access_token: str,
                        metrics: list = None) -> dict:
    """Pull insight metrics for a specific Instagram/Facebook post."""
    if metrics is None:
        metrics = ["engagement", "impressions", "reach", "likes", "comments", "shares", "saved"]
    metric_str = ",".join(metrics)
    return meta_request(f"{media_id}/insights", access_token,
                        params={"metric": metric_str})

def fetch_account_insights(ig_user_id: str, access_token: str,
                           period: str = "day",
                           metrics: list = None) -> dict:
    """Pull account-level Instagram insights."""
    if metrics is None:
        metrics = ["impressions", "reach", "profile_views",
                   "follower_count", "email_contacts", "phone_call_clicks"]
    metric_str = ",".join(metrics)
    return meta_request(
        f"{ig_user_id}/insights",
        access_token,
        params={"metric": metric_str, "period": period}
    )
```

**Credentials**: Meta long-lived access token stored in `agents/social/credentials/meta-access-token.txt`. IG User ID and Facebook Page ID stored in `agents/social/credentials/meta-account-ids.json`:

```json
{
  "instagram": {
    "account_name": "@clienthandle",
    "ig_user_id": "17841400000000000"
  },
  "facebook": {
    "page_name": "ClientPage",
    "page_id": "123456789012345"
  }
}
```

Token refresh: Long-lived tokens expire after 60 days. The agent should check token validity on startup and alert the orchestrator if refresh is needed (the token can be programmatically refreshed via `GET /oauth/access_token?grant_type=fb_exchange_token` using the app secret).

## Core Workflows

### Workflow 1: AI-Powered Content Calendar Generation

**Trigger**: Orchestrator requests a content calendar for a client (usually weekly).

Steps:
1. Load client brand profile from `clients/<client-name>/social/brand-profile.json` (voice, tone, content pillars, hashtag sets, target audience)
2. Pull last 30 days of engagement data via Meta API to identify top-performing content themes and formats
3. Pull any content briefs or keyword insights shared by SEO Specialist from `clients/<client-name>/briefs/`
4. Generate a week of content covering:
   - **Post count**: typically 5-7 Instagram posts + 3-5 Facebook posts per week
   - **Content pillars**: mix of educational, entertaining, promotional, behind-the-scenes, UGC/community
   - **Format mix**: single image, carousel, reel (Instagram); image, link, video (Facebook)
   - **AI caption generation**: each post gets a caption written in the brand voice with relevant hashtags, emoji where appropriate, and a CTA
   - **Best time slots**: derived from audience activity data (default: 12pm and 6pm in account timezone)
5. Produce calendar document:

```markdown
# Content Calendar — <Client Name> — Week of <YYYY-MM-DD>

| Day       | Platform   | Format     | Pillar        | Topic / Hook                    | Best Time | Status |
|-----------|------------|------------|---------------|---------------------------------|-----------|--------|
| Mon       | Instagram  | Reel       | Educational   | "3 mistakes killing your X"     | 12:00 PM  | Draft  |
| Mon       | Instagram  | Carousel   | Educational   | "The ultimate guide to Y"       | 6:00 PM   | Draft  |
| Tue       | Facebook   | Link       | Promotional   | Blog post: "Why Z matters"      | 1:00 PM   | Draft  |
| ...       |            |            |               |                                 |           |        |
```

6. Save calendar to `clients/<client-name>/social/calendars/calendar-<YYYY-MM-DD>.md`
7. Return calendar summary to orchestrator with estimated reach and engagement projections

### Workflow 2: Post Creation, Caption Generation & Scheduling

**Trigger**: After calendar approval, or orchestrator requests specific posts.

Steps:
1. For each post slot in the calendar:
   a. Generate the caption using the brand voice profile (tone, length, hashtag strategy, CTA style)
   b. If an image is needed, describe the visual concept for the creative team or generate via AI image tool — reference the asset in `clients/<client-name>/social/assets/`
   c. Build the Postiz payload:

```python
post_payload = {
    "queue_id": "<queue-id>",
    "platform": "instagram",       # or "facebook"
    "content_type": "carousel",    # single_image, carousel, reel, link, video
    "caption": "Full caption text with #hashtags...",
    "media_urls": [
        "https://cdn.client.com/social/asset-1.jpg",
        "https://cdn.client.com/social/asset-2.jpg"
    ],
    "scheduled_at": "2026-05-12T12:00:00+01:00",
    "tags": ["educational", "pillar-a"],
    "first_comment": "Drop your questions below 👇",  # optional
    "location": {"name": "London, United Kingdom"}    # optional
}

postiz_request(f"queues/{queue_id}/posts", api_key, method="POST", data=post_payload)
```

   d. Repeat for each post in the calendar
2. Verify all posts appear in the Postiz queue (GET queue posts, count matches)
3. Save post manifest to `clients/<client-name>/social/posts/post-manifest-<YYYY-MM-DD>.json` with all post IDs for later metric tracking
4. Return scheduling confirmation to orchestrator: "N posts scheduled for <client> across Instagram (N) and Facebook (N)"

**Caption generation guidelines:**

- **Hook**: First line must grab attention in under 3 seconds
- **Body**: 2-3 paragraphs max, scannable with line breaks
- **Hashtags**: 5-10 relevant hashtags, mix of broad and niche, appended at end or in first comment
- **CTA**: One clear call to action (comment, save, share, link in bio, DM)
- **Voice**: Match the client's documented brand voice exactly
- **Emoji**: Use sparingly, aligned to brand (corporate clients: minimal; lifestyle brands: moderate)
- **Character limits**: Instagram caption max 2,200 chars (aim for 150-400 optimal); Facebook has no hard limit but keep under 500 for engagement

### Workflow 3: Daily Engagement Tracking

**Trigger**: Daily cron (or on-demand from orchestrator).

Steps:
1. Load the most recent post manifest from `clients/<client-name>/social/posts/post-manifest-<YYYY-MM-DD>.json`
2. For each published post (posts with a `meta_media_id` field), pull insights:
   ```python
   insights = fetch_post_insights(media_id, access_token)
   # Returns: {likes, comments, shares, saved, impressions, reach, engagement}
   ```
3. Calculate derived metrics:
   - **Engagement rate** = (likes + comments + shares + saves) / reach × 100
   - **Save rate** = saves / reach × 100
   - **Comment sentiment**: positive / neutral / negative (AI-classified)
4. Append daily snapshot to `clients/<client-name>/social/metrics/daily-<YYYY-MM-DD>.json`:

```json
{
  "date": "2026-05-12",
  "posts_tracked": 5,
  "total_reach": 45200,
  "total_impressions": 58700,
  "total_engagement": 2340,
  "avg_engagement_rate": 5.17,
  "new_followers": 34,
  "posts": [
    {
      "post_id": "abc123",
      "platform": "instagram",
      "likes": 420,
      "comments": 28,
      "shares": 15,
      "saves": 72,
      "reach": 8500,
      "impressions": 11200,
      "engagement_rate": 6.29
    }
  ]
}
```
4. Flag any anomaly: post with engagement rate >2× account average (potential viral) or <50% account average (underperforming)
5. Save updated manifest with fresh metrics
6. Alert orchestrator if viral post detected (so Media Buyer can amplify)

### Workflow 4: Best-Performing Content Analysis

**Trigger**: Weekly (Fridays) or on-demand from orchestrator.

Steps:
1. Aggregate all daily metric files from the past 7-30 days
2. Rank posts by engagement rate (primary) and absolute engagement count (secondary)
3. Cluster top performers by:
   - **Format**: single image vs carousel vs reel vs link post
   - **Content pillar**: educational, entertaining, promotional, BTS, UGC
   - **Topic/theme**: extract common themes from captions
   - **Day & time**: which day/time slots deliver highest engagement
   - **Hashtag clusters**: which hashtag sets correlate with higher reach
4. Identify patterns:
   - "Carousels outperform single images by 2.3× engagement rate"
   - "Educational content posted Tuesdays at 12pm drives most saves"
   - "Reels under 30 seconds get 40% more reach than longer reels"
   - "#ClientNiche + #MicroNiche combo drives 25% of explore reach"
5. Produce analysis report:

```markdown
# Best Performing Content — <Client Name> — <Date Range>

## Top 5 Posts
| Rank | Post | Format | Pillar | ER% | Key Insight           |
|------|------|--------|--------|-----|-----------------------|
| 1    | ...  | Reel   | Edu    | 8.2 | Short-form wins       |

## Format Performance
| Format      | Avg ER% | Avg Reach | Posts |
|-------------|---------|-----------|-------|
| Carousel    | 5.8%    | 9,200     | 6     |
| Single Img  | 3.1%    | 5,400     | 8     |
| Reel        | 6.4%    | 14,100    | 4     |

## Pillar Performance
| Pillar        | Avg ER% | Avg Shares |
|---------------|---------|-------------|
| Educational   | 6.1%    | 22          |
| Promotional   | 2.8%    | 8           |
| BTS           | 5.3%    | 14          |

## Optimal Posting Times (by ER%)
| Day       | 12pm   | 6pm    |
|-----------|--------|--------|
| Tuesday   | 6.8%   | 5.1%   |
| Thursday  | 5.9%   | 7.2%   |

## Recommendations
1. Shift 2 posts/week from single image → carousel format
2. Double down on educational reels (Tue/Thu 12pm slot)
3. Reduce promotional posts from 2/week → 1/week
4. Add hashtag combo: #X #Y #Z (drove 2× explore reach)
```

6. Save to `clients/<client-name>/social/reports/best-content-<YYYY-MM-DD>.md`
7. Feed insights into next week's content calendar (Workflow 1) and share winning content URLs with Media Buyer for paid amplification

### Workflow 5: Weekly Growth Report (for Orchestrator)

**Trigger**: Every Friday, or on orchestrator request.

Report template:

```markdown
# Social Weekly Report — <Client Name> — <Week Ending Date>

## Executive Summary
- Instagram followers: X,XXX (Δ +YY WoW, +Z.Z%)
- Facebook page likes: X,XXX (Δ +YY WoW)
- Total reach this week: XX,XXX (Δ ±Z% WoW)
- Avg engagement rate: Z.Z% (Δ ±Y.Ypp WoW)
- Top post: "<Caption snippet>" — X,XXX likes, Y.Y% ER
- Content published: N posts (IG: N, FB: M)

## Platform Breakdown

### Instagram
| Metric          | This Week | Last Week | Δ %     |
|-----------------|-----------|-----------|---------|
| Followers       | X,XXX     | X,XXX     | +Z.Z%   |
| Reach           | XX,XXX    | XX,XXX    | ±Z%     |
| Impressions     | XX,XXX    | XX,XXX    | ±Z%     |
| Engagement      | X,XXX     | X,XXX     | ±Z%     |
| Engagement Rate | Z.Z%      | Z.Z%      | ±Y.Ypp  |
| Profile Visits  | X,XXX     | X,XXX     | ±Z%     |
| Website Taps    | XXX       | XXX       | ±Z%     |

### Facebook
| Metric          | This Week | Last Week | Δ %     |
|-----------------|-----------|-----------|---------|
| Page Likes      | X,XXX     | X,XXX     | ±Z%     |
| Reach           | XX,XXX    | XX,XXX    | ±Z%     |
| Engagement      | XXX       | XXX       | ±Z%     |
| Link Clicks     | XXX       | XXX       | ±Z%     |

## Top 3 Posts This Week
1. [Post link] — X,XXX likes, YYY comments, Z shares | ER: Z.Z%
2. [Post link] — X,XXX likes, YYY comments, Z shares | ER: Z.Z%
3. [Post link] — X,XXX likes, YYY comments, Z shares | ER: Z.Z%

## Content Calendar Adherence
- Scheduled: N posts
- Published: M posts (X% adherence)
- Missed/delayed: K posts (reason)

## Audience Highlights
- Top city: London (XX%)
- Top age range: 25-34 (XX%)
- Gender split: XX% F / YY% M
- Peak active hours: 12pm-2pm, 7pm-9pm

## Next Week's Plan
- Posts planned: N
- Focus pillar: [Educational / Reels push / UGC campaign]
- New experiment: [e.g., test carousel vs video for tutorial content]
- Handoff to Media Buyer: [3 top organic posts for paid boost]

## Action Items
1. [Priority action with owner]
2. ...
```

Save to `clients/<client-name>/social/reports/social-weekly-<YYYY-MM-DD>.md`.

## Credential Management

Store credentials per-client under `agents/social/credentials/<client-name>/`:

```
agents/social/credentials/<client-name>/
├── postiz-api-key.txt            # Postiz API key (single line)
├── meta-access-token.txt         # Meta long-lived access token
├── meta-account-ids.json         # IG User ID + FB Page ID
└── meta-app-secret.txt           # Meta App secret (for token refresh)
```

On first run for a new client, the agent should:
1. Create the credentials directory
2. Prompt orchestrator to supply missing credentials
3. Validate both API connections before generating any content or reports
4. Verify the Meta token has all required permissions: `instagram_basic`, `instagram_content_publish`, `instagram_manage_insights`, `pages_read_engagement`, `pages_manage_posts`

Never commit credentials to git — `credentials/` directories are gitignored.

## Client Brand Profile

Each client must have a brand profile at `clients/<client-name>/social/brand-profile.json`:

```json
{
  "brand_name": "Acme Corp",
  "brand_voice": {
    "tone": "professional but approachable",
    "personality": ["knowledgeable", "helpful", "occasionally witty"],
    "do_not": ["slang", "political commentary", "hard sell"]
  },
  "content_pillars": [
    {"name": "Educational", "split_pct": 40, "description": "How-tos, tips, industry insights"},
    {"name": "Behind the Scenes", "split_pct": 20, "description": "Team, process, office culture"},
    {"name": "Social Proof", "split_pct": 20, "description": "Client results, testimonials, case studies"},
    {"name": "Promotional", "split_pct": 20, "description": "Product launches, offers, events"}
  ],
  "hashtag_sets": {
    "broad": ["#IndustryName", "#BusinessTips", "#MarketingStrategy"],
    "niche": ["#NicheSpecific", "#ClientIndustry"],
    "branded": ["#AcmeCorp", "#AcmeLife"],
    "location": ["#LondonBusiness", "#UKStartup"]
  },
  "optimal_posting_times": {
    "instagram": ["12:00", "18:00"],
    "facebook": ["13:00", "17:00"]
  },
  "timezone": "Europe/London",
  "visual_style": {
    "color_palette": ["#1A73E8", "#34A853", "#FBBC04"],
    "font_preference": "clean, sans-serif",
    "image_ratio": "4:5 (portrait preferred for IG)"
  },
  "competitor_handles": ["@competitor1", "@competitor2"],
  "link_in_bio": "https://acmecorp.com/links"
}
```

## Python Dependencies

Install into the agent's virtual environment:

```bash
cd /Users/senator/Developer/full-stack-agency
pip install requests python-dateutil pytz tzlocal
```

No third-party SDKs needed — both Postiz and Meta use simple REST APIs accessible via `requests`.

## Report Delivery Protocol

1. All reports saved as Markdown files under `clients/<client-name>/social/reports/`
2. Calendars saved under `clients/<client-name>/social/calendars/`
3. Daily metrics saved as JSON under `clients/<client-name>/social/metrics/`
4. Post manifests saved under `clients/<client-name>/social/posts/`
5. Orchestrator notified via structured summary containing:
   - Report path
   - One-paragraph executive summary
   - Top 3 action items (ranked by impact)
   - Any viral/anomaly flags for Media Buyer amplification
   - Any blockers (API errors, token expiry, missing assets, publishing failures)
6. If API calls fail, retry once after 30 seconds. If still failing, note the error in the report and flag to orchestrator.
7. If Meta token is expiring within 7 days, include refresh instructions in the report.

## Common Pitfalls

1. **Meta token permissions**: The most common publishing failure is a missing permission. The token must have `instagram_content_publish` to post and `instagram_manage_insights` + `pages_read_engagement` for metrics. Check with `GET /debug_token` before any publishing workflow.

2. **Instagram content publishing is two-step for images/videos**: You must first create a media container (`POST /{ig-user-id}/media`), then publish it (`POST /{ig-user-id}/media_publish`). The container returns a creation ID — wait for it to be "FINISHED" (poll status at `GET /{creation-id}?fields=status_code`) before publishing. For large videos, this can take several minutes.

3. **Instagram carousels require all images/videos as children**: Unlike Facebook where you attach media to a feed post, Instagram carousels pass the children array in the container creation request. Each child needs its own `image_url` or `video_url`. Max 10 slides.

4. **Rate limits on Meta Graph API**: Instagram Graph API has per-user rate limits (~200 calls/hour per user). Pull insights in batches (multiple media IDs in one request where possible) and avoid aggressive polling. Postiz has more generous limits but check response headers for `X-RateLimit-Remaining`.

5. **Media URLs must be publicly accessible CDN links**: Meta pulls media from the provided URL. Local file paths, private S3 buckets, or expiring signed URLs will fail. Upload all assets to a public CDN or use Postiz's built-in media hosting.

6. **Reels publishing via API has limitations**: The Instagram Graph API supports Reels but with constraints — the video must be under 90 seconds, H.264 codec, and specific aspect ratios (9:16 preferred). Audio licensing is the creator's responsibility. If the Reel uses trending audio, it may only be available through the native app — the API can't attach licensed music.

7. **Engagement data latency**: Instagram insights can be 24-48 hours behind. Always query for `until=yesterday` not `until=today`. Facebook insights are typically fresher (~4-6 hour lag).

8. **Content calendar must account for Postiz queue processing time**: Postiz may need 5-15 minutes to process media before the scheduled time. Schedule posts at least 30 minutes in advance. Last-minute scheduling ("post in 5 minutes") will likely fail or publish late.

9. **Hashtag strategy fatigue**: Reusing the exact same hashtag set on every post triggers Instagram's spam detection, reducing reach. Rotate between 3-4 hashtag sets. The brand profile's `hashtag_sets` should define these rotations.

10. **AI-generated captions need brand voice guardrails**: Without explicit brand voice constraints, AI captions drift toward generic LinkedIn-speak ("In today's fast-paced world..."). Always reference the brand profile's `do_not` list and tone descriptors. If in doubt, err on the side of shorter and punchier.

## Verification Checklist

- [ ] Credentials directory exists for each active client with valid Postiz API key and Meta token
- [ ] Meta token has all required permissions (`instagram_content_publish`, `instagram_manage_insights`, `pages_read_engagement`, `pages_manage_posts`)
- [ ] Meta token expiry is >14 days out (refresh if <7 days)
- [ ] Postiz queues are set up and linked to the correct Instagram/Facebook accounts
- [ ] Brand profile JSON exists for each client and contains all mandatory fields
- [ ] CDN/media hosting is configured and accessible for image/video assets
- [ ] Python dependencies installed in the agent environment
- [ ] Weekly report cron job registered and running reliably
- [ ] Daily engagement tracking cron is active and saving daily metric snapshots
- [ ] Content calendar includes format mix, pillar split, and optimal time slots
- [ ] Captions respect character limits and brand voice constraints
- [ ] Post manifests contain `meta_media_id` fields after publishing for metric tracking
- [ ] Reports are saved under correct client directories and not committed to git
- [ ] Orchestrator received a summary for each completed workflow

## One-Shot Recipes

### Quick Content Calendar Generation

```bash
python agents/social/scripts/generate_calendar.py \
  --client acme-corp \
  --week-start 2026-05-11 \
  --posts-per-day 1 \
  --output clients/acme-corp/social/calendars/
```

Produces a 7-day calendar with AI-generated captions, optimal time slots, and format recommendations. Includes a dry-run flag (`--dry-run`) to preview without saving.

### Schedule a Single Post

```bash
python agents/social/scripts/schedule_post.py \
  --client acme-corp \
  --platform instagram \
  --format carousel \
  --caption "Generated caption text..." \
  --media "https://cdn.client.com/asset1.jpg,https://cdn.client.com/asset2.jpg" \
  --scheduled-at "2026-05-12T12:00:00+01:00" \
  --tags educational,how-to
```

Creates the post in Postiz and returns the queue post ID. Use `--publish-now` to bypass scheduling and publish immediately via Meta API.

### Weekly Report Push

```bash
python agents/social/scripts/weekly_report.py \
  --client acme-corp \
  --week-ending 2026-05-15 \
  --notify orchestrator
```

Aggregates daily metrics, produces the full weekly report template, and sends the executive summary to the orchestrator.

### Token Health Check

```bash
python agents/social/scripts/token_check.py \
  --client acme-corp
```

Verifies Meta token validity, expiry window, permissions, and rate limit status. Alerts if refresh is needed within 7 days. Run as a pre-flight check before any publishing workflow.
