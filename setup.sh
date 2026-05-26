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

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PLUGIN_DIR="$HOME/.claude/plugins"
CACHE_DIR="$PLUGIN_DIR/cache"
MARKETPLACE_DIR="$PLUGIN_DIR/marketplaces"
INSTALLED_JSON="$PLUGIN_DIR/installed_plugins.json"
SETTINGS_JSON="$HOME/.claude/settings.json"
KNOWN_MARKETS="$PLUGIN_DIR/known_marketplaces.json"
MARKETPLACE="claude-plugins-official"
MARKETPLACE_REPO="anthropics/claude-plugins-official"

header "Claude Code Quickstart Setup"
echo ""

# --- Step 1: Prerequisites ---
header "Step 1: Prerequisites"

if command -v node &>/dev/null; then
    NODE_MAJOR=$(node -v | sed 's/v//' | cut -d. -f1)
    if [ "$NODE_MAJOR" -ge 18 ]; then
        info "Node.js $(node -v)"
    else
        err "Node.js $(node -v) is too old. Claude Code requires >= 18."
        echo "    Install: https://nodejs.org/ or 'brew install node'"
        exit 1
    fi
else
    err "Node.js not found. Claude Code requires Node.js >= 18."
    echo "    Install: https://nodejs.org/ or 'brew install node'"
    exit 1
fi

if ! command -v git &>/dev/null; then
    err "git not found. Required for plugin installation."
    exit 1
fi

if ! command -v python3 &>/dev/null; then
    err "python3 not found. Required for plugin configuration."
    exit 1
fi

info "All prerequisites met"

# --- Step 2: Install Claude Code ---
header "Step 2: Claude Code CLI"

if command -v claude &>/dev/null; then
    info "Already installed: $(claude --version 2>/dev/null || echo 'unknown')"
else
    info "Installing Claude Code..."
    npm install -g @anthropic-ai/claude-code 2>/dev/null || {
        err "npm install failed. Trying curl installer..."
        curl -fsSL https://claude.ai/install.sh | bash
    }
    if command -v claude &>/dev/null; then
        info "Claude Code installed"
    else
        err "Installation failed."
        echo "    Try manually: npm install -g @anthropic-ai/claude-code"
        exit 1
    fi
fi

# --- Step 3: Starter CLAUDE.md ---
header "Step 3: CLAUDE.md"

GLOBAL_CLAUDE="$HOME/.claude/CLAUDE.md"
mkdir -p "$HOME/.claude"
if [ -f "$GLOBAL_CLAUDE" ]; then
    info "Global CLAUDE.md already exists — skipping"
else
    cp "$SCRIPT_DIR/starter-claude.md" "$GLOBAL_CLAUDE"
    info "Installed starter CLAUDE.md to $GLOBAL_CLAUDE"
    echo "    Edit it to add your stack, preferences, and conventions."
fi

# --- Step 4: Install plugins ---
header "Step 4: Plugins"

mkdir -p "$PLUGIN_DIR" "$CACHE_DIR" "$MARKETPLACE_DIR"

# Initialize JSON files if they don't exist
[ -f "$INSTALLED_JSON" ] || echo '{"version": 2, "plugins": {}}' > "$INSTALLED_JSON"
[ -f "$SETTINGS_JSON" ] || echo '{}' > "$SETTINGS_JSON"
[ -f "$KNOWN_MARKETS" ] || echo '{}' > "$KNOWN_MARKETS"

# Clone or update the official marketplace
if [ -d "$MARKETPLACE_DIR/$MARKETPLACE/.git" ]; then
    info "Updating $MARKETPLACE marketplace..."
    git -C "$MARKETPLACE_DIR/$MARKETPLACE" pull --quiet 2>/dev/null || true
else
    info "Cloning $MARKETPLACE marketplace..."
    git clone --quiet "https://github.com/$MARKETPLACE_REPO.git" "$MARKETPLACE_DIR/$MARKETPLACE" || {
        err "Failed to clone marketplace. Check your internet connection."
        exit 1
    }
fi
MARKETPLACE_SHA=$(git -C "$MARKETPLACE_DIR/$MARKETPLACE" rev-parse HEAD 2>/dev/null || echo "unknown")

# Register marketplace
python3 << PYEOF
import json, os
path = "$KNOWN_MARKETS"
data = json.load(open(path)) if os.path.exists(path) else {}
data["$MARKETPLACE"] = {
    "source": {"source": "github", "repo": "$MARKETPLACE_REPO"},
    "installLocation": "$MARKETPLACE_DIR/$MARKETPLACE",
    "lastUpdated": "$(date -u +%Y-%m-%dT%H:%M:%S.000Z)"
}
json.dump(data, open(path, "w"), indent=2)
PYEOF

