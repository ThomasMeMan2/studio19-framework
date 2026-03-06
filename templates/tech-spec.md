# Technical Specification — [Project Name]

> **Level:** [0 / 1 / 2+]  
> **Created:** [date]  
> **Based on:** [product-brief.md / direct brief]  
> **Status:** Draft / Approved

---

## 1. Overview

*One paragraph summary of what this builds and why.*

---

## 2. Functional Requirements

*What must the system do?*

| ID | Requirement | Priority | Notes |
|----|-------------|----------|-------|
| FR-001 | | Must | |
| FR-002 | | Should | |
| FR-003 | | Could | |

---

## 3. Non-Functional Requirements

| ID | Category | Requirement |
|----|----------|-------------|
| NFR-001 | Performance | [e.g., process 1000 records in < 30s] |
| NFR-002 | Security | [e.g., no credentials in code, GDPR compliant] |
| NFR-003 | Reliability | [e.g., retry on failure, dead-letter queue] |
| NFR-004 | Maintainability | [e.g., modular tools, documented workflows] |

---

## 4. Inputs & Outputs

**Inputs:**

| Input | Source | Format | Example |
|-------|--------|--------|---------|
| | | | |

**Outputs:**

| Output | Destination | Format | Example |
|--------|-------------|--------|---------|
| | | | |

---

## 5. Tech Stack

| Layer | Choice | Rationale |
|-------|--------|-----------|
| Orchestration | [n8n / Claude Code / Python] | |
| AI Model | [Claude Sonnet / Gemini Flash] | |
| Data storage | [Google Sheets / Postgres / JSON] | |
| External APIs | | |

---

## 6. Workflow / Process Flow

*Step-by-step description of what happens from trigger to output.*

1. 
2. 
3. 

*Or include a simple diagram:*

```
[Trigger] → [Step 1] → [Step 2] → [Decision] → [Output A / Output B]
```

---

## 7. Error Handling

| Scenario | Expected Behavior |
|----------|-------------------|
| API timeout | Retry 3x with exponential backoff |
| Invalid input | Log error, skip record, continue |
| | |

---

## 8. Edge Cases

- 
- 

---

## 9. Out of Scope

*Explicitly list what this spec does NOT cover.*

- 

---

## 10. Acceptance Criteria

*When is this done?*

- [ ] 
- [ ] 
- [ ] 

---

*→ Next step: Create `architecture.md` (Level 1+) or start building directly (Level 0).*
