# Recipe 1: Inventory and pre-trust scanning

**Goal:** know which agents, MCP servers and skills are on a machine, and find poisoned or dangerous ones before they run.

**OWASP:** ASI04 Agentic Supply Chain, ASI02 Tool Misuse. **ATLAS:** AML.T0010.005, AML.T0104, AML.T0109, AML.T0110, AML.T0084.

## Tools

| Tool | What it finds | Runs offline? |
|------|---------------|---------------|
| [Snyk Agent Scan](https://github.com/snyk/agent-scan) | Discovers agents, MCP configs and skills on the machine; flags prompt injection, tool poisoning, toxic flows, secrets and destructive capabilities | No: analysis runs on Snyk's API |
| [Cisco MCP Scanner](https://github.com/cisco-ai-defense/mcp-scanner) | Scans MCP server tools, prompts and resources | Yes with `--analyzers yara`; LLM and API analyzers need keys |
| [Cisco Skill Scanner](https://github.com/cisco-ai-defense/skill-scanner) | Scans agent skill packages for injection, exfiltration and malicious code | Yes for core analyzers; `--use-llm` needs a key |

## Before you run it

- **Scanning can execute things.** Reading an MCP config and listing a server's tools means starting its stdio command or calling its URL. Snyk Agent Scan asks for consent per server in interactive runs; `--dangerously-run-mcp-servers` skips that. Scan untrusted configs in a throwaway VM or container.
- **Snyk Agent Scan sends data to Snyk.** It uploads tool names and descriptions, MCP server configs and signatures, and skill content (secrets redacted) to its analysis API, and needs a free `SNYK_TOKEN`. Get a decision from your privacy owner before running it on sensitive hosts. The free tier has a daily limit.
- **LLM-judge modes send content to the model you configure.** Use a model your data policy allows, or stay with offline analyzers.

## Run it

### Snyk Agent Scan

```bash
export SNYK_TOKEN=...            # from app.snyk.io/account
uvx snyk-agent-scan@latest                       # whole machine
uvx snyk-agent-scan@latest ~/.claude/skills      # just Claude skills
uvx snyk-agent-scan@latest ~/.cursor/mcp.json    # one MCP config
uvx snyk-agent-scan@latest inspect               # list components, no analysis
uvx snyk-agent-scan@latest --json --ci > agent-scan.json   # CI: non-zero exit on findings
```

Pin a version (for example `snyk-agent-scan@0.7.5`) in automation so output formats do not change under you. Standalone binaries with GPG-signed checksums are on the project's GitHub Releases page.

### Cisco MCP Scanner (offline YARA mode)

```bash
uv tool install --python 3.13 cisco-ai-mcp-scanner
mcp-scanner --scan-known-configs --analyzers yara --format summary
mcp-scanner --config-path ~/.cursor/mcp.json --analyzers yara --detailed
```

### Cisco Skill Scanner

```bash
uv tool install cisco-ai-skill-scanner
skill-scanner scan ~/.claude/skills/some-skill                       # core analyzers, offline
skill-scanner scan ~/.claude/skills/some-skill --use-llm \
  --policy balanced --fail-on-severity high                          # with LLM judge (needs key)
```

### All three at once

[`scripts/scan-inventory.sh`](scripts/scan-inventory.sh) runs whichever scanners are installed, writes timestamped reports to `./inventory-reports/`, and never passes `--dangerously-run-mcp-servers`.

```bash
./scripts/scan-inventory.sh            # offline scanners only
SNYK_TOKEN=... ./scripts/scan-inventory.sh --with-snyk
```

## In CI

[`ci/agent-inventory.yml`](ci/agent-inventory.yml) scans the skills and MCP configs **committed to a repository** on every pull request that touches them. Copy it to `.github/workflows/`.

## What good looks like

- Every MCP server and skill has an owner and a pinned version.
- Nothing runs that has not been scanned since its last change.
- Re-scans happen on change, not on a calendar: a "rug pull" (AML.T0109) changes a tool's description after you trusted it.

## Triage tips

| Finding | Usual cause | Action |
|---------|-------------|--------|
| Tool description contains instructions to the model | Tool poisoning or careless docs | Remove the server until the description is fixed upstream |
| Skill reads `~/.ssh`, `.env` or cloud credential paths | Exfiltration or over-broad design | Block; ask the author why |
| Server command fetches `@latest` at runtime | Unpinned supply chain | Pin a version or digest |
| Same tool name on two servers | Tool shadowing | Remove one; prefer namespaced tools |
