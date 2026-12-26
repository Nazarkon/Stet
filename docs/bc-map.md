# BC Map: Stet

As of 2026-12-26 there is no code yet. Everything below is the plan for the first version.

## 1. Events

| # | Event | What happened | BC |
| :--- | :--- | :--- | :--- |
| 1 | `PullRequestReceived` | The pull request description and code changes were received | Detection |
| 2 | `SymbolAdded` | A new public function or type appeared | Detection |
| 3 | `SymbolChanged` | A signature, a body or the places of use changed | Detection |
| 4 | `SymbolRemoved` | A function or type was removed or renamed | Detection |
| 5 | `DocAffected` | A paragraph that mentions changed code was found | Detection |
| 6 | `SymbolUndocumented` | New code is not mentioned in any document | Detection |
| 7 | `AnalysisCompleted` | The whole pull request was analysed | Detection |
| 8 | `DocsNotNeeded` | Documentation was judged not needed, and the reason was recorded | Drafting |
| 9 | `EditDrafted` | A correction to an existing paragraph was drafted | Drafting |
| 10 | `SectionDrafted` | A new section was drafted | Drafting |
| 11 | `DraftFailed` | The AI was unavailable, over its limit or gave an unusable answer | Drafting |
| 12 | `ReportPublished` | The report was stored and the pull request comment updated | Reporting |

## 2. Bounded contexts and shared language

### Detection (core), `src/detection/`

Answers the question: what changed in the code, and where is it described?

- **Page**: a documentation page from Notion or a `.md` file. The search does not care which.
- **Pull request**: the unit of work, a ticket description plus code changes.
- **Symbol**: a public function or type. The language adapter defines what counts as public.
- **Reference**: a mention of a symbol or file in a document.
- **Finding**: an affected paragraph or an undocumented symbol.

### Drafting, `src/drafting/`

Answers the question: is documentation needed, and what should it say?

- **Decision**: correct, add, or `stet` (documentation is not needed).
- **Reason**: one sentence that explains the decision.
- **Edit**: new text that replaces an existing paragraph.
- **Section**: new text about code that is not described yet.

### Reporting, `src/reporting/`

Answers the question: what should the developer see about this pull request?

- **Report**: the decisions, reasons and drafts for one pull request.
- **Comment**: a short summary in the pull request itself, with a link to the site.
- **Site**: a public page with drafts and decisions for all pull requests.
- **Report store**: the separate `stet-reports` branch with one file per pull request.

## 3. BC Map

An arrow goes from the context that publishes an event to the one that listens to it.

```mermaid
flowchart LR
    Detection["Detection"]
    Drafting["Drafting"]
    Reporting["Reporting"]

    Detection -- "DocAffected, SymbolUndocumented" --> Drafting
    Detection -- "DocAffected, SymbolUndocumented, AnalysisCompleted" --> Reporting
    Drafting -- "DocsNotNeeded, EditDrafted, SectionDrafted, DraftFailed" --> Reporting
```

- Reporting listens to Detection directly, so findings are visible even when the AI did not answer.
- Detection listens to no one: its result does not depend on AI.
- Notion is not on the map. It is an external source of pages, not a context. Pages are loaded separately, in `src/sources/`.
- There is no event bus. Events are the results one step returns and the entry point passes to the next.

## 4. Structure level: feature-first

**Why:** there are three contexts, six entities (pull request, page, symbol, finding, decision, draft) and one developer. Separate folders protect the main boundary: finding changes does not depend on AI.

- **Not flat:** in a shared folder an AI call could easily slip into change detection, and its result would no longer be repeatable.
- **Not hexagonal:** there are few external services, and `domain/app/infra` layers would add more files than value.

A new programming language does not change this decision: it is one more adapter in `src/detection/languages/`. Reconsider it if the team grows or a server appears.
