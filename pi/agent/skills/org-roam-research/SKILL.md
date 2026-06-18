---
name: org-roam-research
description: Methodic research workflow with org-roam, capture topics, link nodes, import data, manage metadata. Use when user needs to conduct research, organize research notes, capture new topics, link related concepts, or import research data into org-roam.
---

# Org-Roam Research Skill

## Quick Start

When starting research on a new topic:

1. **Search existing nodes** → `org-roam-search` to avoid duplicates
2. **Capture new node** → `org-roam-capture` with title and metadata
3. **Link related nodes** → Update body with `[[id:...]]` links
4. **Import data** → Structure external data as org properties or body content

## Workflows

### Capture New Research Topic

```
1. Search for existing nodes: org-roam-search(query="topic keywords")
2. If not found, capture new node: org-roam-capture(title="Topic Name")
3. Add metadata to node body (CREATED, SOURCE, TAGS)
4. Link to related existing nodes using [[id:...]] syntax
```

### Update Existing Notes

```
1. Find node: org-roam-search(query="node title") or org-roam-get-node(title="...")
2. Review current content and backlinks
3. Update node: org-update-node with new body content
   - Preserve existing structure
   - Add new findings with dates
   - Update tags if needed
```

### Link Related Nodes

```
1. Search for potential links: org-roam-search(query="related concept")
2. Get node IDs from search results
3. Update both nodes to create bidirectional links using [[id:NODE_ID][Node Title]]
```

### Import External Data

**For Zotero bibliography:**
```
1. Parse ~/org/zotero/zotero.bib for relevant papers
2. Create paper nodes with citation key, DOI, authors, abstract
3. Link to research topic nodes
4. See REFERENCE.md for Zotero integration workflow
```

**For CSV/Excel data:**
```
1. Summarize data structure (columns, row count, key findings)
2. Create node: org-roam-capture(title="Dataset: Name")
3. Structure in body: PROPERTIES drawer, table (if small), summary, source path
```

**For PDF/articles:**
```
1. Extract key information (abstract, methods, results)
2. Create node with citation metadata
3. Add structured sections: Summary, Key Findings, Quotes, Notes
4. Link to author nodes and related concept nodes
```

## Metadata Standards

### Node Properties

```org
:PROPERTIES:
:CREATED: [2026-06-17 Wed]
:SOURCE: author/year or URL
:TAGS: :category:subcategory:
:STATUS: active|review|archive
:END:
```

### Tag Hierarchy

```:research: :research:cv: :research:robotics: :status:draft: :status:archive:
```

See [REFERENCE.md](REFERENCE.md) for complete standards and templates.

## Advanced Features

See [REFERENCE.md](REFERENCE.md) for:
- Advanced search patterns
- Batch operations
- Data import templates (papers, datasets, experiments)
- Citation management
- Research question tracking
- Complete workflow examples

## Available Tools

| Tool | Purpose |
|------|---------|
| `org-roam-search` | Find existing nodes |
| `org-roam-capture` | Create new nodes |
| `org-roam-get-node` | Get node + backlinks |
| `org-update-node` | Modify node content |
| `org-list-tags` | Review tag usage |
| `org-capture` | Add to regular org files |

## Tool Notes

### org-update-node Limitation

`org-update-node` requires `file` + `outline_path` parameters. For org-roam nodes, the outline_path must match the heading format exactly (e.g., `* Fish Biomass Estimation`).

**Workaround for complex updates:**
```
1. org-roam-capture(title="Node Title") → returns id and file
2. org-roam-get-node(id="...") → get full node details
3. Direct file write for complex content (preserves ID property)
4. Verify with org-roam-get-node
```
