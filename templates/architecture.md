# Architecture — [Project Name]

> **Level:** 1+  
> **Created:** [date]  
> **Based on:** `tech-spec.md`  
> **Status:** Draft / Approved

---

## 1. System Overview

*High-level description of how the system is structured. What are the major components and how do they relate?*

```
[Component A] ──→ [Component B] ──→ [Component C]
                        │
                        ↓
                  [External Service]
```

---

## 2. Component Breakdown

### [Component Name]
- **Responsibility:** 
- **Technology:** 
- **Inputs:** 
- **Outputs:** 
- **Key dependencies:** 

*(repeat per component)*

---

## 3. Data Model

*What data structures does the system use? How is data stored and passed between components?*

```json
{
  "entity": {
    "field": "type — description"
  }
}
```

---

## 4. Integration Points

| System | Type | Direction | Auth method |
|--------|------|-----------|-------------|
| n8n | Orchestration | bidirectional | API key |
| | | | |

---

## 5. Technology Decisions (ADRs)

### Decision: [title]
- **Context:** Why did this decision need to be made?
- **Options considered:** A, B, C
- **Choice:** A
- **Rationale:** Why A over B/C
- **Trade-offs:** What we give up

*(repeat per significant decision)*

---

## 6. Security & Compliance

- Credentials stored in `.env`, never in code
- [GDPR considerations if applicable]
- [Data retention policy]

---

## 7. Deployment & Infrastructure

- **Runs on:** [local / VPS / cloud / client server]
- **Dependencies to install:** 
- **Environment variables required:** see `.env.example`

---

## 8. Known Constraints & Gotchas

*Document edge cases, API quirks, and hard-won learnings here. Updated during development.*

- 
- 

---

## 9. Future Considerations

*Things we deliberately deferred and why.*

- 

---

*→ Next step: Create workflow MDs in `workflows/` and start building tools in `tools/`.*
