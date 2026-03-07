# Studio 19 Development Framework

Een gestructureerde aanpak voor het bouwen van agentic workflows en software applicaties met Claude Code. Gebaseerd op WAT (Nate Herk) + BMAD planning methodologie, aangepast voor Studio 19.

---

## Wat is dit framework?

Het framework combineert twee complementaire benaderingen:

**BMAD (planning):** Gestructureerde spec-documenten die definiëren *wat* je bouwt en *waarom*. Elke fase produceert een concreet Markdown artifact als input voor de volgende fase.

**WAT (executie):** Workflows definiëren *hoe* je bouwt. Tools voeren deterministisch uit. Claude Code orkestreert ertussen.

**Kernprincipe:** Probabilistische AI (Claude) voor redeneren en orkestreren. Deterministische scripts (`tools/`) voor uitvoeren.

```
IDEE
  |
  v
[Plan Mode] --> product-brief.md --> tech-spec.md --> architecture.md
                                                            |
                                                            v
[Build Mode] --> workflows/ + tools/ --> werkende applicatie + documentatie
```

---

## Installatie

### Vereisten

- Claude Code (VS Code of Cursor extensie)
- PowerShell (Windows) of Bash (Mac/Linux)
- Git

### Eenmalige setup

**1. Maak een globaal env bestand aan met je API keys:**

```
C:\Users\<jouw-naam>\.studio19\.env
```

Inhoud:
```
ANTHROPIC_API_KEY=jouw-key
N8N_API_KEY=jouw-key
N8N_BASE_URL=https://jouw-n8n-url/
```

Dit bestand wordt automatisch gekopieerd naar elk nieuw project. Het staat nooit op GitHub.

**2. Download het setup script:**

```powershell
Invoke-WebRequest -Uri "https://raw.githubusercontent.com/ThomasMeMan2/studio19-framework/main/new-project.ps1" -OutFile "new-project.ps1"
Unblock-File ".\new-project.ps1"
```

Of sla het script op in een vaste map zodat je het altijd kan aanroepen:
```
C:\Users\thoma\studio19-framework\new-project.ps1
```

---

## Een nieuw project aanmaken

```powershell
& "C:\Users\thoma\studio19-framework\new-project.ps1" <projectnaam> <level>
```

Voorbeelden:
```powershell
& "C:\Users\thoma\studio19-framework\new-project.ps1" news-digest 0
& "C:\Users\thoma\studio19-framework\new-project.ps1" client-dashboard 1
& "C:\Users\thoma\studio19-framework\new-project.ps1" supply-chain-app 2
```

Het script maakt automatisch aan:
- Volledige mapstructuur
- Relevante doc-templates op basis van het gekozen level
- `.env` gevuld met je globale API keys
- `.env.example`, `.gitignore`, `README.md`

---

## Project levels

Het level bepaalt hoeveel planning je doet voor je begint met bouwen. Kies zo laag als verantwoord — je kan altijd upgraden als de scope groeit.

---

### Level 0 — Quick automation / n8n workflow

**Wanneer gebruiken:**
Voor afgebakende, enkelvoudige taken waarbij de tech stack gekend is en de logica relatief eenvoudig is. Geen complexe architectuur nodig.

**Typische projecten:**
- Dagelijkse nieuwsdigest
- Lead enrichment workflow
- Rapport generator
- n8n workflow met AI-stap

**Docs aangemaakt:**
- `docs/tech-spec.md`

**Flow:**
```
tech-spec.md --> workflows/ --> tools/ --> werkende workflow
```

**Startprompt in Claude Code:**
```
Read CLAUDE.md, then help me complete docs/tech-spec.md for this project: [beschrijf je idee]
```

---

### Level 1 — Client tool / kleine applicatie

**Wanneer gebruiken:**
Voor projecten met meerdere componenten, integraties met externe systemen, of client-specifieke logica waarbij de architectuurkeuzes niet triviaal zijn.

**Typische projecten:**
- Dashboard voor één klant
- Data pipeline met meerdere bronnen
- Standalone tool met UI
- Chatbot of RAG systeem

**Docs aangemaakt:**
- `docs/tech-spec.md`
- `docs/architecture.md`

**Flow:**
```
tech-spec.md --> architecture.md --> workflows/ --> tools/ --> applicatie
```

**Startprompt in Claude Code:**
```
Read CLAUDE.md, then help me complete docs/tech-spec.md for this project: [beschrijf je idee]
```
Na goedkeuring van de tech spec:
```
Now help me complete docs/architecture.md based on the tech spec.
```

