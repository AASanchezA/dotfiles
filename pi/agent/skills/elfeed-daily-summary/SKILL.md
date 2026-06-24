---
name: elfeed-daily-summary
description: Generate daily RSS feed summaries using elfeed, with thematic clustering, cross-linking to org-roam, signal ranking, and action extraction. Use when user wants to summarize unread RSS feeds, create daily feed digests, or mentions elfeed summaries.
---

# Elfeed Daily Summary

Produce a digested, synthesized summary of unread RSS entries and write it to today's org-roam daily note. The output is themed (not per-feed), cross-linked to the org-roam knowledge graph, signal-ranked, and extracts actionable items as TODOs.

## Design principles

- **Discovery primary, knowledge-graph feeding secondary.** The output is a synthesis, not a re-skinned list.
- **org-roam is the only persistent store.** No separate topic DBs. Topic tracking rides on roam backlinks.
- **Themes are emergent but normalized.** Theme names align to existing org-roam node titles when a match exists; otherwise they stay as fresh labels.
- **You are the gatekeeper of node creation.** The skill surfaces stub-candidate TODOs; you decide which themes become roam nodes.
- **Fail fast.** Surface errors (no entries, MCP down, elfeed missing) and stop.

## Tools

| Tool | Purpose |
|------|---------|
| `elfeed-sync` | Fetch latest entries from all RSS feeds |
| `elfeed-search` | Search entries using elfeed filter syntax (`+unread @N-days-ago`, limit ≤200) |
| `org-roam-search` | Find existing roam nodes (per-theme normalization, long-running-thread backlink queries) |
| `read` | Read today's note (if exists) and the last 7 daily notes (continuity + trends) |
| `write` | Write/rewrite the daily note directly to `~/org/roam/daily/YYYY-MM-DD.org` |
| `bash` | List prior daily notes, read priors config |

## Config files

- `~/.config/elfeed-daily/priors.yaml` — per-feed reputation priors. Format:
  ```yaml
  feeds:
    "planet.emacslife.com": med
    "karthinks.com": high
    "digitalocean.com": low
    "geohot.github.io": high
  ```
  Missing feeds default to `med`. If the file is missing entirely, treat all feeds as `med`. Populate over time as opinions form.

## Workflow

### 1. Prompt for date range

Ask the user: "Summarize entries since when? (e.g., `1d`, `7d`, `2026-06-01`)"

Default suggestion: `1d` (since yesterday).

Convert to elfeed filter syntax:
- `1d` → `@1-day-ago`
- `7d` → `@7-days-ago`
- Specific date → `@YYYY-MM-DD` (adjust as elfeed supports)

### 2. Sync feeds

```typescript
await tools["elfeed-sync"]({})
```

Returns: `{ status: "ok", last_update: "ISO timestamp" }`

On failure: stop, tell user to start Emacs with `mcp-server-mode`.

### 3. Search entries

```typescript
await tools["elfeed-search"]({
  filter: "+unread @1-day-ago",
  limit: 200
})
```

**Filter syntax** (elfeed native):
- `+unread` — required tag
- `@N-days-ago` / `@N-months-ago` / `@N-years-ago` — date range
- Combine with spaces: `+unread @7-days-ago`

Returns: `{ entries: [...], count: N, truncated: bool }`

Each entry: `entry_id`, `title`, `link`, `date` (unix), `tags`, `feed_title`, `content` (full HTML).

**On `truncated: true`**: warn the user; proceed with what was returned (or ask whether to narrow the filter / raise limit).

**On count 0**: report "No new entries since {date}" and stop.

### 4. Read context: priors + last 7 daily notes

```typescript
// Priors
const priors = read("~/.config/elfeed-daily/priors.yaml") // or default all med

// Prior notes for continuity + trends
const priorNotes = bash("ls -t ~/org/roam/daily/*.org | head -7")
  .split("\n")
  .filter(f => f !== `~/org/roam/daily/${today}.org`)
  .slice(0, 7)
  .map(path => read(path))
```

Extract from prior notes: their theme headings, `[[roam:...]]` links, and `** Run log` entries. This gives continuity material and recurrence counts for the trend line.

### 5. Cluster adaptively (cap ≤5 themes + `Other signals`)

Group entries by detected theme. A theme = a topic thread that ≥2 entries share, OR a single high-signal entry (★-prior) worth its own heading.

Rules:
- Target ≤5 named theme headings.
- If more than ~2 singletons remain after clustering, fold them into `** Other signals` with one-line mentions (link + source + short note, no full summary).
- Hard cap at ~6 headings total (5 themes + 1 `Other signals`).
- Theme names are provisional at this stage; normalization happens in step 6.

