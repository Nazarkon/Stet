---
paths:
  - "src/detection/**"
---

# Detection rules

- Do not import from `src/drafting/`, `src/reporting/` or any AI SDK. Reason: detection must work and be tested without AI.
- Do not use line numbers to match text with code. A symbol that only moved is not a finding.
- Language-specific code lives only in `src/detection/languages/`. Do not check file extensions or syntax anywhere else.
- Files in a language without an adapter are reported as not supported, never skipped silently.
- Changes to comments and formatting are not findings.
- Do not decide whether documentation is needed. Report what changed and where it is mentioned; Drafting decides.
- Receive pages as plain data. Do not call Notion or any other network service here.
- Only read the watched repository. Never write to it or run its scripts.
- Every rule needs two tests: one change it must report and one harmless change it must ignore.
