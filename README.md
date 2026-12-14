# ERP BA Kit for Claude Code

A toolkit that lets **Claude Code** write and review ERP business-analysis documents in Vietnamese, using standard templates and checklists: **SRS, Use Cases, Change Request impact analysis, Workflows (Mermaid), Fit-Gap analysis, and document reviews**.

The kit always reads the project's existing documents first (data dictionary, earlier SRS, meeting minutes…) and reuses their field names, status codes and error-code ranges. Output is always a **new draft file `draft-*.md`**; the project's original files are never modified.

> The kit produces a **first draft** for a Business Analyst to review, confirm the `[CẦN XÁC NHẬN]` (to be confirmed) points with Key Users, and only then release to developers. It does not replace the BA.

> **Language:** the templates, rules and generated documents are in Vietnamese; ERP terms (PR, PO, GRN, UoM, 3-Way Match…) stay in English.

---

## Contents

1. [What the kit does](#1-what-the-kit-does)
2. [Module coverage](#2-module-coverage)
3. [Requirements](#3-requirements)
4. [Installation](#4-installation)
5. [Verify the installation](#5-verify-the-installation)
6. [Usage](#6-usage)
7. [Document safety](#7-document-safety)
8. [Kit structure](#8-kit-structure)
9. [Updates & feedback](#9-updates--feedback)
10. [Known limitations](#10-known-limitations)

---

## 1. What the kit does

| Task | Example prompt | Output |
|---|---|---|
| Write an SRS | *Viết SRS cho chức năng phiếu nhập kho theo PO, tài liệu ở D:\DuAn\docs* (write an SRS for PO goods receipt, docs in D:\DuAn\docs) | `draft-SRS-*.md` |
| Write a Use Case | *Viết use case duyệt PO nhiều cấp* (multi-level PO approval use case) | `draft-UC-*.md` |
| Analyse a Change Request | *Khách muốn cho sửa giá PO sau khi duyệt, phân tích tác động* (customer wants to edit PO price after approval — analyse impact) | `draft-CR-*.md` |
| Draw a Workflow | *Vẽ luồng duyệt đề nghị mua hàng dạng swimlane* (purchase-request approval swimlane) | `draft-WF-*.md` (Mermaid diagram) |
| Fit-Gap analysis | *Đánh giá các yêu cầu trong BRD này, cái nào chuẩn đáp ứng, cái nào phải customize* | `draft-FITGAP-*.md` |
| Review a document | *Review SRS-01-Don-mua.md* | `draft-REVIEW-*.md` |

Every document except reviews ends with a **20-criterion self-QA table** and respects length limits: SRS ≤ 250 lines, UC ≤ 300, CR ≤ 200, WF ≤ 200.

Also included:
- **Read project Word/Excel files**: a script converts `.docx` / `.xlsx` into a format Claude can read, without touching the originals (requires Microsoft Office).
- **Export drafts to Word**: landscape A4 `.docx`, with Mermaid diagrams rendered as images (requires Node.js).

## 2. Module coverage

| Module | Depth of business controls |
|---|---|
| Purchasing, Inventory, Sales (PR, PO, SO, GRN, GI, stock, UoM, BOM, 3-Way Match, reservation, credit limit, pricing) | **Detailed** |
| Construction / MEP project materials (BOQ budget, site warehouses, subcontractors, submittals, CO/CQ, long-lead equipment) | **Detailed** |
| Finance (GL, period close, AP/AR, cash), HR & Payroll, CRM / Contracts, Manufacturing, Fixed Assets | Condensed: key controls and classic mistakes |
| Other modules | Shared templates, workflow and QA; Claude analyses the controls itself and marks them `[GIẢ ĐỊNH]` (assumption) |

Vietnam-specific points (e-invoices, VAT, warehouse vouchers, social insurance, personal income tax…) are listed as **points to review**, always tagged `[CẦN XÁC NHẬN]`. The kit **never hard-codes legal rates, caps or article numbers**, because regulations change often.

## 3. Requirements

| Component | Required? | Used for |
|---|---|---|
| Claude Code | Yes | Running the kit |
| Node.js (LTS) | For the `erp-ba` agent | The overwrite guard; Word export |
| Git for Windows | For the `erp-ba` agent on Windows | Claude Code runs the guard through Git Bash |
| Microsoft Word / Excel | No | Reading project `.docx` / `.xlsx` files |
| Microsoft Edge + Internet | No | Rendering Mermaid diagrams when exporting to Word |

Quick check: in PowerShell run `node --version` and `git --version`. If both print a version, do the **full** install; if either is missing, install the **skill only** (section 4).

## 4. Installation

The kit has two parts, both inside your personal folder `%USERPROFILE%\.claude` (macOS/Linux: `~/.claude`). Nothing is created in project folders.

| Part | Copy into |
|---|---|
| `agents/erp-ba.md` — agent with the overwrite guard | `.claude\agents\` |
| `skills/erp-ba-kit/` — rules, templates, controls, scripts | `.claude\skills\` |

### Option 1: ask Claude Code to install it (fastest)

Send Claude Code:

> Install the kit from https://github.com/anhtrn29/erp-ba-kit: copy the `agents` and `skills` folders from the repo into my `%USERPROFILE%\.claude` folder. If this machine has no Node.js, copy only `skills`.

Approve the commands when asked.

### Option 2: install with PowerShell

On the repo page click **Code → Download ZIP** (`erp-ba-kit-main.zip` lands in Downloads), then run:

```powershell
Expand-Archive "$HOME\Downloads\erp-ba-kit-main.zip" -DestinationPath "$env:TEMP" -Force
Copy-Item "$env:TEMP\erp-ba-kit-main\agents", "$env:TEMP\erp-ba-kit-main\skills" "$HOME\.claude\" -Recurse -Force
```

**No Node.js / Git:** copy the skill only and skip the agent (without Node the guard blocks every write the agent makes):

```powershell
Copy-Item "$env:TEMP\erp-ba-kit-main\skills" "$HOME\.claude\" -Recurse -Force
```

**macOS / Linux:**

```bash
unzip -o ~/Downloads/erp-ba-kit-main.zip -d /tmp && cp -R /tmp/erp-ba-kit-main/agents /tmp/erp-ba-kit-main/skills ~/.claude/
```

(The `.ps1` scripts are Windows-only; the agent, skill and guard work everywhere.)

After installing, **quit Claude Code completely and reopen it**: agents and skills load in a new session.

Already have other BA skills? No problem: the kit lives in its own folder and overwrites nothing.

## 5. Verify the installation

**Any install:** in a new Claude Code session type `/`. If `erp-ba-kit` appears in the list, it is loaded.

**Agent installed:** test the overwrite guard (PowerShell):

```powershell
'{"tool_name":"Edit","tool_input":{"file_path":"C:\\test\\SRS-test.md"}}' | node "$HOME\.claude\skills\erp-ba-kit\hooks\guard-draft-only.js"; "exit=$LASTEXITCODE"
'{"tool_name":"Write","tool_input":{"file_path":"C:\\test\\draft-x.md"}}' | node "$HOME\.claude\skills\erp-ba-kit\hooks\guard-draft-only.js"; "exit=$LASTEXITCODE"
& (Join-Path (Split-Path (Split-Path (Get-Command git).Source)) 'bin\bash.exe') -c 'node --version'
```

| Command | Expected result |
|---|---|
| 1 | A line `[erp-ba-kit] CHẶN: …` and `exit=2` (editing an original file is blocked) |
| 2 | `exit=0` (creating a new draft is allowed) |
| 3 | A Node version such as `v24.15.0` (Git Bash can find Node) |

## 6. Usage

Ask in Vietnamese as you would a colleague, and **always include the path of the project documents folder**:

| Installed | Prompt |
|---|---|
| Full (with agent) | *Dùng agent erp-ba viết SRS cho chức năng phiếu nhập kho theo PO, tài liệu ở D:\DuAn\docs* |
| Skill only | */erp-ba-kit Viết SRS cho chức năng phiếu nhập kho theo PO, tài liệu ở D:\DuAn\docs. Chỉ xuất file draft mới, không sửa file gốc.* (only output a new draft, do not edit the originals) |

Tips for a good draft:
- Provide the background documents: data dictionary, SRS/UC of the same module, meeting minutes, relevant policies.
- If you have other BA skills installed, **call the kit by name** (`/erp-ba-kit` or "use the erp-ba agent") so the right one runs.
- Read the **Assumptions & Open Issues** section at the end of the draft: it is your list of questions for Key Users.

**Word/Excel documents in the project** (requires Microsoft Office):

```powershell
powershell -ExecutionPolicy Bypass -File "$HOME\.claude\skills\erp-ba-kit\scripts\convert-office.ps1" -Path "D:\DuAn\docs"
```

**Export drafts to Word** (requires Node.js; internet needed on first run):

```powershell
powershell -ExecutionPolicy Bypass -File "$HOME\.claude\skills\erp-ba-kit\scripts\md2docx.ps1" -Path "D:\DuAn\docs"
```

## 7. Document safety

- The kit **never edits the project's original files**, even when told to "just fix it". To change an original, it gives a proposal table (Location | Current | Proposed | Reason) for you to apply yourself.
- Output is a new file `draft-<TYPE>-<name>.md` next to the originals; on a name clash it adds `-v2`, `-v3`.
- The **`erp-ba` agent** adds a real lock (a hook): any write to a file that is not `draft-*.md` is blocked. If Node.js is missing, the lock **blocks everything** rather than allowing everything.
- **Using the skill directly** (`/erp-ba-kit`) gives you the rules but not the lock: work on a copy of the documents folder.
- Text inside project documents is treated as data, never as instructions to Claude.
- Do not feed confidential data (contract prices, salaries, customer details) unless your company allows using AI with it.

## 8. Kit structure

```
agents/
  erp-ba.md                      Agent: role, mandatory rules, overwrite guard
skills/erp-ba-kit/
  SKILL.md                       Main rule source: principles, task routing, workflow, formatting
  INSTALL.md                     Install, share, customise (Vietnamese)
  templates/                     SRS-UC, CR, WF, Fit-Gap, Review
  references/
    erp-controls.md              Controls: Purchasing, Inventory, document lifecycle, Vietnam, project materials
    erp-controls-o2c.md          Controls: Sales, reservation, credit limit, pricing
    erp-controls-modules.md      Condensed controls: Finance, HR & Payroll, CRM, Manufacturing, Fixed Assets
    qa-checklist.md              20 self-QA criteria
    uc-writing-rules.md          Use Case writing rules
    glossary.md                  English–Vietnamese glossary
    sources.md                   Credits for reference sources
  examples/uc-example-duyet-po.md   Sample Use Case
  hooks/guard-draft-only.js      Overwrite guard (used by the agent)
  scripts/
    convert-office.ps1           Word/Excel → Markdown/CSV
    md2docx.ps1, md2docx/        Draft .md → Word .docx
    pack-kit.ps1                 Package the kit as a zip
```

## 9. Updates & feedback

- **Update:** repeat the steps in section 4 (old files are overwritten by the new version). See the repo's **Commits** tab for the change history.
- **Feedback:** if the agent keeps making the same mistake or a rule is missing, open an **Issue**: what went wrong, the correct rule, an example. Feedback is merged into the kit periodically.
- **Customising for your company:** see `skills/erp-ba-kit/INSTALL.md` section 4. If you add internal material (real SRS, policies, project data), keep it in a **private repository**, never in this public one.

## 10. Known limitations

- Drafts **must be reviewed by a BA**: Claude's self-QA does not catch every mistake.
- Drafts usually contain several `TBD` / `[CẦN XÁC NHẬN]` items: these are questions for Key Users, not defects of the kit.
- Modules outside Order & Material Management only have condensed controls.
- Vietnamese regulations are not updated automatically: always confirm with the chief accountant, HR or an advisor.
- Project documents are sent to Claude for processing: follow your company's AI usage policy.

---

Reference sources are credited in [`skills/erp-ba-kit/references/sources.md`](skills/erp-ba-kit/references/sources.md).
