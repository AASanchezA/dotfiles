// searxng-search.ts — registers the `searxng_search` tool backed by a local
// SearXNG instance (http://localhost:9090). Intended as the preferred web
// search tool; falls back to the Ollama `web_search` tool on error.
//
// Result shaping: dedup by canonicalized URL -> stable sort by engine-count
// desc then SearXNG score desc -> slice to max_results -> numbered list with
// a per-result provenance line, plus an `unresponsive_engines` note.

import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";
import { Type } from "typebox";
import { StringEnum } from "@earendil-works/pi-ai";

const HOST = "http://localhost:9090";
const TIMEOUT_MS = 20_000;
const SNIPPET_MAX = 300;
const DEFAULT_MAX_RESULTS = 5;
const MAX_RESULTS_CAP = 20;
const USER_AGENT =
  "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 searxng-pi-ext/0.1";

// Tracker-ish query params we strip when canonicalizing URLs for dedup.
const DROP_PARAMS = [
  "utm_source",
  "utm_medium",
  "utm_campaign",
  "utm_content",
  "utm_term",
  "gclid",
  "fbclid",
  "ref",
];

interface SearxngResult {
  url: string;
  title?: string;
  content?: string;
  engine?: string;
  engines?: string[];
  positions?: number[];
  score?: number;
  publishedDate?: string | null;
}

interface SearxngResponse {
  results?: SearxngResult[];
  unresponsive_engines?: [string, string][];
  query?: string;
}

/** Normalize a URL for stable cross-engine dedup. Returns the original on parse failure. */
function canonUrl(raw: string): string {
  try {
    const u = new URL(raw);
    u.hash = "";
    u.hostname = u.hostname.toLowerCase();
    if (u.pathname.length > 1 && u.pathname.endsWith("/")) {
      u.pathname = u.pathname.replace(/\/+$/, "");
    }
    for (const p of DROP_PARAMS) u.searchParams.delete(p);
    if ([...u.searchParams].length === 0) u.search = "";
    return u.toString();
  } catch {
    return raw;
  }
}

/** Clamp max_results into [1, CAP]; fall back to default on invalid input. */
function clampMax(n: unknown): number {
  const v = typeof n === "number" && Number.isFinite(n) ? Math.round(n) : DEFAULT_MAX_RESULTS;
  return Math.max(1, Math.min(MAX_RESULTS_CAP, v));
}

function truncate(s: string, n: number): string {
  if (!s) return "";
  return s.length <= n ? s : s.slice(0, n - 1).trimEnd() + "\u2026";
}

/** Dedup by canonical URL, merging engine/positions/score across duplicates. */
function dedupMerge(results: SearxngResult[]): SearxngResult[] {
  const map = new Map<string, SearxngResult>();
  for (const r of results) {
    if (!r.url) continue;
    const key = canonUrl(r.url);
    const existing = map.get(key);
    if (!existing) {
      map.set(key, {
        ...r,
        engines: r.engines ? [...r.engines] : r.engine ? [r.engine] : [],
        positions: r.positions ? [...r.positions] : [],
      });
      continue;
    }
    // Merge engines (union, preserving order).
    const seen = new Set(existing.engines);
    for (const e of r.engines ?? (r.engine ? [r.engine] : [])) {
      if (!seen.has(e)) {
        existing.engines!.push(e);
        seen.add(e);
      }
    }
    // Append positions (aligned conceptually; we keep both).
    existing.positions = [...(existing.positions ?? []), ...(r.positions ?? [])];
    // Keep the higher score and the longer content/title.
    if ((r.score ?? 0) > (existing.score ?? 0)) existing.score = r.score;
    if ((r.content?.length ?? 0) > (existing.content?.length ?? 0)) existing.content = r.content;
    if ((r.title?.length ?? 0) > (existing.title?.length ?? 0)) existing.title = r.title;
    if (r.publishedDate && !existing.publishedDate) existing.publishedDate = r.publishedDate;
  }
  return [...map.values()];
}

/** Stable sort: more contributing engines first, then higher SearXNG score. */
function rankResults(results: SearxngResult[]): SearxngResult[] {
  return results
    .map((r, i) => ({ r, i }))
    .sort((a, b) => {
      const ea = a.r.engines?.length ?? 0;
      const eb = b.r.engines?.length ?? 0;
      if (eb !== ea) return eb - ea;
      const sb = b.r.score ?? 0;
      const sa = a.r.score ?? 0;
      if (sb !== sa) return sb - sa;
      return a.i - b.i; // stable tiebreak on original order
    })
    .map((x) => x.r);
}

function formatResults(results: SearxngResult[], unresponsive?: [string, string][]): string {
  if (results.length === 0) {
    if (unresponsive && unresponsive.length > 0) {
      return `No results.${formatUnresponsive(unresponsive)}`;
    }
    return "No results.";
  }
  const lines: string[] = [];
  results.forEach((r, i) => {
    const prov: string[] = [];
    if (r.engines && r.engines.length > 0) prov.push(`Engines: ${r.engines.join(", ")}`);
    if (r.publishedDate) prov.push(`Published: ${r.publishedDate.slice(0, 10)}`);
    if (typeof r.score === "number") prov.push(`Score: ${r.score.toFixed(2)}`);
    const idx = i + 1;
    lines.push(
      [
        `${idx}. ${r.title ?? "(untitled)"}`,
        `   URL: ${r.url}`,
        prov.length > 0 ? `   ${prov.join(" | ")}` : null,
        `   ${truncate(r.content ?? "", SNIPPET_MAX)}`,
      ]
        .filter((x) => x !== null)
        .join("\n"),
    );
  });
  if (unresponsive && unresponsive.length > 0) {
    lines.push(formatUnresponsive(unresponsive));
  }
  return lines.join("\n\n");
}

