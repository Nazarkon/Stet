# Architecture

Contexts and vocabulary: [docs/bc-map.md](docs/bc-map.md). Reasoning: [docs/adr/0001-initial-setup.md](docs/adr/0001-initial-setup.md).

## Style

Feature-first. One folder per bounded context under `src/`, no `domain/app/infra` layers. Runs as a command in CI and produces a static site; there is no server.

## Contexts

| Context | Folder | Owns |
| :--- | :--- | :--- |
| Detection (core) | `src/detection/` | What changed in the code, which text mentions it, what is not described anywhere |
| Drafting | `src/drafting/` | Deciding with AI whether documentation is needed, drafting corrections and sections |
| Reporting | `src/reporting/` | The report files, the pull request comment, the site |

`src/sources/` is not a context. It holds the code that loads pages from Markdown files or Notion and turns them into the page type owned by Detection. Another source, such as Confluence, is one more file there.

## Languages

`src/detection/languages/` holds one adapter per language on top of tree-sitter. An adapter answers what is public, what a signature looks like and which files belong to it. The rest of Detection works with the common symbol list.

## Where reports live

CI writes one `pr-<number>.json` per pull request to the `stet-reports` branch of the watched repository. The static site reads them from there. This branch replaces a database: nobody edits it by hand and it is never merged.

## Dependency rule

Dependencies point towards Detection: `reporting -> drafting -> detection`, and `reporting -> detection`. Never the reverse. `sources -> detection`, for the page type only.

- A context imports another one only through its public `index.ts`, and only types.
- Only `src/drafting/` may use an AI SDK.
- One entry point outside the contexts loads the pages from a source, then calls detection, drafting and reporting in that order. Detection receives pages as plain data and makes no network calls.

## Events

There is no event bus. Events in the BC map are the results one step returns and the entry point passes to the next.

## Failure rule

A failure in Drafting never hides findings from Detection. Reporting shows them without a draft. A failure to load pages stops the run, because an empty result would look like "documentation is not needed".
