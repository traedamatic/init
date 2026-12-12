#!/bin/bash

set -e

REPO_RAW="https://raw.githubusercontent.com/traedamatic/init/main"

if [ ! -f code_guidelines.md ]; then
  echo "Error: code_guidelines.md not found in $(pwd)."
  echo "Run this from the root of a project initialized with init.sh."
  exit 1
fi

echo "Updating code_guidelines.md and dev-workflow.md..."
curl -fsSL -o code_guidelines.md "$REPO_RAW/code_guidelines.md"
echo "  - Updated code_guidelines.md"
curl -fsSL -o dev-workflow.md "$REPO_RAW/dev-workflow.md"
echo "  - Updated dev-workflow.md"
if [ -f CLAUDE.md ] && ! grep -q '^@dev-workflow\.md' CLAUDE.md; then
  echo "  ! CLAUDE.md does not import it yet — add these lines to CLAUDE.md:"
  echo "      ## Dev workflow"
  echo "      @dev-workflow.md"
fi

CLAUDE_COMMANDS_DIR="$HOME/.claude/commands"
mkdir -p "$CLAUDE_COMMANDS_DIR"

echo "Updating Claude Code commands..."
for cmd in el-create-ticket el-dev-loop; do
  curl -fsSL -o "$CLAUDE_COMMANDS_DIR/$cmd.md" "$REPO_RAW/commands/$cmd.md"
  echo "  - Updated /$cmd"
done

echo ""
echo "Update complete."
echo "  - code_guidelines.md and dev-workflow.md refreshed in $(pwd)"
echo "  - el-create-ticket, el-dev-loop refreshed in $CLAUDE_COMMANDS_DIR"
echo ""

if [ -d .git ] || git rev-parse --git-dir >/dev/null 2>&1; then
  if git diff --quiet -- code_guidelines.md && git diff --cached --quiet -- code_guidelines.md \
     && git ls-files --error-unmatch dev-workflow.md >/dev/null 2>&1 && git diff --quiet -- dev-workflow.md; then
    echo "No changes to code_guidelines.md or dev-workflow.md — skipping commit."
  else
    echo "Committing updated code_guidelines.md and dev-workflow.md..."
    git add code_guidelines.md dev-workflow.md
    git commit -m "chore: sync code_guidelines.md and dev-workflow.md from traedamatic/init

Pulled latest files from $REPO_RAW via update.sh."
    echo "  - Created commit for code_guidelines.md and dev-workflow.md"
  fi
else
  echo "Not a git repository — skipping commit."
  echo "Run 'git diff code_guidelines.md dev-workflow.md' to review changes before committing."
fi