### 6. Hybrid normalization: align theme names to org-roam nodes

For each of the ≤5 themes:

```typescript
// Broad keyword search (2-3 keywords from the theme, not the full label)
const candidates = await tools["org-roam-search"]({ query: themeKeywords })
```

- If a candidate node title is a good match (LLM judges semantic fit), rename the theme to that node's title and use `[[roam:NodeTitle][NodeTitle]]` as the heading link.
- If no good match, keep the emergent theme name as a plain `** Theme Name` heading (no link). This theme is a **stub candidate** if it has ≥2 entries (see step 8b).

Cost: ≤5 `org-roam-search` calls per run.

### 7. Rank entries: priors × corroboration

For each entry, compute a signal score:

- **Prior** (from `priors.yaml`): `high` / `med` / `low` per feed. Missing → `med`.
- **Corroboration boost**: +1 tier if ≥2 independent feeds contribute to the entry's theme.
- **Depth marker**: tutorials with code or deep technical posts → +1 tier; 1-paragraph news → no boost.

Final tier: `★ high` (mark inline with `★`), `med` (no marker), `low` (relegate to `Other signals` if singleton, or leave unmarked within a theme).

Mark high-signal entries inline with `★`. Do not use negative markers for low-signal — absence of `★` is the default.

### 8a. Extract actions → `* Tasks` TODOs (`:RSS:act:`)

For each entry the LLM judges **actionable** (a release to try, a tool to install/upgrade, a tutorial worth following, a config change to make), create a TODO under `* Tasks`:

```org
- [-] TODO <action description> :RSS:act: [[url][source]]
```

No signal gating — any actionable item becomes a TODO. (Calibration of "actionable" will tune over time; when in doubt, lean toward creating the TODO so nothing slips through.)

### 8b. Stub-candidate TODOs → `* Tasks` (`:RSS:stub:`)

