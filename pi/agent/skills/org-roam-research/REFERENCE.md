# Org-Roam Research Reference

## Complete Workflow Examples

### Example: Research Session

```
User: "I want to research visual SLAM for mobile robots"

1. Search: org-roam-search(query="SLAM visual")
2. If no results: org-roam-capture(title="Visual SLAM")
3. Add metadata:
   - Source: initial exploration
   - Tags: :research:robotics:slam:
4. Create related nodes:
   - "Visual SLAM - Mobile Robots"
   - "Visual SLAM - Algorithms"
5. Link nodes bidirectionally
6. Import papers/data as child nodes or linked references
```

### Example: Literature Review Session

```
1. Search existing: org-roam-search(query="visual odometry")
2. Create paper nodes for 5 key papers
3. Extract concepts to atomic notes
4. Link papers → concepts → authors
5. Create synthesis node: "Visual Odometry - State of Art"
```

## Zotero Integration

### Workflow: Import Papers from Zotero

Your Zotero library is at `~/org/zotero/zotero.bib`. Use this to create paper nodes.

**Option 1: Parse .bib file → Create nodes**
```
1. Read ~/org/zotero/zotero.bib
2. Parse @article/@misc entries (citation key, title, author, year, doi, abstract)
3. For each paper:
   - org-roam-capture(title="Paper: [Title]")
   - Add properties: CITATION-KEY, DOI, YEAR, AUTHORS, JOURNAL
   - Add abstract and keywords
   - Tag with :research:paper:topic:
4. Link to research topic nodes
```

**Option 2: On-demand paper nodes**
```
1. Search .bib for keyword (e.g., "underwater calibration")
2. Show matching papers with citation keys
3. User selects papers to import
4. Create nodes for selected papers only
```

### Paper Node Template (from Zotero)

```org
* Paper: [Title]
:PROPERTIES:
:CREATED: [2026-06-17 Wed]
:CITATION-KEY: huAccurateUnderwaterCamera2026
:DOI: 10.1016/j.measurement.2025.119024
:YEAR: 2026
:AUTHORS: Hu, Hao and Qian, Boxing and Fan, Liming
:JOURNAL: Measurement
:TAGS: :research:paper:cv:underwater:
:STATUS: imported|reading|summarized
:END:

** Abstract
[From .bib file]

** Keywords
- 3D reconstruction
- Distortion-correction
- Underwater camera calibration

** Links
- DOI: https://doi.org/10.1016/j.measurement.2025.119024
- PDF: ~/org/Zotero/storage/...

** Notes
[Your notes here]

** Related
- [[id:...][Research Topic Node]]
```

### Linking Strategy

**From research topic → papers:**
```org
** Key Papers
- [[id:...][Paper: Underwater Camera Calibration]]
- [[id:...][Paper: Refractive Vision]]
```

**From paper → research topics:**
```org
** Related Topics
- [[id:...][Fish Biomass Estimation]]
- [[id:...][Underwater Computer Vision]]
```

### Citation Key as Link

Store Zotero citation key in org-roam node properties. This enables:
- Quick lookup: search .bib by citation key
- Export: generate .bib from org-roam nodes
- Sync: identify which papers have nodes

```org
:PROPERTIES:
:CITATION-KEY: huAccurateUnderwaterCamera2026
:END:
```

### Incremental Sync

```bash
# Check which papers already have nodes
grep -r "CITATION-KEY" ~/org/roam/ | cut -d: -f2 | sort

# Compare with .bib entries
grep "^@" ~/org/zotero/zotero.bib | cut -d'{' -f2 | cut -d',' -f1 | sort

# Find papers without nodes (diff)
```

### Zotero + Org-Roam Best Practices

1. **Zotero**: PDF management, metadata, citation export
2. **Org-roam**: Notes, insights, connections, research questions
3. **Link**: Citation key in properties, bidirectional links
4. **Workflow**: Import paper → Read in Zotero → Take notes in org-roam

## Advanced Search Patterns

### Search by Tag
```
org-roam-search(query=":research:cv:")
```

### Search by Date Range
```
org-roam-search(query="CREATED: [2026-06]")
```

### Search by Status
```
org-roam-search(query=":status:draft:")
```

### Combine Search Terms
```
org-roam-search(query="SLAM robot visual")
```

## Batch Operations

### Create Multiple Related Nodes

When researching a complex topic, create a node hierarchy:

```
1. Main concept: org-roam-capture(title="Visual SLAM")
2. Sub-topics:
   - org-roam-capture(title="Visual SLAM - Feature Detection")
   - org-roam-capture(title="Visual SLAM - Loop Closure")
   - org-roam-capture(title="Visual SLAM - Optimization")
3. Link all sub-topics to main concept
4. Cross-link related sub-topics
```

### Update Multiple Nodes

When new information affects multiple nodes:

```
1. Search affected nodes: org-roam-search(query="affected concept")
2. For each node:
   - org-roam-get-node(title="...")
   - Prepare update with new information
   - org-update-node with revised body
3. Verify links remain valid
```

## Data Import Templates

### Research Paper Template

