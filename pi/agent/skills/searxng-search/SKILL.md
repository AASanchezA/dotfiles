---
name: searxng-search
description: Search-judgement layer for the searxng_search tool. Pick SearXNG categories/engines/time_range per intent, reformulate queries, recover from thin results, and hand durable findings to org-roam-research. Use when the user wants to research, look up, troubleshoot, or find recent info on the web.
---

# SearXNG Search

Prefer the `searxng_search` tool (your local SearXNG at http://localhost:9090)
over `web_search` for all web lookups. If `searxng_search` returns an error,
retry the identical query with `web_search` (Ollama fallback).

## Two SearXNG rules you must obey

1. **`categories` ∪ `engines` is a UNION, not a filter.** Passing both queries
   all engines in the categories PLUS the named engines. To **narrow** to
   specific engines, OMIT `categories` and pass `engines` alone.
2. **`time_range` drops engines that lack time filtering.** Only
   general/web/news engines honor it (google, brave, bing news, reuters).
   Setting `time_range` BLANKS arxiv, pubmed, github, stackoverflow, etc. For
   science/it/repos queries, OMIT `time_range` and judge recency from the
   `Published:` field instead.

## Instance status

`google scholar` and `semantic scholar` are **disabled** on this instance
(datacenter IP block / upstream parser bug). Academic search uses **arxiv +
openairepublications + pubmed + crossref + openalex** — all free, bot-friendly
APIs that don't IP-block. `duckduckgo`/`startpage` (CAPTCHA) and `brave`
(throttled) are frequently down from this egress IP; `google` carries general
search. `cargo` (crates.io) is not available.

## Intent → params

| Intent | params (pass EITHER the engines-row OR the categories-row, not both as a filter) | max |
|---|---|---|
| Academic literature (precise) | `engines=arxiv,openairepublications,pubmed,crossref,openalex`, no categories, no time_range | 15 |
| Academic literature (broad) | `categories=science,scientific publications`, no time_range | 15 |
| Rust crate / lib / API | `engines=github,stackoverflow`, no cargo engine, no time_range | 10 |
| Dev troubleshooting / errors (precise) | `engines=stackoverflow,github,askubuntu`, no time_range | 10 |
| Dev troubleshooting (broad) | `categories=it,q&a`, no time_range | 10 |
| Recent releases / changelogs / "latest" | `categories=general,news`, `time_range=month` (these engines support it) | 10 |
| Current events / news | `categories=news`, `time_range=day` or `week` | 10 |
| Concept / definition | `engines=wikipedia,wikidata,duckduckgo` or `categories=general`, no time_range | 5 |

`language` defaults to `en`; pass `es` or `all` for another locale.

## Query operators

`+term` required · `-term` exclude · `"exact phrase"` · `site:domain` ·
`lang:xx`. Quote distinctive substrings of error messages. For arxiv, title
words beat full sentences.

## Thin-results recovery (apply in order)

1. Read the `unresponsive_engines` note; drop any blocked engine and lean on
   the working ones (academic → arxiv+openairepublications+pubmed+crossref+openalex; general →
   google).
2. Drop `time_range` — it blanks most science/it engines.
3. If you passed `engines` alone and got nothing, widen to `categories` (more
   sources); if you passed `categories` and got noise, narrow to `engines`.
4. Simplify the query — drop niche terms, keep two or three core concepts.

## Workflow: search → read → capture

The end-to-end pipeline, in three stages:

1. **Discover** — `searxng_search` returns candidate URLs + snippets.
2. **Read** — pick a promising result and call `web_fetch` (Ollama's
   `/api/experimental/web_fetch`) to get the full readable text of that page.
   Notes on `web_fetch`:
   - It is the **Ollama** backend, not SearXNG (SearXNG has no fetch endpoint).
   - It fetches **server-side from your Ollama host's IP**, not your client.
   - **No JS rendering** — JS-only SPAs may return near-empty `content`. For
     static docs/blogs/papers it is excellent. If it comes back empty, that is
     usually why; fall back to `bash curl` + manual read or download.
   - Long pages may be truncated by the extractor.
   - `HTTP 401` → tell the user to run `ollama signin`.
3. **Capture** — if a finding is durable, hand it to `org-roam-research`
   (propose-and-ask; never capture silently). See Hand-offs below.

## Hand-offs

- **Durable findings → `org-roam-research`.** Propose the capture to the user
  and wait for yes/no before writing anything. Never capture silently.
- **Ongoing topic monitoring → `elfeed-daily-summary`.** If the user wants
  continuous tracking rather than a one-shot search, suggest a feed.

## Worked example (underwater-CV literature)

`engines=arxiv,openairepublications,pubmed,crossref,openalex` (no categories,
no time_range), query `+"underwater" +"calibration" +"refraction"`,
`max_results=15`. Scan the `Published:` dates to surface recent work, then
offer to capture durable hits via `org-roam-research`.