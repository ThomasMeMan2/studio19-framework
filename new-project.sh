#!/bin/bash

# Studio 19 — New Project Setup Script
# Usage: ./new-project.sh <project-name> <level>
# Level: 0, 1, or 2
# Example: ./new-project.sh beacon-news-scraper 1

set -e

PROJECT_NAME=${1:-"new-project"}
LEVEL=${2:-0}
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET_DIR="$(pwd)/$PROJECT_NAME"

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${BLUE}Studio 19 — Creating project: ${PROJECT_NAME} (Level ${LEVEL})${NC}"
echo ""

# Create directory structure
mkdir -p "$TARGET_DIR"/{docs,workflows,tools,.tmp}

# Copy CLAUDE.md
cp "$SCRIPT_DIR/CLAUDE.md" "$TARGET_DIR/CLAUDE.md"
echo -e "${GREEN}✓ CLAUDE.md${NC}"

# Create .env and .env.example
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

# Create .gitignore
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

# Always create tech-spec.md (all levels)
cp "$SCRIPT_DIR/templates/tech-spec.md" "$TARGET_DIR/docs/tech-spec.md"
sed -i "s/\[Project Name\]/$PROJECT_NAME/g" "$TARGET_DIR/docs/tech-spec.md"
echo -e "${GREEN}✓ docs/tech-spec.md${NC}"

# Level 1+: add architecture.md
if [ "$LEVEL" -ge 1 ]; then
  cp "$SCRIPT_DIR/templates/architecture.md" "$TARGET_DIR/docs/architecture.md"
  sed -i "s/\[Project Name\]/$PROJECT_NAME/g" "$TARGET_DIR/docs/architecture.md"
  echo -e "${GREEN}✓ docs/architecture.md${NC}"
fi

# Level 2+: add product-brief.md
if [ "$LEVEL" -ge 2 ]; then
  cp "$SCRIPT_DIR/templates/product-brief.md" "$TARGET_DIR/docs/product-brief.md"
  sed -i "s/\[Project Name\]/$PROJECT_NAME/g" "$TARGET_DIR/docs/product-brief.md"
  echo -e "${GREEN}✓ docs/product-brief.md${NC}"
fi

# Create example workflow
cp "$SCRIPT_DIR/templates/workflow.md" "$TARGET_DIR/workflows/example-workflow.md"
echo -e "${GREEN}✓ workflows/example-workflow.md${NC}"

# Create README
cat > "$TARGET_DIR/README.md" << EOF
# $PROJECT_NAME

> Studio 19 project — Level $LEVEL

## Quick Start

\`\`\`bash
cp .env.example .env
# Fill in .env with your API keys
\`\`\`

## Project Level: $LEVEL

$([ "$LEVEL" -ge 2 ] && echo "- [ ] \`docs/product-brief.md\` — complete before tech spec" || echo "")
- [ ] \`docs/tech-spec.md\` — define requirements before building
$([ "$LEVEL" -ge 1 ] && echo "- [ ] \`docs/architecture.md\` — define system design before coding" || echo "")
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

# Initialize git
cd "$TARGET_DIR"
git init -q
git add .
git commit -q -m "Initial project structure — Studio 19 Framework (Level $LEVEL)"

echo ""
echo -e "${GREEN}✓ Git repository initialized${NC}"
echo ""
echo -e "${BLUE}Project ready at: ${TARGET_DIR}${NC}"
echo ""
echo -e "${YELLOW}Next steps:${NC}"

if [ "$LEVEL" -ge 2 ]; then
  echo "  1. Open in Claude Code"
  echo "  2. Set Plan Mode ON"
  echo "  3. Say: 'Read CLAUDE.md, then help me complete docs/product-brief.md for this project: [describe your idea]'"
  echo "  4. After product brief: complete docs/tech-spec.md"
  echo "  5. After tech spec: complete docs/architecture.md"
  echo "  6. Switch to Edit Automatically and start building"
elif [ "$LEVEL" -eq 1 ]; then
  echo "  1. Open in Claude Code"
  echo "  2. Set Plan Mode ON"
  echo "  3. Say: 'Read CLAUDE.md, then help me complete docs/tech-spec.md for this project: [describe your idea]'"
  echo "  4. After tech spec: complete docs/architecture.md"
  echo "  5. Switch to Edit Automatically and start building"
else
  echo "  1. Open in Claude Code"
  echo "  2. Set Plan Mode ON"
  echo "  3. Say: 'Read CLAUDE.md, then help me complete docs/tech-spec.md for this project: [describe your idea]'"
  echo "  4. Switch to Bypass Permissions and build"
fi
