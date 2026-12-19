# ciaj-tools

Customer-installable tooling for CIAJ: the `ciaj` MCP server registration, the
thin `ciaj` skill, and an installer/doctor for Claude Code, Codex and OpenCode.
Everything in this public repository is generic client setup; it contains no
secrets, internal URLs or private research.

## Get an API key

Create a scoped API key in your CIAJ account (Settings → API Keys), or let
`ciaj-tools login` create one for you:

```sh
~/.local/bin/ciaj-tools login --server https://your-ciaj-server.example \
  --email you@example.com
```

Give an agent only the scopes its stage needs. For the strategy-research
workflow the typical set is:

`mcp:access`, `mcp:write`, `backtest:read`, `backtest:write`,
`analytics:read`, `strategy:read`, `strategy:write`, `research:write`.

Never commit the key or paste it into a chat, note or strategy file.
`ciaj-tools` saves production keys with mode `0600` at
`~/.config/ciaj-tools/api-key` unless you pass `CIAJ_API_KEY` / `--key-file`.

## One-command install (Claude Code, Codex, OpenCode)

The bootstrap installs `ciaj-tools` to `~/.local/bin/ciaj-tools`, copies the
thin skill into each installed client's native skills directory, registers the
`ciaj` MCP server, and verifies `tools/list`. It skips clients that are not
installed.

### Local development (no password or API key)

Requires the local CIAJ stack with `CIAJ_DEBUG=true` and `CIAJ_DEV_AUTH=true`
(the repository's temporary local-development mode); MCP endpoint is
`http://localhost:9227/mcp`.

```sh
curl -fsSL https://raw.githubusercontent.com/julian776/ciaj-tools/main/install.sh | bash -s -- --local
```

### Production (OAuth or API key)

MCP supports OAuth 2.1 (metadata discovery, dynamic client registration, PKCE
S256 and refresh tokens), so Claude Desktop / Claude Code / OAuth-capable
clients can authorize through the CIAJ browser page. For headless clients and
Codex, export a scoped API key and run the installer:

```sh
export CIAJ_API_KEY='<your-api-key>'
curl -fsSL https://raw.githubusercontent.com/julian776/ciaj-tools/main/install.sh | bash -s -- \
  --server https://your-ciaj-server.example
```

Or authorize and create the key in one step:

```sh
curl -fsSL https://raw.githubusercontent.com/julian776/ciaj-tools/main/install.sh -o /tmp/ciaj-install.sh
bash /tmp/ciaj-install.sh login --server https://your-ciaj-server.example \
  --email you@example.com
```

For Codex, the bearer is read from `CIAJ_API_KEY` at launch; add this line to
your shell profile after the installer saves the key:

```sh
export CIAJ_API_KEY="$(cat ~/.config/ciaj-tools/api-key)"
```

### Daily commands

```sh
~/.local/bin/ciaj-tools doctor --server https://your-ciaj-server.example
~/.local/bin/ciaj-tools rotate --server https://your-ciaj-server.example --key-file ~/.config/ciaj-tools/new-key
~/.local/bin/ciaj-tools uninstall
```

- `doctor` checks each installed client registration, the thin skill, and a
  live MCP `tools/list` (expects the 12 workflow tools).
- `rotate` re-registers clients with a new key and updates the saved 0600 file.
- `uninstall` removes the `ciaj` MCP entry and thin skill from every installed
  client and removes the saved key file (`--keep-key` keeps it).
- `--client claude,codex,opencode` limits any command to a subset.
- `--no-skill` skips skill installation; `--url` accepts a full custom endpoint.

## Manual client setup

Replace `https://your-ciaj-server.example/mcp` with your CIAJ MCP URL and
`<your-api-key>` with the key you created. For OAuth-capable clients you can
omit the header and let the client discover `/mcp`'s OAuth metadata.

### Claude Code

Production (user scope, all projects):

```sh
claude mcp add --transport http --scope user ciaj https://your-ciaj-server.example/mcp \
  --header "Authorization: Bearer <your-api-key>"
```

Local development (no auth header):

```sh
claude mcp add --transport http --scope user ciaj http://localhost:9227/mcp
```

Check: `claude mcp list` (expect `ciaj ... Connected`). Remove:
`claude mcp remove ciaj -s user`.

### Codex

Production (key comes from an environment variable, never from the config
file):

```sh
export CIAJ_API_KEY='<your-api-key>'
codex mcp add ciaj --url https://your-ciaj-server.example/mcp \
  --bearer-token-env-var CIAJ_API_KEY
```

Manual `~/.codex/config.toml` alternative:

```toml
[mcp_servers.ciaj]
url = "https://your-ciaj-server.example/mcp"
bearer_token_env_var = "CIAJ_API_KEY"
```

Local development (no auth header):

```sh
codex mcp add ciaj --url http://localhost:9227/mcp
```

Check: `codex mcp list` or `codex mcp get ciaj`. Remove:
`codex mcp remove ciaj`.

### OpenCode

Production (global config, all projects):

```sh
opencode mcp add --global ciaj --url https://your-ciaj-server.example/mcp \
  --header "Authorization=Bearer <your-api-key>"
```

Local development (no auth header):

```sh
opencode mcp add --global ciaj --url http://localhost:9227/mcp
```

Manual global config (`~/.config/opencode/opencode.json`; OpenCode v2 shape):

```json
{
  "mcp": {
    "servers": {
      "ciaj": {
        "type": "remote",
        "url": "https://your-ciaj-server.example/mcp",
        "headers": {
          "Authorization": "Bearer <your-api-key>"
        }
      }
    }
  }
}
```

Reload with `opencode reload`. (OpenCode 2.6.4's `opencode mcp list` CLI can
report "No MCP servers configured" even when the server is connected; its
server log shows `mcp connected server=ciaj tools=12`.)

### Generic MCP client config

```json
{
  "mcpServers": {
    "ciaj": {
      "type": "http",
      "url": "https://your-ciaj-server.example/mcp",
      "headers": {
        "Authorization": "Bearer <your-api-key>"
      }
    }
  }
}
```

### Thin skill

`skills/ciaj/SKILL.md` is copied automatically by `ciaj-tools install` to:

- Claude Code: `~/.claude/skills/ciaj/SKILL.md`
- Codex: `~/.codex/skills/ciaj/SKILL.md`
- OpenCode: `~/.config/opencode/skills/ciaj/SKILL.md`

Its only instruction is to call the `ciaj` MCP server's `ciaj_start` tool first
and follow the living platform guide.

## Notes

- MCP accepts OAuth 2.1 access tokens and `Authorization: Bearer ciaj_...` API
  keys. Cookies and `X-API-Key` are refused on `/mcp`.
- OAuth discovery lives at `/.well-known/oauth-protected-resource/mcp` and
  `/.well-known/oauth-authorization-server`; authorization uses a browser
  consent page, PKCE S256, dynamic client registration and rotating refresh
  tokens.
- Local development with `CIAJ_DEV_AUTH=true` accepts no header only from
  loopback Hosts. Never enable it on a shared or production host.
- The server URL is configurable and is never hard-coded in the skill.
- `ciaj_start` reports `guide_version` and `tool_contract_version` so clients
  can detect when the workflow guide or tool contract changes.
- Large MT5 reports can use `backtest_import_begin` → `curl --upload-file` to
  the returned upload URL → `backtest_import_finish`.