function formatUnresponsive(unresponsive: [string, string][]): string {
  return `Note: ${unresponsive.map(([e, why]) => `${e} (${why})`).join(", ")} did not respond.`;
}

export default function (pi: ExtensionAPI) {
  pi.registerTool({
    name: "searxng_search",
    label: "SearXNG Search",
    description:
      "Search the web via your local SearXNG instance (http://localhost:9090). " +
      "Supports categories (general, it, science, scientific publications, news, repos, ...), " +
      "engines (arxiv, google scholar, semantic scholar, github, stackoverflow, ...), " +
      "time_range (day/week/month/year), and language. Prefer this over web_search; " +
      "fall back to web_search if it errors.",
    promptSnippet: "Search the web via local SearXNG with category/engine/time filters",
    promptGuidelines: [
      "Prefer searxng_search over web_search for web lookups. If searxng_search returns an error, retry the same query with web_search.",
    ],
    parameters: Type.Object({
      query: Type.String({
        description:
          "The search query. Operators: +term (required), -term (exclude), \"phrase\", site:domain, lang:xx.",
      }),
      categories: Type.Optional(
        Type.String({
          description:
            "Comma-separated SearXNG categories, e.g. 'science,scientific publications', 'it', 'news', 'general'. Omit for default. IMPORTANT: categories and engines are UNIONED (combined), never narrowed - passing both queries all engines in the categories PLUS the named engines. To restrict to specific engines only, OMIT categories and pass engines alone.",
        }),
      ),
      engines: Type.Optional(
        Type.String({
          description:
            "Comma-separated engine names, e.g. 'arxiv,openairepublications,pubmed,crossref,openalex' or 'github,stackoverflow'. To NARROW to these engines only, OMIT categories (categories+engines is a union, not a filter). Available science engines: arxiv, openairepublications, pubmed, crossref, openalex (google scholar & semantic scholar are disabled on this instance).",
        }),
      ),
      time_range: Type.Optional(
        StringEnum(["day", "week", "month", "year"] as const, {
          description:
            "Restrict to recent results. Only honored by general/web/news engines (google, brave, bing news, reuters); setting this DROPS engines without time_range support (arxiv, pubmed, github, stackoverflow, etc. all get blanked). For science/it/repos queries, OMIT time_range and filter recency via the Published: field in results instead.",
        }),
      ),
      language: Type.Optional(
        Type.String({ description: "Language code, e.g. 'en','es','all'. Defaults to 'en'." }),
      ),
      max_results: Type.Optional(
        Type.Number({
          description: "Max results to return after dedup (1-20). Default 5.",
        }),
      ),
    }),

    async execute(_toolCallId, params, signal, _onUpdate, _ctx) {
      const query: string = params.query;
      const maxResults = clampMax(params.max_results);
      const language = params.language ?? "en";

      const sp = new URLSearchParams();
      sp.set("q", query);
      sp.set("format", "json");
      if (params.categories) sp.set("categories", params.categories);
      if (params.engines) sp.set("engines", params.engines);
      if (params.time_range) sp.set("time_range", params.time_range);
      if (language && language !== "all") sp.set("language", language);
      const url = `${HOST}/search?${sp.toString()}`;

      // Race the caller's AbortSignal against a 20s timeout.
      const ctrl = new AbortController();
      const timer = setTimeout(() => ctrl.abort(), TIMEOUT_MS);
      const onOuter = () => ctrl.abort();
      let outerAborted = false;
      if (signal) {
        if (signal.aborted) {
          outerAborted = true;
          ctrl.abort();
        } else {
          signal.addEventListener("abort", onOuter, { once: true });
        }
      }

      let res: Response;
      try {
        res = await fetch(url, {
          method: "GET",
          headers: { Accept: "application/json", "User-Agent": USER_AGENT },
          signal: ctrl.signal,
        });
      } catch (err) {
        clearTimeout(timer);
        if (signal) signal.removeEventListener("abort", onOuter);
        if (outerAborted || signal?.aborted) throw err; // user-initiated cancel
        if (ctrl.signal.aborted) {
          throw new Error(
            `SearXNG timed out (${TIMEOUT_MS / 1000}s) at ${HOST} — retry the same query with web_search`,
          );
        }
        const msg = err instanceof Error ? err.message : String(err);
        throw new Error(
          `SearXNG unreachable at ${HOST} (${msg}) — is it running? Retry the same query with web_search`,
        );
      } finally {
        clearTimeout(timer);
        if (signal) signal.removeEventListener("abort", onOuter);
      }

      if (!res.ok) {
        const body = await res.text().catch(() => "");
        throw new Error(
          `SearXNG returned HTTP ${res.status} ${res.statusText}: ${truncate(body, 200)} — retry the same query with web_search`,
        );
      }

      let data: SearxngResponse;
      let raw = "";
      try {
        raw = await res.text();
        data = JSON.parse(raw) as SearxngResponse;
      } catch (err) {
        const msg = err instanceof Error ? err.message : String(err);
        throw new Error(
          `SearXNG returned non-JSON (prefix: ${truncate(raw, 200)}) — ${msg} — retry with web_search`,
        );
      }

      const results = dedupMerge(data.results ?? []);
      const ranked = rankResults(results).slice(0, maxResults);
      const text = formatResults(ranked, data.unresponsive_engines);

      return {
        content: [{ type: "text", text }],
        details: {
          query,
          url,
          categories: params.categories ?? null,
          engines: params.engines ?? null,
          time_range: params.time_range ?? null,
          language,
          max_results: maxResults,
          returned: ranked.length,
          unresponsive_engines: data.unresponsive_engines ?? [],
        },
      };
    },
  });
}