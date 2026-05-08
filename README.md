# claude-bootstrap

Public launcher for setting up a private Claude Code bundle on a new Mac. The actual configuration (skills, MCP servers, secrets) lives in a private repo this script clones via GitHub auth.

## Use on a fresh Mac

```bash
curl -fsSL https://raw.githubusercontent.com/doafilms/claude-bootstrap/main/install.sh | bash
```

That's it. The script will:

1. Install Homebrew if missing.
2. Install and authenticate the GitHub CLI (`gh`) — a browser window opens for you to authorize.
3. Clone the private bundle into `~/Server/projects/claude-mcp-bundle`.
4. Hand off to the bundle's own installer, which sets up MCP server prereqs, writes Claude Desktop and Claude Code configs, and wires shell auto-pull.

## Why this repo is public

`raw.githubusercontent.com` requires authentication to read from a private repo, so a `curl | bash` one-liner pointed at a private repo always returns 404. This launcher exists in a public repo so the curl works without prior auth, and it then uses `gh auth login` to pick up credentials before reaching the private bundle.

The launcher itself contains no secrets — it's just Homebrew commands, a `gh auth login` call, and a `gh repo clone` of a named (but otherwise inaccessible) private repo.

## What's in the bundle

That's not documented here on purpose. If you have access to the bundle, you have access to its own README.

## License

Personal use. No public support.