```org
* Paper: [Title]
:PROPERTIES:
:CREATED: [2026-06-17 Wed]
:SOURCE: Author et al., Year, Journal/Conference
:DOI: 10.xxxx/xxxxx
:URL: https://...
:TAGS: :research:paper:category:
:STATUS: reading|summarized|reviewed
:END:

** Summary
[2-3 sentence overview]

** Key Contributions
- Contribution 1
- Contribution 2

** Methods
[Description of methodology]

** Results
[Key findings with metrics]

** Quotes
> Important quote from paper (p. X)

** Notes
[Your analysis and thoughts]

** Links
- [[id:...][Related Concept]]
- [[id:...][Author Node]]
```

### Dataset Template

```org
* Dataset: [Name]
:PROPERTIES:
:CREATED: [2026-06-17 Wed]
:SOURCE: Institution/Author, Year
:URL: https://...
:FORMAT: CSV|Excel|ROS bag|etc
:SIZE: X GB, Y samples
:TAGS: :research:data:category:
:STATUS: imported|processed|analyzed
:END:

** Description
[What the dataset contains]

** Structure
| Column | Type | Description |
|--------+------+-------------|
| col1   | str  | description |
| col2   | float| description |

** Statistics
- Samples: X
- Classes: Y
- Date range: ...

** Usage Notes
[How to use this dataset]

** Related
- [[id:...][Research Question]]
- [[id:...][Analysis Results]]
```

### Experiment Template

```org
* Experiment: [Name]
:PROPERTIES:
:CREATED: [2026-06-17 Wed]
:DATE: [2026-06-17 Wed]
:TAGS: :research:experiment:category:
:STATUS: planned|running|completed
:END:

** Hypothesis
[What you're testing]

** Setup
- Hardware: ...
- Software: ...
- Parameters: ...

** Procedure
1. Step 1
2. Step 2
3. Step 3

** Results
[Data and observations]

** Analysis
[Interpretation]

** Conclusion
[Supports/rejects hypothesis]

** Next Steps
- [ ] Follow-up experiment
- [ ] Additional analysis
```

## Citation Management

### Author Nodes

Create nodes for key authors in your field:

```org
* Author: Last, First
:PROPERTIES:
:CREATED: [2026-06-17 Wed]
:TAGS: :research:author:field:
:END:

** Affiliation
[University/Institution]

** Research Areas
- Area 1
- Area 2

** Key Papers
- [[id:...][Paper Title 1]]
- [[id:...][Paper Title 2]]

** Notes
[Research focus, collaboration potential]
```

### Link Papers to Authors

When creating paper nodes, always link to author nodes:
```org
** Authors
- [[id:...][Author1, A.]]
- [[id:...][Author2, B.]]
```

## Research Question Tracking

### Create Research Question Node

```org
* Question: [Research Question]
:PROPERTIES:
:CREATED: [2026-06-17 Wed]
:TAGS: :research:question:status:
:STATUS: open|investigating|answered
:END:

** Motivation
[Why this question matters]

** Background
[Context and related work]

** Approach
[How you plan to answer it]

** Progress
[2026-06-17] Started literature review
[2026-06-18] Identified key papers

** Related
- [[id:...][Background Concept]]
- [[id:...][Relevant Dataset]]
- [[id:...][Experiment Plan]]
```

### Track Question Status

Use tags to track progress:
- `:question:open:` - Newly identified
- `:question:investigating:` - Active research
- `:question:answered:` - Resolution documented

## Literature Review Workflow

### Phase 1: Discovery
```
1. Search: org-roam-search(query="topic keywords")
2. Identify gaps in existing nodes
3. Create question node: "What is known about X?"
4. Capture key papers with org-roam-capture
```

### Phase 2: Deep Dive
```
1. For each paper:
   - Create paper node
   - Extract summary, methods, results
   - Link to concept nodes
   - Link to author nodes
2. Update question node with findings
```

### Phase 3: Synthesis
```
1. Review all related nodes: org-roam-get-node
2. Identify patterns and contradictions
3. Create synthesis node summarizing state of knowledge
4. Update question node with answer/status
```

## Best Practices

### Node Naming
- Use clear, descriptive titles
- Prefix with type: "Paper:", "Dataset:", "Question:", "Experiment:"
- Avoid abbreviations unless field-standard

### Linking Strategy
- Link liberally - more connections = better network
- Use bidirectional links
- Consider link types: supports/contradicts/extends

### Metadata Discipline
- Always add CREATED date
- Include SOURCE for external information
- Use consistent TAG hierarchy
- Update STATUS as work progresses

### Regular Maintenance
- Weekly: Review `:status:draft:` nodes
- Monthly: Check for orphaned nodes (no links)
- Quarterly: Archive completed topics with `:status:archive:`

## Common Patterns

### Zettelkasten-Style Atomic Notes
```
One idea per node
Link heavily to related concepts
Build knowledge graph incrementally
```

### Project-Based Organization
```
Main project node
├── Sub-project nodes
├── Experiment nodes
├── Data nodes
└── Paper nodes
```

### Literature Notes → Permanent Notes
```
1. Capture paper with template (literature note)
2. Extract key insights to separate concept nodes (permanent notes)
3. Link permanent notes together
4. Reference paper node as source
```