For each theme that:
- had no matching org-roam node in step 6, AND
- has ≥2 entries (i.e. it's a real cluster, not a singleton), AND
- recurred in any of the last 7 daily notes (continuity check from step 4)

create a TODO under `* Tasks`:

```org
- [-] TODO Create roam node for "<Theme Name>" :RSS:stub:
```

This surfaces recurring themes that lack a node so you can promote them manually. Singletons don't trigger this.

### 9. Synthesize intro paragraph + trend line

Write 3–5 sentences under `* Feed Summary` (before the first theme heading) that:
- Name the dominant theme(s) of the day.
- Note cross-feed corroboration ("three independent sources cover Emacs 31").
- Flag any high-impact actionable items.
- Mention what's in `Other signals` if non-trivial.

Append one final line to the paragraph:
```
Trending this week: <theme> (N days), <theme> (N days).
```

Trending is computed from the 7 prior notes read in step 4 — count how many prior notes contain each theme (by normalized name or keyword overlap). List themes appearing on ≥2 of the last 7 days, top 2–3 by count.

### 10. Long-running threads (conditional, via org-roam backlinks)

```typescript
// Query roam for nodes heavily backlinked from daily notes
const hot = await tools["org-roam-search"]({ query: "daily" }) // or iterate known topic nodes
```

For each topic node linked from ≥4 daily notes in the last 30 days (threshold tunable, start at 4), add a line to `** Long-running threads`:

```org
- [[roam:NodeTitle][NodeTitle]] — linked from N daily notes in last 30 days
```

Only include the `** Long-running threads` subsection when at least one such node exists. Omit the section entirely otherwise (variable output shape is a feature here).

Early on (few daily notes, few promoted topic nodes) this section will mostly be absent — the 7-day trend line carries the longitudinal signal until the graph matures.

### 11. Continuity subsection

Write `** Continuity` after the theme headings and `Other signals`:

- Compare today's themes to the last 7 days' themes.
- For each today-theme that continues/evolves a prior theme, write one line:
  ```
  Continuing from YYYY-MM-DD: <prior theme> → <today development>.
  ```
- If no continuations, write: `No continuing threads from prior days.`

### 12. Write to daily note

Daily notes live at `~/org/roam/daily/YYYY-MM-DD.org`.

**If the note doesn't exist**, create with:
```org
#+title: YYYY-MM-DD
#+filetags: daily

* Tasks
* Log

* Feed Summary :RSS:
```
then append the run content.

**If the note exists**, `read` it, then:
- **Rewrite** the entire `* Feed Summary` section body (intro, themes, Other signals, Continuity, Long-running threads) with the fresh run. Prior run content is replaced; only `** Run log` is preserved-and-appended-to.
- **Insert** new `:RSS:act:` and `:RSS:stub:` TODOs into `* Tasks`. Deduplicate against existing TODOs with the same link/text (don't double-add an action already present from a prior run).
- **Append** a line to `** Run log`:
  ```
  - [YYYY-MM-DD HH:MM] +N entries, N themes, N actions, N stubs
  ```

### 13. Post-write

Tell the user: "Run `M-x org-roam-db-sync` in Emacs to index the updated daily note."

## Output template (complete)

```org
#+title: 2026-06-20
#+filetags: daily

* Tasks
- [-] TODO Try Emacs 31 pretest :RSS:act: [[https://...][Planet Emacslife]]
- [-] TODO Create roam node for "CIDER" :RSS:stub:

* Log

* Feed Summary :RSS:
Today's signal concentrates on Emacs 31's pretest, with three independent
sources (Planet Emacslife, Sacha Chua, Karthik) corroborating the tree-sitter
auto-install and markdown-ts-mode additions. Karthik's "Even More Batteries
Included" deep-dive is the standout. Chilean markets are quiet; one DigitalOcean
RAG+MCP tutorial is worth following if you're building agent infrastructure.
Trending this week: Emacs 31 (4 days), AI inference cost (3 days).

** [[roam:Emacs][Emacs 31 pretest & built-in tooling]]
- [[https://...][Emacs 31 Is Around the Corner]] ~(Planet Emacslife)~ ★ → act - tree-sitter auto-install, markdown-ts-mode, Eglot docs.
- [[https://...][Even More Batteries Included with Emacs]] ~(Karthik)~ ★ - dictionary-tooltip, ffap-menu, compare-windows, std::mdspan.
- [[https://...][2026-06-15 Emacs news]] ~(Sacha Chua)~ - weekly roundup; Emacs 31.0.90 pretest noted.

** [[roam:AI Infrastructure][AI inference cost & infra]]
- [[https://...][Hybrid Inference: Local + Serverless]] ~(DigitalOcean)~ ★ → act - ASR local, translation serverless; 99.98% payload reduction.
- [[https://...][prices can't go down]] ~(geohot)~ - macro framing of compute economics since 2008.

** Other signals
- [[https://...][CIDER 1.22]] ~(Planet Emacslife)~ - release notes; internal cleanup, nREPL decoupled.
- [[https://...][doric-themes colour values]] ~(Planet Emacslife)~ - snippet to display accent faces.

** Continuity
Continuing from 2026-06-19: Emacs 31 pretest → today's Karthik deep-dive extends built-in tooling coverage.

** Long-running threads
- [[roam:Emacs][Emacs]] — linked from 12 daily notes in last 30 days

** Run log
- [2026-06-20 09:00] +5 entries, 2 themes, 1 action, 0 stubs
- [2026-06-20 17:05] +12 entries, 2 themes, 1 action, 1 stub
```

## Re-run behavior

Each run **rewrites** `* Feed Summary` body (intro, themes, Other signals, Continuity, Long-running threads) to reflect current elfeed state. Only `** Run log` is append-only. TODOs in `* Tasks` are deduplicated against existing entries (no double-add). This means:

- The synthesis always reflects the latest feed state.
- Prior run *content* is replaced; prior run *metadata* (the log line) is preserved.
- Actionable items that survive across runs stay as a single TODO (not duplicated).

## Error handling

- **No unread entries**: Report "No new entries since {date}" and stop. Do not create an empty `* Feed Summary`.
- **MCP server not running**: Error mentions Emacs MCP socket not found — tell user to start Emacs with `mcp-server-mode`.
- **elfeed not configured**: Error from elfeed-search — suggest `M-x elfeed` setup.
- **Truncated results**: Warn user; proceed with returned entries, or offer to narrow filter / raise limit.
- **No prior daily notes (first run ever)**: Skip continuity and long-running threads; trend line becomes "No prior data." This is normal on first use.
- **priors.yaml missing**: Treat all feeds as `med`; do not fail.

## Notes

- LLM summarization, clustering, normalization, and ranking all happen in the pi agent (this skill), NOT in Emacs.
- All feeds are included — no feed filtering at the elfeed-search level (filtering is by tag/date only).
- The `org-roam-capture-today` MCP tool exists but is untested; prefer direct file write via `write` tool.
- Theme cap (5), long-running-threads threshold (4 backlinks/30 days), and "actionable" calibration are tunable; revisit after 2–3 weeks of real runs.