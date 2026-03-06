# Workflow: [Workflow Name]

> **Created:** [date]  
> **Last updated:** [date]  
> **Used by:** [which projects / contexts]

---

## Objective

*What does this workflow accomplish? One sentence.*

---

## Required Inputs

| Input | Source | Format | Required |
|-------|--------|--------|----------|
| | | | Yes/No |

---

## Steps

1. **[Step name]**  
   [Description of what to do. Be specific enough that the agent can execute without asking clarifying questions.]  
   Tool: `tools/[script].py`  
   Output: `[what this step produces]`

2. **[Step name]**  
   [Description]  
   Tool: `tools/[script].py`  
   Output: `[what this step produces]`

3. **[Decision point]**  
   If [condition A]: proceed to step 4  
   If [condition B]: proceed to step 6

---

## Expected Output

*What does success look like?*

- 
- 

---

## Error Handling

| Error | Action |
|-------|--------|
| [specific error] | [what to do] |
| Tool fails after 3 retries | Log to `.tmp/errors.log`, notify user |

---

## Edge Cases & Learnings

*Updated during use. Document rate limits, API quirks, timing issues, etc.*

- 

---

## Tools Used

- `tools/[name].py` — [one line description]
- `tools/[name].py` — [one line description]
