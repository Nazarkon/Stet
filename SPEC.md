# Spec: first version

## Goals

- For each pull request, decide whether technical documentation must change, and give the reason.
- Draft a correction for existing text that the pull request made untrue.
- Draft a section for new code that no document describes.
- Read documentation from Notion or from Markdown files in the repository.
- Show the result on a page at a public URL.

## Non-goals

- User guides and screenshots.
- Writing to Notion, committing documentation or opening pull requests automatically.
- Confluence. It is the next source after the first version.
- Ticket systems such as Jira or Trello. The pull request title and description are the ticket.
- Checking languages other than TypeScript. Go is the next adapter, then Kotlin.
- Accounts, a backend or a database.
- Accepting or rejecting a draft on the site. It needs a place to store the answer.

## How it decides

1. Did the change make existing text untrue? Draft a correction.
2. Is there something new a developer must know? Draft a section.
3. Neither: the decision is `stet`, documentation is not needed.

The ticket type sets only the starting assumption: a feature probably needs documentation, a bugfix probably does not. A bugfix does need it when the text described the broken behaviour or a workaround, or when the fix changed a rule or a limit.

## Key decisions

- The code is compared between the base and the head of the pull request.
- Code is parsed with tree-sitter. Each language has an adapter that returns the same list: name, signature, body, file, and whether the symbol is public. Comparison, search, AI and the site do not know the language.
- Documents are linked to code by the names they mention. The links are rebuilt on every run; nobody maintains a list by hand.
- Pages come through one interface with two sources: Markdown files, built first, and Notion. The rest of the system does not know where a page came from.
- The Notion connection has read access only, and only to the pages shared with it.
- The site quotes documentation publicly, so only demo pages are connected.
- Detection uses no AI. AI answers the questions above only for what Detection has found.
- A new section goes into the existing page that covers the same folder. A new page is proposed only when no page fits.
- The check runs when a pull request is opened and on every new commit in it. It never blocks the merge.
- The result appears in two places: one short comment in the pull request (decision, reason, link) and the site (old text next to the draft). A new run updates the same comment.
- Reports are stored as `pr-<number>.json` in a separate branch, `stet-reports`, of the watched repository. It shares no history with `main`, is written only by CI and is never merged. The site reads reports from it, so drafts are visible before the merge.
- A new commit overwrites the report, a merge keeps it, and closing without a merge deletes it.
- API keys are used only in CI, never in the browser.

## Acceptance criteria

- [ ] A pull request that changes only comments or formatting needs no documentation and makes no AI call.
- [ ] Renaming a documented function yields a correction for every paragraph that names it.
- [ ] A new public function that no document mentions is passed to the AI as undocumented.
- [ ] A bugfix that restores documented behaviour ends as "not needed", with a reason.
- [ ] A bugfix that changes a documented rule yields a correction.
- [ ] The same page gives the same findings from a Markdown file and from Notion.
- [ ] If a pull request changes code in a language without an adapter, the report names those files as not supported instead of reporting "not needed".
- [ ] Adding a language needs a new adapter and its tests, with no change to comparison, drafting or reporting.
- [ ] If Notion is unavailable, the run fails with a clear message instead of reporting "not needed".
- [ ] If the AI is unavailable, the affected places are still shown, without drafts.
- [ ] Two runs on the same pull request leave one comment and one report.
- [ ] Closing a pull request without merging removes its report; merging keeps it.
- [ ] The site lists all pull requests with their decisions, including open ones.
- [ ] The site shows, per pull request: decision, reason, old text, draft, a link to the page and a copy button.
- [ ] The decisions are compared with answers written down in advance for the 10 merged Git-Orchestrator pull requests and at least 3 bugfixes.
