---
name: aeo
description: Measure and improve how AI answer engines (ChatGPT, Claude, Gemini, Perplexity, Google AI Overviews) mention, cite and recommend a product. Use when auditing AI visibility, running an AEO or GEO baseline, comparing share of voice against competitors, or fixing what AI says about a product.
---

# AEO

The goal is one outcome: **an answer engine recommends the product when a buyer asks**. Treat everything below as a means to that. Each step ends when its criterion holds. Work in layers: finish a full measure → fix → remeasure loop on one project before widening anything.

All data lives in the project's repo, under `aeo/` (layout in [references/measurement.md](references/measurement.md)).

## 1. Collect buyer questions

Pull the questions buyers actually ask an assistant, from **source material**: sales and meeting transcripts, support tickets, objections, Reddit and forum threads, review sites. Rewrite each in the buyer's own words, and keep jargon variants only as separate rows to test against plain language.

Tag every row with persona, use case, country, intent (`best`, `vs`, `alternatives`, `pricing`, `how-to`) and type: **discovery** (no brand named) or **branded** (names the product).

**Done when** `aeo/prompts.csv` holds at least 30 discovery prompts, each traced to a source, every intent covered, plus 5–10 branded prompts.

## 2. Run the baseline

Run every prompt on each engine in scope, in the **consumer apps** buyers use (through the `browse` skill, in moon's logged-in browser), in the target country. Run each prompt 3 times: answers vary, so the unit is a rate, never a single answer. API runs are a separate, cheaper channel; label them and never mix them with app runs.

Record each answer with the schema in [references/measurement.md](references/measurement.md): mention, citation and recommendation as separate fields, position, every competitor named, every URL cited.

**Done when** every prompt × engine × repetition has a row in `aeo/runs/<date>.jsonl` and a raw answer saved.

## 3. Read the baseline

Compute, from the run file alone, the metrics in [references/measurement.md](references/measurement.md): recommendation rate and share of voice per engine, from discovery prompts only. Branded prompts feed a separate **accuracy** list: wrong prices, invented features, confusion with another company.

List also: competitors nobody was tracking, **open questions** (no one gets recommended), and the domains cited most in the niche.

**Done when** `aeo/reports/<date>.md` states each metric with its denominator and every finding links to the run rows behind it.

## 4. Fix the gaps

Rank gaps by buyer cost: a discovery prompt with buying intent where competitors win comes first. Pick fixes from [references/fixes.md](references/fixes.md) (crawlability, pages, third-party sources, accuracy). For a developer product, also run [references/devtools.md](references/devtools.md).

Fixes that publish or change something outside the repo (a site, a listing, an email to an author) need moon's go.

**Done when** each fix shipped names the prompts it targets and is recorded in the report.

## 5. Remeasure

Rerun the exact baseline prompts on the same engines, country and channel, then diff the metrics against the baseline. A change counts only if it exceeds the spread between repetitions.

**Done when** the report shows before and after for every targeted prompt, and the next run date is set (monthly, and after each model or competitor change).
