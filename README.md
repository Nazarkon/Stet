# Stet

**Stet tells you whether a pull request needs documentation, and drafts it when it does.**

> *Stet* (Latin, "let it stand") is a proofreader's mark. It means: leave this text as it is.

The name is the hard part of the job. Finding changed code is easy. Deciding that the documentation is still right, and saying so with a reason, is what keeps people from ignoring the tool.

> **Status:** design and scaffold only. Nothing below runs yet.

## Problem

A ticket changes the code, the pull request is merged, and nobody checks which pages described the old behaviour. After a few months the team stops trusting the documentation. It is a common problem: a [study of the 1000 most popular GitHub projects](https://arxiv.org/abs/2307.04291) found that more than a quarter had at least one outdated code reference in their documentation.

## How it works

1. You open a pull request.
2. Stet compares the code before and after it: what was added, changed or removed. Comments and formatting do not count.
3. It searches the technical documentation, in Notion or in Markdown files, for the names of the changed code.
4. AI reads the pull request description, the change and the paragraphs found, and makes a decision.
5. The decision appears as a comment in the pull request. The drafts are on the Stet site, next to the old text.
6. You copy the draft into the documentation. Stet never edits it for you and never blocks a merge.

## Decisions

| Decision | When | What you get |
| :--- | :--- | :--- |
| **Correct** | The change made existing text untrue | New text for the paragraph |
| **Add** | There is new code a developer must know about | A draft section |
| **Stet** | Neither, as with most bug fixes | One sentence explaining why |

A pull request can need both a correction and a new section.

### Example

A pull request connects the YAML generator to the user interface. The architecture page still says:

> YAML generation is not yet wired into the UI.

Stet should comment:

> **1 correction, 1 new section**
> - Correct: *Architecture map*. It says YAML generation is not wired into the UI; this pull request connects it.
> - Add: a section about the new `src/preview/` module.

## Why not give everything to AI

Steps 2 and 3 use a parser, not AI. They give the same result every time, cannot invent a function that does not exist, and are easy to test. AI receives only a few paragraphs, and is not called at all when nothing relevant changed.

## Scope

| | First version | Later |
| :--- | :--- | :--- |
| Code | TypeScript | Go, Kotlin |
| Documentation | Markdown files, Notion | Confluence |
| Applying a draft | Copy and paste | Writing to the page after approval |

Stet is written in TypeScript, but that does not limit what it can check: each language is a small adapter on top of [tree-sitter](https://tree-sitter.github.io/tree-sitter/).

**Known limits.** Stet finds text by the code names in it, so a paragraph that names no code is not found. It looks only at the current pull request, not at text that was already outdated.

The first project it will watch is [Git-Orchestrator](https://github.com/Nazarkon/Git-Orchestrator).

## Documents

- [SPEC.md](SPEC.md): goals, decisions and acceptance criteria.
- [ARCHITECTURE.md](ARCHITECTURE.md): structure and dependency rule.
- [docs/bc-map.md](docs/bc-map.md): events, contexts and vocabulary.
- [docs/adr/0001-initial-setup.md](docs/adr/0001-initial-setup.md): why it is built this way.