---

### Level 2 — Volwaardige applicatie

**Wanneer gebruiken:**
Voor complexere producten met meerdere gebruikerstypes, uitgebreide business logic, of herbruikbare platformoplossingen. De extra planningsfase loont hier duidelijk.

**Typische projecten:**
- SaaS product
- Platformoplossing voor meerdere klanten
- Multi-module applicatie
- Productoplossing met langere levensduur

**Docs aangemaakt:**
- `docs/product-brief.md`
- `docs/tech-spec.md`
- `docs/architecture.md`

**Flow:**
```
product-brief.md --> tech-spec.md --> architecture.md --> workflows/ --> tools/ --> applicatie
```

**Startprompt in Claude Code:**
```
Read CLAUDE.md, then help me complete docs/product-brief.md for this project: [beschrijf je idee]
```
Daarna stap voor stap: product-brief goedkeuren, tech-spec invullen, architectuur uitwerken, dan bouwen.

---

## Stap-voor-stap werkwijze

### Fase 1 — Planning (Plan Mode AAN)

1. Open het project in Claude Code (VS Code of Cursor)
2. Zet **Plan Mode** aan
3. Stuur de startprompt op basis van je project level
4. Werk samen met Claude door de spec-documenten
5. Keur elk document goed voor je naar het volgende gaat

> Docs zijn je contracten. Een goede spec vermindert trial/error meer dan welk ander hulpmiddel.

### Fase 2 — Executie (Plan Mode UIT)

1. Zet Plan Mode uit
2. Kies permission mode:
   - Eerste build: **Ask Before Edits**
   - Iteratieve ontwikkeling: **Edit Automatically**
   - Geautomatiseerde runs: **Bypass Permissions**
3. Stuur Claude naar de specs en workflows:
```
Read docs/tech-spec.md and docs/architecture.md.
Check workflows/ for the relevant workflow.
Start building. Begin with the tools/ scripts we need.
```

### Fase 3 — Documentatie

Na de build:
```
Update docs/architecture.md with anything important you learned.
Create a deployment guide in docs/deployment.md.
Commit the changes with a meaningful commit message.
```

---

## Projectstructuur

```
project/
├── CLAUDE.md                  # Agent instructies (automatisch meegekopieerd)
├── .env                       # API keys (nooit op Git)
├── .env.example               # Template zonder waarden
├── .gitignore
├── README.md
├── docs/
│   ├── product-brief.md       # Wat, waarom, voor wie (Level 2)
│   ├── tech-spec.md           # Functionele + technische vereisten
│   ├── architecture.md        # Systeemontwerp en beslissingen
│   └── deployment.md          # Deployinstructies (na build)
├── workflows/
│   └── *.md                   # Markdown SOPs per taaktype
├── tools/
│   └── *.py                   # Python scripts voor deterministische uitvoering
└── .tmp/                      # Tijdelijke bestanden (wegwerpbaar)
```

---

## n8n integratie

Voeg de [n8n-mcp](https://github.com/czlonkowski/n8n-mcp) toe aan je Claude Code setup voor directe toegang tot je n8n instance.

**Conceptueel verschil:**
- n8n MCP connectie = **tool** (deterministisch, voert uit)
- Workflow MD die beschrijft hoe Claude n8n moet gebruiken = **workflow** (instructies)

**Wanneer n8n, wanneer Claude Code:**

| Taak | Gebruik |
|------|---------|
| Scheduled triggers, webhooks | n8n |
| HTTP requests, API calls | n8n |
| Emails, Slack, Google Sheets | n8n |
| Complex redeneerwerk, analyse | Claude Code |
| Ongestructureerde data verwerken | Claude Code |
| Code genereren of aanpassen | Claude Code |

---

## Context management

De context window is de grootste bottleneck bij lange builds.

- Bij **60% context:** voer `/clear` uit in Claude Code
- Na `/clear` herlaad met:
```
Read docs/tech-spec.md and docs/architecture.md.
We were working on [specifieke taak]. Continue from where we left off.
```

---

## Tips

- **Commit na elke werkende stap** — niet na elk bestand, maar na elke stap die werkt
- **Laat Claude fouten zelf oplossen** — grijp pas in na 2-3 mislukte pogingen
- **Update docs tijdens de build** — als iets verandert, pas de doc aan
- **n8n Skills horen in workflows/, niet in tools/** — het zijn instructies, geen executie
- **Vermijd over-engineering voor Level 0** — een goede tech spec + 3 Python scripts klopt beter dan een overgedocumenteerde architectuur
