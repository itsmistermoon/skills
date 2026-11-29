# Measurement

## Layout in the project repo

```
aeo/
  prompts.csv          # one row per prompt; versioned, append-only ids
  runs/<date>.jsonl    # one row per prompt × engine × repetition
  raw/<date>/          # full answer text per run row
  reports/<date>.md    # metrics, findings, fixes, before/after
```

## prompts.csv

`id, text, type (discovery|branded), intent, persona, use_case, country, language, source`

`source` points to the evidence: a transcript path, a ticket, a thread URL.

## Run row (JSONL)

```json
{"prompt_id": "p012", "engine": "chatgpt", "channel": "app", "country": "CL",
 "rep": 1, "date": "2026-12-01", "mentioned": true, "cited": false,
 "recommended": false, "position": 3, "competitors": ["Fidelity", "Loyalty X"],
 "urls": ["https://..."], "raw": "raw/2026-12-01/p012-chatgpt-1.md", "notes": ""}
```

- **mentioned**: the product's name appears.
- **cited**: a URL from the product's domains is a source.
- **recommended**: the answer advises the buyer to pick or try the product.
- **position**: rank among products named, 1-based; null when absent.

## Metrics

Compute from discovery rows only, per engine and overall:

- **Recommendation rate** = rows recommended ÷ rows.
- **Share of voice** = product's recommendations ÷ all recommendations to any product.
- **Spread** = max − min recommendation rate across the 3 repetitions; a later change smaller than the spread is noise.
- **Citation domains** = count of each cited domain across all rows.
