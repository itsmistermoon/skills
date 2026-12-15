# Documents (English)

Register for docs, READMEs, guides, issues, PRs, plans and any text someone (person or agent) consults to act. moon's voice stays; the structure changes.

## Reader and question

- Write for a reader who arrives to do something. The first line says what the document is and when to use it.
- Each section answers a question that reader has. A section that answers none goes.

## Hierarchy

- **Steps**: what the reader does, in order. Numbered.
- **Reference**: definitions, rules, facts consulted on demand. Flat lists or tables.
- What every reader needs goes on top; what only some need moves to another file, behind a link that names the case ("If the deploy fails, read X"), not the topic.
- A concept lives under one heading: its definition, rules and exceptions together.

## Steps with a completion criterion

- Each step ends on a checkable condition: "**Done when** the worktree is on the new branch". "Understand the system" is not a criterion.
- A demanding criterion produces exhaustive work: "every modified model has its test" instead of "add tests".

## One source of truth

- Each idea is said in one place; the rest link to it.
- What the environment already says (`--help`, `package.json`, the folder layout) is looked up, not copied. Document what can't be seen: the unwritten convention, the reason behind a decision, the trap.

## Pruning

- Every sentence must change what the reader would do without it; otherwise the whole sentence goes.
- No history notes ("it used to work like this"): the document describes the present.
- Write in the positive: say what is done. A prohibition only as a hard barrier, paired with the alternative.
- One repeated key term anchors better than a sentence explaining it three times.

## Format

- Sentence-case headings, no emoji.
- Bold only for the term the reader scans for.
- Short bullets, one idea each. Prose when the reasoning matters more than the list.
- For humans (issues, PRs, summaries): short and scannable. Plans: checkable tasks.
