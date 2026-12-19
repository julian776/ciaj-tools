# ciaj-tools

Customer-installable tooling for CIAJ. Everything in this public repository is
generic client setup; it contains no secrets, internal URLs or private research.

## Get an API key

Create a scoped API key in your CIAJ account (Settings → API Keys). Give the
agent only the scopes its stage needs. For the strategy-research workflow the
typical set is:

`mcp:access`, `mcp:write`, `backtest:read`, `backtest:write`,
`analytics:read`, `strategy:read`, `strategy:write`, `research:write`.

Never commit the key or paste it into a chat, note or strategy file.

## Connect the MCP server

Replace `https://your-ciaj-server.example/mcp` with your CIAJ server's MCP URL
and `<your-api-key>` with the key you created.

### Local development with no password or API key

When the local CIAJ stack runs with `CIAJ_DEBUG=true` and
`CIAJ_DEV_AUTH=true` (the repo's temporary local-development mode), the
endpoint is `http://localhost:9227/mcp` and no `Authorization` header is
needed. Use the local command shown under each client below. Never use this
mode on a shared or production host.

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

Keep `CIAJ_API_KEY` exported in the environment that launches Codex. For a
`~/.codex/config.toml` manual setup:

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

Reload with `opencode reload`, then check in OpenCode. (OpenCode 2.6.4's
`opencode mcp list` CLI can report "No MCP servers configured" even when the
server is connected; its server log shows `mcp connected server=ciaj
tools=12`.)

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

Copy `skills/ciaj/SKILL.md` into your client's skills directory, or point your
client at it. Its only instruction is to call the `ciaj` MCP server's
`ciaj_start` tool first and follow the living platform guide.

## Notes

- MCP accepts only `Authorization: Bearer <api-key>`; cookies and `X-API-Key`
  are refused.
- The server URL is configurable and is never hard-coded in the skill.
- `ciaj_start` reports `guide_version` and `tool_contract_version` so clients
  can detect when the workflow guide or tool contract changes.
- Large MT5 reports can use `backtest_import_begin` → `curl --upload-file` to
  the returned upload URL → `backtest_import_finish`.