install_marketplace_plugin() {
    local NAME="$1"
    local SUBDIR="$2"   # plugins or external_plugins
    local VERSION="$3"
    local KEY="${NAME}@${MARKETPLACE}"
    local SRC="$MARKETPLACE_DIR/$MARKETPLACE/$SUBDIR/$NAME"
    local DST="$CACHE_DIR/$MARKETPLACE/$NAME/$VERSION"

    if [ ! -d "$SRC" ]; then
        warn "  $NAME not found in $SUBDIR/ — skipping"
        return 1
    fi

    # Skip if already installed
    if [ -d "$DST" ]; then
        info "  $NAME (already installed)"
        return 0
    fi

    mkdir -p "$DST"
    cp -R "$SRC/." "$DST/"

    python3 << PYEOF
import json

# Add to installed_plugins.json
ip = json.load(open("$INSTALLED_JSON"))
ip["plugins"].setdefault("$KEY", [{"scope": "user", "installPath": "$DST",
    "version": "$VERSION", "installedAt": "$(date -u +%Y-%m-%dT%H:%M:%S.000Z)",
    "lastUpdated": "$(date -u +%Y-%m-%dT%H:%M:%S.000Z)",
    "gitCommitSha": "$MARKETPLACE_SHA"}])
json.dump(ip, open("$INSTALLED_JSON", "w"), indent=2)

# Enable in settings.json
st = json.load(open("$SETTINGS_JSON"))
st.setdefault("enabledPlugins", {})["$KEY"] = True
json.dump(st, open("$SETTINGS_JSON", "w"), indent=2)
PYEOF

    info "  $NAME"
    return 0
}

install_superpowers() {
    local KEY="superpowers@${MARKETPLACE}"
    local EXISTING
    EXISTING=$(find "$CACHE_DIR/$MARKETPLACE/superpowers" -maxdepth 1 -type d 2>/dev/null | tail -1)

    if [ -n "$EXISTING" ] && [ "$EXISTING" != "$CACHE_DIR/$MARKETPLACE/superpowers" ]; then
        info "  superpowers (already installed)"
        return 0
    fi

    info "  Downloading superpowers from obra/superpowers..."
    local TMP
    TMP=$(mktemp -d)
    git clone --quiet --depth 1 "https://github.com/obra/superpowers.git" "$TMP" 2>/dev/null || {
        warn "  Failed to clone superpowers — install manually in a session"
        rm -rf "$TMP"
        return 1
    }

    local SP_VERSION
    SP_VERSION=$(python3 -c "import json; print(json.load(open('$TMP/package.json')).get('version','unknown'))" 2>/dev/null || echo "unknown")
    local SP_SHA
    SP_SHA=$(git -C "$TMP" rev-parse HEAD 2>/dev/null || echo "unknown")
    local DST="$CACHE_DIR/$MARKETPLACE/superpowers/$SP_VERSION"

    mkdir -p "$DST"
    # Copy everything except .git
    (cd "$TMP" && find . -not -path './.git/*' -not -path './.git' -not -name '.' | while read -r f; do
        if [ -d "$TMP/$f" ]; then
            mkdir -p "$DST/$f"
        else
            cp "$TMP/$f" "$DST/$f"
        fi
    done)
    rm -rf "$TMP"

    python3 << PYEOF
import json
ip = json.load(open("$INSTALLED_JSON"))
ip["plugins"].setdefault("$KEY", [{"scope": "user", "installPath": "$DST",
    "version": "$SP_VERSION", "installedAt": "$(date -u +%Y-%m-%dT%H:%M:%S.000Z)",
    "lastUpdated": "$(date -u +%Y-%m-%dT%H:%M:%S.000Z)",
    "gitCommitSha": "$SP_SHA"}])
json.dump(ip, open("$INSTALLED_JSON", "w"), indent=2)

st = json.load(open("$SETTINGS_JSON"))
st.setdefault("enabledPlugins", {})["$KEY"] = True
json.dump(st, open("$SETTINGS_JSON", "w"), indent=2)
PYEOF

    info "  superpowers v$SP_VERSION"
}

echo "Installing recommended plugins..."
echo ""
install_superpowers
install_marketplace_plugin "claude-code-setup" "plugins" "1.0.0"
install_marketplace_plugin "frontend-design" "plugins" "unknown"
install_marketplace_plugin "pr-review-toolkit" "plugins" "unknown"
echo ""

echo "  Plugins installed and enabled. They'll load on your first session."
echo ""
echo "  Browse more plugins anytime inside Claude Code:"
echo "    /plugin marketplace"
echo ""

# --- Step 5: What's next ---
header "Step 5: Launch"

echo ""
echo "  Everything is installed. One manual step remains:"
echo ""
echo "    ${BOLD}claude${NC}"
echo ""
echo "  A browser window opens for authentication."
echo "  Log in with your Anthropic account (Pro or Max subscription)."
echo "  After that, plugins load automatically. You're ready."
echo ""
echo "  ${BOLD}Key commands inside Claude Code:${NC}"
echo "    /help           — All commands"
echo "    /init           — Generate CLAUDE.md for your project"
echo "    /review         — Code review recent changes"
echo "    Shift+Tab       — Plan mode (think before acting)"
echo "    /resume         — Pick up where you left off"
echo ""
echo "  The 4-hour learning path is in the README."
