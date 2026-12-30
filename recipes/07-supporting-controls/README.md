# Recipe 7: Supporting controls

**Goal:** keep the code, secrets and CI that build and ship agents from becoming the way in.

**OWASP:** ASI04 Agentic Supply Chain, ASI05 Unexpected Code Execution. **ATLAS:** AML.T0010, AML.T0050. **ATT&CK:** T1195, T1059.

| Tool | Guards against | License |
|------|----------------|---------|
| [Semgrep](https://github.com/semgrep/semgrep) | Unsafe patterns in agent code (model output into a shell, `shell=True` in MCP tools) | LGPL-2.1 engine |
| [TruffleHog](https://github.com/trufflesecurity/trufflehog) | Live secrets in commits, including model API keys agents tend to leak | AGPL-3.0 |
| [zizmor](https://github.com/zizmorcore/zizmor) | Injection and permission issues in GitHub Actions, the usual home of agent CI jobs | MIT |
| [Trail of Bits skills](https://github.com/trailofbits/skills) | Security-review skills for Claude Code and Codex, including `agentic-actions-auditor` for AI-agent risks in workflows | CC-BY-SA-4.0 |

## Semgrep rules for agent code

[`semgrep/agent-code.yml`](semgrep/agent-code.yml):

| Rule | Finds |
|------|-------|
| `llm-output-to-shell` | Taint from an LLM client call (`chat.completions.create`, `messages.create`, `responses.create`, `.invoke`) into `os.system`, `eval`, `exec` or `subprocess(..., shell=True)` |
| `mcp-tool-shell-true` | An `@mcp.tool()` function calling `subprocess` with `shell=True` |
| `agent-permission-bypass-flag` | `--dangerously-skip-permissions`, `--dangerously-bypass-approvals-and-sandbox`, `--yolo` in scripts and configs |

Each rule has annotated test cases next to it. Run them with:

```bash
semgrep --test semgrep/
semgrep scan --config semgrep/agent-code.yml --metrics=off /path/to/your/agent
```

## TruffleHog

```bash
trufflehog git file://. --results=verified,unknown --fail        # local repo
trufflehog filesystem ~/.claude ~/.cursor --results=verified,unknown   # agent config dirs
```

Scanning agent config directories is worth doing on its own: MCP configs often carry tokens in plain text.

## zizmor

```bash
pipx run zizmor .github/workflows/        # or: uvx zizmor .github/workflows/
```

Agent workflows (for example, ones that run a coding agent on issue comments) are prime targets for template injection: an attacker writes the issue, the workflow pastes it into a prompt or a shell. zizmor's `template-injection` and `excessive-permissions` audits catch the common forms.

## Trail of Bits skills

```text
/plugin marketplace add trailofbits/skills       # in Claude Code
codex plugin marketplace add trailofbits/skills  # in Codex
```

Install only the plugins you need, and scan them with the recipe 1 tools first: skills are code your agent will follow.

## CI

[`ci/agent-code-gates.yml`](ci/agent-code-gates.yml) runs Semgrep, TruffleHog and zizmor on every pull request. Actions are pinned to commit SHAs and each job gets only the permissions it needs.
