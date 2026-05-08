#!/usr/bin/env bash
# claude-bootstrap — public launcher for the private claude-mcp-bundle.
#
# Run this on a fresh Mac:
#   curl -fsSL https://raw.githubusercontent.com/doafilms/claude-bootstrap/main/install.sh | bash
#
# What it does:
#   1. Installs Homebrew (if missing).
#   2. Installs the GitHub CLI (`gh`) and authenticates you (browser-based).
#   3. Clones the private claude-mcp-bundle into ~/Server/projects/.
#   4. Hands off to the bundle's full bootstrap.sh.
#
# This launcher contains no secrets. The actual configuration lives in the
# private bundle and is fetched only after `gh auth login` succeeds.

set -euo pipefail

REPO="doafilms/claude-mcp-bundle"
DEST="${HOME}/Server/projects/claude-mcp-bundle"

if [[ -t 1 ]]; then
  GREEN=$'\033[32m'; YELLOW=$'\033[33m'; BLUE=$'\033[34m'
  BOLD=$'\033[1m'; RESET=$'\033[0m'
else
  GREEN=""; YELLOW=""; BLUE=""; BOLD=""; RESET=""
fi
heading() { echo; echo "${BOLD}${BLUE}━━━ $* ━━━${RESET}"; }
info()    { echo "${BLUE}==>${RESET} $*"; }
ok()      { echo "${GREEN}✓${RESET}  $*"; }
warn()    { echo "${YELLOW}!${RESET}  $*"; }

# Sanity: macOS only.
if [[ "$(uname -s)" != "Darwin" ]]; then
  echo "This bootstrap is for macOS only." >&2
  exit 1
fi

heading "claude-bootstrap"
echo "Will set up: ${DEST}"
echo

# ----- 1. Homebrew ----------------------------------------------------
heading "Homebrew"
if command -v brew >/dev/null 2>&1; then
  ok "Already installed: $(brew --version | head -1)"
else
  info "Installing Homebrew (will prompt for your password)…"
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  # Apple Silicon: ensure brew is on PATH for this script's remaining steps.
  if [[ -x /opt/homebrew/bin/brew ]]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
  elif [[ -x /usr/local/bin/brew ]]; then
    eval "$(/usr/local/bin/brew shellenv)"
  fi
  ok "Homebrew installed."
fi

# ----- 2. GitHub CLI + auth ------------------------------------------
heading "GitHub CLI"
if command -v gh >/dev/null 2>&1; then
  ok "gh already installed: $(gh --version | head -1)"
else
  info "Installing gh via Homebrew…"
  brew install gh
fi

if gh auth status >/dev/null 2>&1; then
  ok "Already authenticated as: $(gh api user --jq .login 2>/dev/null || echo 'unknown')"
else
  info "Authenticating with GitHub. A browser window will open."
  gh auth login </dev/tty
fi

# ----- 3. Clone the private bundle -----------------------------------
heading "Cloning ${REPO}"
mkdir -p "$(dirname "${DEST}")"
if [[ -d "${DEST}/.git" ]]; then
  ok "Bundle already cloned at ${DEST}"
  info "Pulling latest…"
  git -C "${DEST}" pull --ff-only
else
  gh repo clone "${REPO}" "${DEST}"
  ok "Cloned to ${DEST}"
fi

# ----- 4. Hand off to the bundle's bootstrap -------------------------
heading "Handing off to the bundle's installer"
if [[ ! -x "${DEST}/bin/bootstrap.sh" ]]; then
  warn "Bundle does not have bin/bootstrap.sh — falling back to install.sh + sync-config.sh"
  cd "${DEST}"
  if [[ ! -f .env ]]; then
    cp .env.example .env
    echo "Copy your .env across before running install. .env.example was copied to .env."
    exit 0
  fi
  exec "${DEST}/bin/install.sh"
fi
exec "${DEST}/bin/bootstrap.sh"
