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

### Claude Code

```sh
claude mcp add --transport http ciaj https://your-ciaj-server.example/mcp \
  --header "Authorization: Bearer <your-api-key>"
```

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
