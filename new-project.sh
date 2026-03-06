#!/bin/bash

# Studio 19 — New Project Setup Script
# Fetches templates from GitHub and creates a new project locally
#
# Usage: bash new-project.sh <project-name> <level>
# Level: 0 = quick automation / n8n workflow
#        1 = client tool / small app
#        2 = full application
#
# Example: bash new-project.sh harbour-data-enricher 0

set -e

# ── Config ────────────────────────────────────────────────────────────────────
GITHUB_USER="ThomasMeMan2"
FRAMEWORK_REPO="studio19-framework"
GITHUB_RAW="https://raw.githubusercontent.com/${GITHUB_USER}/${FRAMEWORK_REPO}/main"

PROJECT_NAME=${1:-"new-project"}
LEVEL=${2:-0}
TARGET_DIR="$(pwd)/$PROJECT_NAME"

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

# ── Helper ────────────────────────────────────────────────────────────────────
fetch() {
  local remote_path=$1
  local local_path=$2
  mkdir -p "$(dirname "$local_path")"
  if ! curl -fsSL "${GITHUB_RAW}/${remote_path}" -o "$local_path" 2>/dev/null; then
    echo -e "${RED}✗ Failed to fetch: ${remote_path}${NC}"
    exit 1
  fi
  # Replace [Project Name] placeholder (works on both Linux and macOS)
  sed -i "s/\[Project Name\]/${PROJECT_NAME}/g" "$local_path" 2>/dev/null || \
  sed -i '' "s/\[Project Name\]/${PROJECT_NAME}/g" "$local_path" 2>/dev/null || true
}

# ── Start ─────────────────────────────────────────────────────────────────────
echo -e "${BLUE}Studio 19 — Creating project: ${PROJECT_NAME} (Level ${LEVEL})${NC}"
echo ""

if [ -d "$TARGET_DIR" ]; then
  echo -e "${RED}Error: Directory '${PROJECT_NAME}' already exists.${NC}"
  exit 1
fi

mkdir -p "$TARGET_DIR"/{docs,workflows,tools,.tmp}

# ── Fetch from GitHub ─────────────────────────────────────────────────────────
fetch "CLAUDE.md" "$TARGET_DIR/CLAUDE.md"
echo -e "${GREEN}✓ CLAUDE.md${NC}"

fetch "templates/tech-spec.md" "$TARGET_DIR/docs/tech-spec.md"
echo -e "${GREEN}✓ docs/tech-spec.md${NC}"

if [ "$LEVEL" -ge 1 ]; then
  fetch "templates/architecture.md" "$TARGET_DIR/docs/architecture.md"
  echo -e "${GREEN}✓ docs/architecture.md${NC}"
fi

if [ "$LEVEL" -ge 2 ]; then
  fetch "templates/product-brief.md" "$TARGET_DIR/docs/product-brief.md"
  echo -e "${GREEN}✓ docs/product-brief.md${NC}"
fi

fetch "templates/workflow.md" "$TARGET_DIR/workflows/example-workflow.md"
echo -e "${GREEN}✓ workflows/example-workflow.md${NC}"

# ── Create local files ────────────────────────────────────────────────────────
cat > "$TARGET_DIR/.env.example" << 'EOF'
# Copy this file to .env and fill in your values
# NEVER commit .env to git

ANTHROPIC_API_KEY=
N8N_API_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiI4ZGQ2YzEwZS0zNjFlLTRjYmQtYTM0NS00YWM4YjYyZTNjMDYiLCJpc3MiOiJuOG4iLCJhdWQiOiJwdWJsaWMtYXBpIiwianRpIjoiMDdkZTcwN2ItNmNjMi00YmM3LThiY2ItYzg1NTI2YzcwZGJlIiwiaWF0IjoxNzcyNjIwMTY4fQ.AOoEYhbu3r57zagT-DW2LxGKEmCjInCu0ifc3F4hvGI
N8N_BASE_URL=https://n8n.stu19.com/

# Add project-specific keys below
EOF

cp "$TARGET_DIR/.env.example" "$TARGET_DIR/.env"
echo -e "${GREEN}✓ .env + .env.example${NC}"

cat > "$TARGET_DIR/.gitignore" << 'EOF'
.env
.tmp/
__pycache__/
*.pyc
.DS_Store
node_modules/
credentials.json
token.json
EOF
echo -e "${GREEN}✓ .gitignore${NC}"

cat > "$TARGET_DIR/README.md" << EOF
# ${PROJECT_NAME}

> Studio 19 project — Level ${LEVEL}

## Quick Start

\`\`\`bash
cp .env.example .env
# Fill in .env with your API keys
\`\`\`

## Checklist

$([ "$LEVEL" -ge 2 ] && echo "- [ ] \`docs/product-brief.md\` — complete before tech spec")
- [ ] \`docs/tech-spec.md\` — define requirements before building
$([ "$LEVEL" -ge 1 ] && echo "- [ ] \`docs/architecture.md\` — define system design before coding")
- [ ] \`workflows/\` — add workflow MDs for each task type
- [ ] \`tools/\` — add Python scripts for deterministic execution

## Structure

\`\`\`
docs/         # Specs and architecture (source of truth)
workflows/    # Markdown SOPs
tools/        # Python scripts
.tmp/         # Temporary files (disposable)
\`\`\`
EOF
echo -e "${GREEN}✓ README.md${NC}"

# ── Done ──────────────────────────────────────────────────────────────────────
echo ""
echo -e "${BLUE}Project ready at: ${TARGET_DIR}${NC}"
echo ""
echo -e "${YELLOW}Next steps:${NC}"

if [ "$LEVEL" -ge 2 ]; then
  echo "  1. Open ${PROJECT_NAME}/ in Claude Code"
  echo "  2. Set Plan Mode ON"
  echo "  3. Say: 'Read CLAUDE.md, then help me complete docs/product-brief.md for: [describe your idea]'"
  echo "  4. product-brief → tech-spec → architecture → build"
elif [ "$LEVEL" -eq 1 ]; then
  echo "  1. Open ${PROJECT_NAME}/ in Claude Code"
  echo "  2. Set Plan Mode ON"
  echo "  3. Say: 'Read CLAUDE.md, then help me complete docs/tech-spec.md for: [describe your idea]'"
  echo "  4. tech-spec → architecture → build"
else
  echo "  1. Open ${PROJECT_NAME}/ in Claude Code"
  echo "  2. Set Plan Mode ON"
  echo "  3. Say: 'Read CLAUDE.md, then help me complete docs/tech-spec.md for: [describe your idea]'"
  echo "  4. tech-spec → build"
fi
