# Fixes

Pick by the gap the baseline found. Each fix names the prompts it targets.

## Crawlability

- robots.txt and the CDN (Cloudflare bot settings) allow the AI crawlers: GPTBot, OAI-SearchBot, ChatGPT-User, ClaudeBot, Claude-User, PerplexityBot, Google-Extended.
- Key content, prices and feature limits render in the HTML without JavaScript (check with `curl`).
- Server logs show AI bot hits on the key pages.
- No indexing errors, broken canonicals or dead URLs (Google Search Console, Bing Webmaster Tools).

## Pages

- One page per high-value buyer question, answering it in the first paragraph.
- Honest comparison and alternatives pages, including where competitors win.
- Current prices, features and integrations; changelog and docs kept fresh.
- Original data (benchmarks, research) that others can cite.

## Third-party sources

- Get into the listicles and "best X" articles the engines cite most; contact the authors.
- Reddit threads and YouTube videos that appear in answers: take part where it is genuine.
- Review and directory sites (G2, Capterra, GitHub, local directories) carry the current description.
- One consistent company description everywhere.

## Accuracy

For each wrong claim in a branded answer: find the source the engine cited, correct it at the source (own page or third-party request), then rerun the branded prompt.
