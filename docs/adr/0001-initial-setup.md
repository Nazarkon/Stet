# 0001. Initial setup

- Status: accepted
- Date: 2026-12-26

## Context

Work goes through tickets, and each ticket ends in a pull request that changes the code. Documentation falls behind because nobody checks which text the change affects, or whether something new should be described. The first version needs an AI feature, its own interface and a public link. The first watched repository is written in TypeScript.

## Decision

- The pull request is the unit of work: its description explains why, its diff shows what changed.
- Technical documentation only.
- Documentation is read from Notion and from Markdown files through one interface. Notion comes before Confluence because its API reads pages as Markdown, so no format conversion is needed.
- The tool is written in TypeScript on Node with pnpm, the same as its site and the first watched repository.
- Code is parsed with tree-sitter and one adapter per language. The TypeScript compiler API was rejected: it understands links between files better, but works for one language only.
- Feature-first structure with three contexts: Detection, Drafting, Reporting.
- Detection without AI. AI decides and drafts only for what Detection has found.
- Gemini API with its free tier as the first AI provider. GitHub Models was not an option: it was retired on 30 July 2026.
- GitHub Actions to run the check and GitHub Pages to host the static site. No backend.
- Reports are kept in one separate branch, `stet-reports`. A branch per pull request was rejected: it doubles the number of branches, and deleting it would delete the history of decisions.

## Consequences

- Detection can be tested with plain fixtures and gives repeatable results.
- Text that became outdated before the tool was introduced is not found, because only the current pull request is examined.
- Only TypeScript code is checked at first; other languages need an adapter.
- tree-sitter sees structure, not types: two functions with the same name in different files can be confused when looking for usages.
- Text that names no code cannot be linked to a change.
- Documentation in Notion is not versioned together with the code, so a draft is compared with the page as it is now.
- Notion access is read-only: a developer pastes the draft.
- CI needs write access to repository contents and pull requests.
- Everything in a report is public when the repository is public.
- The site cannot remember that a draft was rejected.
- On the free tier Google may use submitted data to improve its products, so only public repositories and demo pages should be connected.
