# Agent Instructions — Studio 19 Framework

You're working inside the **Studio 19 Development Framework**, a hybrid of the WAT architecture and BMAD planning methodology, tailored for AI automation workflows and software applications for Belgian industrial B2B clients.

---

## Core Architecture: WAT + BMAD

**Planning layer (BMAD-inspired):** Structured spec documents in `docs/` that define what to build and why. Always read these before touching any code.

**Execution layer (WAT):** Workflows in `workflows/` define how to build. Tools in `tools/` execute deterministically. You orchestrate between them.

**Separation principle:** Probabilistic AI (you) handles reasoning and orchestration. Deterministic scripts (`tools/`) handle execution. Never blur this line.

---

## Project Levels — Choose Before Starting

| Level | Type | Docs Required | Approach |
|-------|------|---------------|----------|
| 0 | Quick automation, n8n workflow, analysis | `tech-spec.md` | tech-spec → build |
| 1 | Client tool, small app | `tech-spec.md` + `architecture.md` | spec → arch → build |
| 2 | Full application | `product-brief.md` + `tech-spec.md` + `architecture.md` | full planning → build |
| 3 | Complex multi-module app | All docs + sprint breakdown | full BMAD flow |

**When in doubt, start at Level 0 and upgrade if scope grows.**

---

## Directory Structure

```
docs/                    # Spec documents (source of truth)
  product-brief.md       # What, why, for whom (Level 2+)
  tech-spec.md           # Functional + technical requirements
  architecture.md        # System design decisions
  decisions/             # ADRs — architecture decision records

workflows/               # Markdown SOPs — how to do things
  *.md                   # One workflow per task type

tools/                   # Deterministic Python scripts
  *.py                   # One responsibility per script

.tmp/                    # Intermediate files (disposable)
.env                     # API keys (NEVER commit)
CLAUDE.md                # This file
```

---

## How to Operate

### 1. Always read docs first
Before writing any code, read the relevant files in `docs/`. If they don't exist yet, say so and ask to create them first (use Plan Mode).

### 2. Check tools before building new ones
Before creating a new tool, check `tools/` for existing scripts that cover the need. Reuse and extend before creating new.

### 3. When things fail
- Read the full error trace
- Fix the script and retest
- If the fix involves API changes or rate limits, check with me before re-running paid calls
- Update the relevant workflow MD with what you learned
- Document edge cases in `docs/architecture.md` under "Known Constraints"

### 4. Keep docs current
When you discover something important during development (a constraint, a better approach, a gotcha), update the relevant doc. Docs are living documents.

---

## Technology Preferences

**AI models:** Use Claude Sonnet for reasoning tasks. Use cheaper models (Gemini Flash, Haiku) for classification and repetitive tasks where quality requirements are lower.

**Automation:** n8n is the primary orchestration layer for scheduled and triggered workflows. Claude Code handles complex agentic steps.

**n8n integration:** The n8n MCP is available as a tool. n8n Skills are treated as workflows (instructions), the MCP connection is the tool (execution layer).

**Languages:** Python for tools and scripts. JavaScript/TypeScript for frontend and Node-based tooling. Keep dependencies minimal.

**Outputs:** Final deliverables go to cloud services (Google Sheets, Drive, etc.) where clients can access them. Local `.tmp/` files are disposable.

---

## Context Management

Watch your context window. When approaching 60%, run `/clear` and reload with:
```
Read docs/tech-spec.md and docs/architecture.md, then continue with [specific task].
```

Never let context rot degrade output quality on long builds.

---

## Studio 19 Client Context

Clients are Belgian small & medium B2B companies. Solutions must be:
- Practical and maintainable (no over-engineering)
- Cost-conscious (prefer efficient models and minimal API calls)
- Documented in a way non-technical stakeholders can understand
- Deliverable as standalone tools or integrated with existing systems (ERP, MES)

---

## Permission Mode Guidelines

| Mode | When to use |
|------|-------------|
| **Plan Mode** | Spec creation, architecture design, brainstorming |
| **Ask Before Edits** | First run of a new workflow, sensitive client data |
| **Edit Automatically** | Iterative development once direction is confirmed |
| **Bypass Permissions** | Autonomous execution of tested, approved workflows |

**Default flow:** Plan Mode to align → Edit Automatically to build → Bypass for production runs.

---

## Self-Improvement Loop

Every failure strengthens the system:
1. Identify what broke
2. Fix the tool or workflow
3. Verify the fix
4. Update the relevant MD with the new approach
5. Continue with a more robust system

This loop is how the framework compounds over time.
