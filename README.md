# Studio 19 Development Framework — Complete Guide

> Een gestructureerde aanpak voor het bouwen van agentic workflows en software applicaties met Claude Code, gebaseerd op WAT (Nate Herk) + BMAD planning methodologie.

---

## Inhoud

1. [Conceptueel overzicht](#1-conceptueel-overzicht)
2. [Repository setup](#2-repository-setup)
3. [Project levels](#3-project-levels)
4. [Stap-voor-stap proces](#4-stap-voor-stap-proces)
5. [Claude Code configuratie](#5-claude-code-configuratie)
6. [n8n integratie](#6-n8n-integratie)
7. [CLI vs Chat interface](#7-cli-vs-chat-interface)
8. [Praktisch voorbeeld](#8-praktisch-voorbeeld)
9. [Tips en valkuilen](#9-tips-en-valkuilen)

---

## 1. Conceptueel overzicht

Het framework combineert twee complementaire benaderingen:

**BMAD (planning):** Gestructureerde spec-documenten die definiëren *wat* je bouwt en *waarom*. Elke fase produceert een concreet MD artifact als input voor de volgende fase.

**WAT (executie):** Workflows definiëren *hoe* je bouwt. Tools voeren deterministisch uit. Claude Code orchestreert ertussen.

```
IDEE
  ↓
[Plan Mode] → product-brief.md → tech-spec.md → architecture.md
                                                        ↓
[Edit/Bypass] → workflows/ + tools/ → werkende applicatie + documentatie
```

**Kernprincipe:** Probabilistische AI (Claude) voor redeneren en orkestreren. Deterministische scripts (`tools/`) voor uitvoeren. Nooit verwarren.

---

## 2. Repository setup

### De framework repo (éénmalig)

Dit is je "moederrepo" met templates en het setup-script. Sla dit op als je persoonlijke toolbox.

```
studio19-framework/
├── CLAUDE.md                  # Master agent instructies
├── new-project.sh             # Setup script voor nieuwe projecten
└── templates/
    ├── product-brief.md
    ├── tech-spec.md
    ├── architecture.md
    └── workflow.md
```

**Setup:**

```bash
# Clone of maak lokaal aan
mkdir studio19-framework
cd studio19-framework
bash new-project.sh beacon-news-digest 0

# Push naar GitHub als privé repo
git init
git remote add origin https://github.com/[jouw-username]/studio19-framework.git
git push -u origin main
```

### Een nieuw project aanmaken

```bash
# Vanuit de framework directory
bash new-project.sh <projectnaam> <level>

# Voorbeelden:
bash new-project.sh beacon-news-scraper 0       # n8n workflow
bash new-project.sh client-dashboard 1          # kleinere applicatie  
bash new-project.sh supply-chain-optimizer 2    # volwaardige applicatie
```

Het script maakt automatisch aan:
- Volledige mapstructuur
- Relevante doc-templates (op basis van level)
- `.env` + `.env.example`
- `.gitignore`
- `README.md`
- Initiële git commit

---

## 3. Project levels

Kies het level **vóór** je begint. Houd het zo laag als verantwoord.

### Level 0 — Quick automation / n8n workflow

**Wanneer:** Eén duidelijk afgebakende taak, bekende tech stack, geen complexe architectuur nodig.

**Docs:** `tech-spec.md` (verplicht)

**Flow:**
```
tech-spec.md → workflows/ → tools/ → werkende workflow
```

**Typisch:** The Beacon nieuwsdigest, lead enrichment workflow, rapport generator.

---

### Level 1 — Client tool / kleine applicatie

**Wanneer:** Meerdere componenten, integraties met externe systemen, client-specifieke logica.

**Docs:** `tech-spec.md` + `architecture.md`

**Flow:**
```
tech-spec.md → architecture.md → workflows/ → tools/ → applicatie
```

**Typisch:** Dashboard voor één klant, data pipeline met meerdere bronnen, standalone tool.

---

### Level 2 — Volwaardige applicatie

**Wanneer:** Meerdere gebruikerstypes, complexe business logic, herbruikbaar product.

**Docs:** `product-brief.md` + `tech-spec.md` + `architecture.md`

**Flow:**
```
product-brief.md → tech-spec.md → architecture.md → sprint breakdown → bouw
```

**Typisch:** SaaS product, platformoplossing voor meerdere klanten.

---

## 4. Stap-voor-stap proces

### Fase 1: Planning (Plan Mode AAN)

**Stap 1 — Open het project in Claude Code**

```bash
cd /pad/naar/project
code .   # of cursor .
```

Zet Plan Mode aan (Settings → Claude Code → Plan Mode).

**Stap 2 — Initialiseer de agent**

Eerste bericht naar Claude Code:

```
Read CLAUDE.md first. Then help me complete the planning docs for this project.

Here's my idea: [beschrijf je idee in gewone taal — wat, voor wie, waarom]

Project level: [0/1/2]
```

Claude Code zal:
- CLAUDE.md lezen en bevestigen
- De juiste doc-templates identificeren
- Gerichte vragen stellen om de specs te vervolledigen

**Stap 3 — Doorloop de spec-documenten**

*Voor Level 0:*
```
Nu: Help me docs/tech-spec.md invullen.
```

*Voor Level 1:*
```
Stap 1: Help me docs/tech-spec.md invullen.
[na goedkeuring]
Stap 2: Help me docs/architecture.md uitwerken op basis van de tech spec.
```

*Voor Level 2:*
```
Stap 1: Help me docs/product-brief.md invullen.
[na goedkeuring]
Stap 2: Leid de tech spec af uit de product brief.
[na goedkeuring]
Stap 3: Ontwerp de architectuur op basis van de tech spec.
```

> **Belangrijk:** Keur elk document goed voor je naar het volgende gaat. Docs zijn je contracten.

**Stap 4 — Workflows definiëren**

Nog steeds in Plan Mode:

```
Op basis van de tech spec en architectuur: welke workflows hebben we nodig? 
Maak een lijst en schrijf dan de MD voor elke workflow.
```

Claude maakt `workflows/[naam].md` bestanden aan op basis van de templates.

---

### Fase 2: Executie (Plan Mode UIT)

**Stap 5 — Switch permission mode**

Zet Plan Mode UIT. Kies op basis van comfort:
- Eerste build van een nieuw project: "Ask Before Edits"
- Iteratieve ontwikkeling: "Edit Automatically"  
- Geautomatiseerde runs: "Bypass Permissions"

**Stap 6 — Start de build**

```
Read docs/tech-spec.md and docs/architecture.md.
Then check workflows/ for the relevant workflow.
Start building. Begin with the tools/ scripts we need.
```

Claude Code zal:
1. Specs lezen
2. Tools aanmaken in `tools/`
3. Dependencies installeren
4. Testen en fouten zelfstandig oplossen
5. Workflows updaten met geleerde lessen

**Stap 7 — Itereer**

Na elke significante stap:

```
Wat is de status? Wat werkt, wat niet?
Update architecture.md met eventuele nieuwe inzichten.
```

---

### Fase 3: Documentatie (automatisch)

Na de build:

```
Generate a summary of what was built. 
Update docs/architecture.md section "Known Constraints" with anything you learned.
Create a brief deployment guide in docs/deployment.md.
```

---

## 5. Claude Code configuratie

### Context management

De context window is je grootste bottleneck bij lange builds. Regels:

- **Bij 60% context:** Voer `/clear` uit
- **Na `/clear`:** Herlaad met specifieke context:
  ```
  Read docs/tech-spec.md and docs/architecture.md.
  We were working on [specifieke taak]. Continue from where we left off.
  ```
- **Gebruik sub-tasks:** Voor grote builds, splits op in aparte Claude Code sessies per component

### Handige prompts

**Sessie starten:**
```
Read CLAUDE.md. Then read docs/[relevant-doc].md. 
Confirm what we're building and what the next step is.
```

**Na een fout:**
```
Something broke. Read the error, fix it, and update the relevant workflow MD 
with what you learned so this doesn't happen again.
```

**Halverwege een build:**
```
Give me a brief status: what's done, what's in progress, what's next.
```

**Afsluiten:**
```
Before we stop: update docs/architecture.md with anything important you learned today.
Commit the changes with a meaningful commit message.
```

---

## 6. n8n integratie

### n8n MCP als tool

Voeg de [n8n-mcp](https://github.com/czlonkowski/n8n-mcp) toe aan je Claude Code setup. Dit geeft Claude directe toegang tot je n8n instance.

**Configuratie in `.env`:**
```
N8N_API_KEY=jouw-api-key
N8N_BASE_URL=http://localhost:5678
```

**Conceptueel verschil:**
- n8n MCP connectie = **tool** (deterministisch, voert uit)
- Workflow MD die beschrijft hoe Claude n8n moet gebruiken = **workflow** (instructies)

### Wanneer n8n, wanneer Claude Code?

| Taak | Gebruik |
|------|---------|
| Scheduled triggers, webhooks | n8n |
| HTTP requests, API calls | n8n |
| Emails, Slack, Google Sheets | n8n |
| Complex redeneerwerk, analyse | Claude Code |
| Ongestructureerde data verwerken | Claude Code |
| Code genereren of aanpassen | Claude Code |

**Typisch patroon:** n8n als orchestrator voor het grotere geheel → Claude Code als intelligente stap voor de complexe delen.

### n8n workflow als Level 0 project

Voor een n8n workflow die je via Claude Code bouwt:

```
docs/tech-spec.md    ← beschrijft wat de workflow moet doen
workflows/build-n8n-workflow.md  ← instructies voor Claude om de n8n workflow te bouwen
tools/n8n_api.py     ← Python wrapper om n8n API aan te spreken (optioneel naast MCP)
```

---

## 7. CLI vs Chat interface

### Wanneer CLI gebruiken

```bash
# Autonome uitvoering van een workflow
claude -p "Read CLAUDE.md and workflows/daily-report.md. Run the workflow."

# Non-interactief in scripts of n8n
claude -p "Process this data: $(cat .tmp/input.json)"

# Specifieke bestanden meegeven zonder volledige context
claude --files docs/tech-spec.md -p "Identify missing requirements"
```

**Voordelen CLI:**
- Volledige controle over context (geen context rot)
- Integreerbaar in scripts, cron jobs, n8n Execute Command nodes
- Goedkoper bij lange autonome runs

**Voordelen Chat interface:**
- Interactief, iteratief — beter voor planning en spec-fases
- Visuele feedback op wat Claude doet
- Eenvoudiger voor Plan Mode en brainstormen

**Aanbeveling:** Chat voor planning (Fase 1), CLI voor productie-runs (Fase 3).

---

## 8. Praktisch voorbeeld

### The Beacon — dagelijkse nieuwsdigest (Level 0)

**Stap 1:** Project aanmaken
```bash
./new-project.sh beacon-news-digest 0
```

**Stap 2:** Claude Code openen, Plan Mode aan
```
Read CLAUDE.md. Help me complete docs/tech-spec.md.

Here's the project: A daily news digest for the Antwerp business region. 
It scrapes RSS feeds, classifies articles by topic using AI, 
deduplicates, and sends a formatted digest via email every morning.
```

**Stap 3:** Tech spec doorwerken met Claude, goedkeuren.

**Stap 4:** Workflows definiëren
```
Based on the tech spec, what workflows do we need? Create the workflow MDs.
```

**Stap 5:** Plan Mode uit, Bypass Permissions aan
```
Read docs/tech-spec.md and workflows/. 
Build the tools we need. Start with the RSS scraper.
```

**Stap 6:** Na de build
```
Update docs/tech-spec.md acceptance criteria — check what's done.
Add a section in docs/ for deployment instructions.
```

---

## 9. Tips en valkuilen

**Vervolledige specs voor je begint.** Een halfafgewerkte tech spec kost meer tijd dan hem goed doen. Claude zal anders halverwege de build aannames doen die je later moet rechtzetten.

**Commit na elke werkende stap.** Niet na elke bestand, maar na elke stap die werkt. Zo kan je altijd terug.

**Laat Claude zijn eigen fouten oplossen.** Geef hem de ruimte om errors te debuggen. Grijp pas in als hij na 2-3 pogingen vaststaat. Dit is het self-improvement loop principe.

**Behandel docs/ als source of truth.** Als iets verandert tijdens de build (nieuwe constraint, betere aanpak), update dan de doc. Docs die niet meer kloppen zijn gevaarlijker dan geen docs.

**Gebruik `/clear` proactief.** Wacht niet tot context 90% vol is. Bij 60% is het een goede gewoonte.

**n8n Skills horen in workflows/, niet in tools/.** Ze zijn instructies, geen executie. De MCP connectie is de tool.

**Vermijd over-engineering voor Level 0 projecten.** Een workflow met 3 Python scripts en een goede tech spec is beter dan een overgedocumenteerde architectuur voor iets eenvoudigs.
