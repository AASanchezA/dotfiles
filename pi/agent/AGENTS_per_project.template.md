# Project AGENTS.md — Org-Roam Integration

<!--
Companion to the global ~/.pi/agent/AGENTS.md "Org-Roam" section.
Copy this file into a project as its AGENTS.md (or merge the Org-Roam block
below into the project's existing AGENTS.md) and fill the placeholders.
Only the always-loaded lines (Knowledge Index titles + relevance cues) cost
context every session; keep them lean. Fetch full node bodies on demand.
-->

## Org-Roam Knowledge Index (this project)

<!--
Primary retrieval path for this project. Titles/IDs below are loaded every
session, so they prime the agent for free. Fetch a node body (org-roam-get-node)
only when the current task matches that node's relevance cue.

Format:
  - <Node title> (<node ID>) — <one-line relevance cue: when to pull the body> — :tags:

Add a line whenever you capture a project-relevant node (the read-before-write
habit already forces you to touch this file, so this is one extra line, not a
separate chore).
-->

- _<Example: Underwater Camera Calibration Literature Review (3aa80fd2-...)> — pull before any geometric/registration/refractive-model work — :cv:calibration:
- _<Node title (ID) — relevance cue — :tags:>

## Secondary retrieval (tags)

<!--
Tags are a secondary, cross-project signal, not the backbone — don't bet
retrieval on perfect tagging. List the tag(s) this project clusters under so the
agent can broaden a search when the index misses.
-->

- Project tag(s): _:project:<name>:_
- Related domain tags: _e.g. :cv: :robotics: :slam:_

## Eligible-for-capture (this project)

<!--
Per-project layer on the global quality gate (decisions/gotchas/lessons/rationale
only; never ephemeral chat or routine code). Tune this list per project so the
bar is explicit and visible.
-->

Captures eligible when they are durable and non-obvious:
- _Non-obvious design choices (e.g. why this model / data pipeline / algorithm)_
- _Debugging breakthroughs on the model, latency, or integration_
- _Rejected alternatives and the reason they were rejected_
- _Architecture decisions and constraints discovered mid-project_

Not eligible (reconstructable from the repo, skip): routine code, syntax, build
config, anything `git log`/`git blame` already explains.

## Capture backflow convention

<!--
Applies to every node captured for this project.
-->

- **Node -> repo is mandatory.** Add a property drawer entry pointing at the
  repo context the decision came from, e.g.:
  ```
  :PROPERTIES:
  :CONTEXT: repo:data/pipeline @ <short-sha>
  :END:
  ```
  Use a directory or file path, plus a short commit sha so the reference survives
  later refactors as a snapshot.
- **Code -> node is optional and rare.** Add a source comment referencing the
  node ID only when a decision materially shaped non-obvious code. Do not
  mandate this — it becomes graffiti and goes stale.
- **Initiation: propose-and-ask.** The agent proposes (title, target, summary)
  and waits for my yes/no before writing to org-roam. Never capture silently.
- **Index update on capture.** Every accepted capture also gets a new line in
  the Knowledge Index above (title + ID + relevance cue + tags).

## Retrieval policy (this project)

- Index titles above are always in context; treat them as passive priming.
- Fetch bodies on demand, guided by each entry's relevance cue.
- If the index doesn't surface something relevant, fall back to
  `org-roam-search` (keyword) and the project/domain tags above, then widen.
- Read-before-write: any new capture must be preceded by a search of the index
  and `org-roam-search` to avoid duplicating an existing node.
