# Changelog

All notable changes to this kit are listed here. Versions follow [Semantic Versioning](https://semver.org/).

## [1.0.1] - 2026-12-15

### Fixed
- `convert-office.ps1`: on Windows PowerShell 5.1 the file filter was ignored, so every file in the folder (`.md`, `.pdf`, …) was opened in Excel and the script could hang. Only `.docx/.doc/.xlsx/.xlsm/.xls` are converted now; a single non-Office file is rejected with a clear message.
- Change Request template: added Scope (in/out), document version, and sections for changed fields, business rules, status/locking, and messages & exceptions, so every QA criterion applied to a CR has a place to be answered.

### Changed
- QA checklist: CR is now also scored on messages, rules and exceptions (#10–#13); Review scores the reviewed document on all 20 criteria; clearer scoring when content is entirely missing; SoD scoring when a request deliberately relaxes segregation of duties; summary separates "waiting for Key User" from "document gaps".
- Templates (WF, Fit-Gap): added scope, document version, business rules and role-permission sections; WF example content marked as Purchasing-only; status symbols replaced with words.
- Skill: kit codes and status names are examples only — map them to the project's own conventions; extrapolate missing code families in the project's style; flag project-context conflicts as the first Open Issue; length limit for Review (200 lines) and clarified line counting; `draft-*.docx` and non-business files are skipped when reading project context.

## [1.0.0] - 2026-12-15

### Added
- `erp-ba` agent with a draft-only overwrite guard (PreToolUse hook, fails closed without Node.js).
- `erp-ba-kit` skill: task routing, project-context gathering, Standard-First / Fit-Gap principles, length limits, 20-criterion self-QA.
- Templates: SRS/UC (full and SRS-only mode), Change Request, Workflow, Fit-Gap, Review.
- ERP controls: Purchasing & Inventory, Order-to-Cash, document lifecycle & audit trail, Vietnam compliance points, construction/MEP project materials; condensed controls for Finance, HR & Payroll, CRM, Manufacturing, Fixed Assets.
- Scripts: Word/Excel → Markdown/CSV conversion, Markdown → Word export (Mermaid diagrams as images; optional `-DraftLabel` header), kit packaging.
- Sample Use Case, glossary, Use Case writing rules, source credits.