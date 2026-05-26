#!/usr/bin/env bash
set -euo pipefail

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BOLD='\033[1m'
NC='\033[0m'

info()  { echo -e "${GREEN}[+]${NC} $1"; }
warn()  { echo -e "${YELLOW}[!]${NC} $1"; }
err()   { echo -e "${RED}[x]${NC} $1"; }
header() { echo -e "\n${BOLD}$1${NC}"; }

header "Claude Code Quickstart Setup"
echo "This script installs Claude Code and configures the recommended starter pack."
echo ""

# --- Step 1: Check/Install Claude Code ---
header "Step 1: Claude Code CLI"

if command -v claude &>/dev/null; then
    CLAUDE_VERSION=$(claude --version 2>/dev/null || echo "unknown")
    info "Claude Code already installed: $CLAUDE_VERSION"
else
    warn "Claude Code not found. Installing..."
    curl -fsSL https://claude.ai/install.sh | bash
    if command -v claude &>/dev/null; then
        info "Claude Code installed successfully."
    else
        err "Installation failed. Try manually: curl -fsSL https://claude.ai/install.sh | bash"
        exit 1
    fi
fi

# --- Step 2: Authentication check ---
header "Step 2: Authentication"

if claude --version &>/dev/null; then
    info "Claude Code CLI is responsive."
    echo "    If you haven't authenticated yet, run 'claude' in a new terminal"
    echo "    and follow the browser login prompt."
else
    warn "Claude Code CLI not responding. You may need to restart your terminal."
fi

# --- Step 3: Set up starter CLAUDE.md ---
header "Step 3: Starter CLAUDE.md"

GLOBAL_CLAUDE="$HOME/.claude/CLAUDE.md"
if [ -f "$GLOBAL_CLAUDE" ]; then
    info "Global CLAUDE.md already exists at $GLOBAL_CLAUDE"
    echo "    Skipping to avoid overwriting your config."
else
    mkdir -p "$HOME/.claude"
    cp "$(dirname "$0")/starter-claude.md" "$GLOBAL_CLAUDE"
    info "Installed starter CLAUDE.md to $GLOBAL_CLAUDE"
    echo "    Edit this file to add your preferences, stack, and conventions."
fi

# --- Step 4: Install recommended plugins ---
header "Step 4: Recommended Plugins"

echo "The following 5 plugins are the recommended starter pack:"
echo ""
echo "  1. document-skills    — Generate real .xlsx/.pptx/.docx/.pdf files"
echo "  2. superpowers         — TDD-enforced agentic workflow (94K stars)"
echo "  3. frontend-design     — Design direction before CSS"
echo "  4. webapp-testing      — Headless browser verification"
echo "  5. claude-code-setup   — Project-aware skill recommender"
echo ""

PLUGIN_CMDS=(
    "/plugin install document-skills@anthropic-agent-skills"
    "/plugin install superpowers"
    "/plugin install frontend-design@anthropics/claude-code"
    "/plugin install webapp-testing@anthropic-agent-skills"
    "/plugin install claude-code-setup@claude-plugins-official"
)

echo "Plugin installation requires an active Claude Code session."
echo "Run these commands inside 'claude':"
echo ""
for cmd in "${PLUGIN_CMDS[@]}"; do
    echo "  $cmd"
done
echo ""

# Try headless install
read -rp "Attempt automatic install now? (requires active auth) [y/N] " auto_install
if [[ "$auto_install" =~ ^[Yy]$ ]]; then
    for cmd in "${PLUGIN_CMDS[@]}"; do
        plugin_name=$(echo "$cmd" | sed 's|/plugin install ||')
        info "Installing $plugin_name..."
        claude -p "$cmd" 2>/dev/null && info "  Installed $plugin_name" || warn "  Could not auto-install $plugin_name — install manually in a session"
    done
else
    info "Skipped. Install them manually in your next Claude session."
fi

# --- Step 5: Terminal setup tips ---
header "Step 5: Terminal Configuration"

echo "Inside a Claude Code session, run these for a better experience:"
echo ""
echo "  /terminal-setup    — Configure Shift+Enter, keyboard shortcuts"
echo "  /statusline        — Show model, git branch, context usage, cost"
echo ""

# --- Done ---
header "Setup Complete"
echo ""
echo "Next steps:"
echo "  1. Open a terminal and run:  claude"
echo "  2. Authenticate if prompted (browser opens automatically)"
echo "  3. Install any plugins you skipped above"
echo "  4. Read the guide:  cat README.md"
echo ""
echo "The 4-hour learning path starts in the README. Happy building."
