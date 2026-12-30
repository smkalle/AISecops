# Cookbook review

This toolkit started from a community post, "The AI Agent SecOps Cookbook", which listed an open-source stack in six recipes. We checked every tool and command in it against the tools' own repositories and docs on 2026-12-30. The overall architecture holds up well. The table below records what changed.

The post credits an earlier social-media post for the original stack; we could not locate it, so nothing here depends on it.

## What we kept

- The layer order: inventory, then containment, then visibility, then detection, then red teaming.
- Every tool named in the post exists, is open source, and does roughly what the post says.
- The advice to start with inventory, containment and basic visibility before detection and red teaming.

## What we corrected or added

| Recipe | Cookbook said | What we found | What this repo does |
|--------|---------------|---------------|---------------------|
| 1 Inventory | `uvx snyk-agent-scan@latest` with no setup | Works, but needs a `SNYK_TOKEN`, sends tool descriptions and skill content to Snyk's API (secrets redacted), and can start stdio MCP servers after a consent prompt. | Documents the token, the data flow and the consent prompt; adds offline alternatives (Cisco MCP Scanner `--analyzers yara`, Skill Scanner core analyzers). |
| 1 Inventory | "Also check the Cisco tools" with no commands | Both are on PyPI: `cisco-ai-mcp-scanner`, `cisco-ai-skill-scanner`. | Adds the real install and scan commands. |
| 2 Containment | Install from `ai-openshell/openshell` | Correct. OpenShell moved from NVIDIA to the CNCF under `ai-openshell`. Docs still live at docs.nvidia.com/openshell. | Uses the current repo. Shows how to download and read the installer before running it, and the PyPI route. |
| 2 Containment | `openshell sandbox create --from ... --provider openrouter -- opencode ...` | Correct, but the provider has to exist first (`openshell profile import` and `openshell provider create`). The post showed no policy. | Adds the provider steps and an example deny-by-default policy file with `--policy`. |
| 2 Containment | Shirudo is an "eBPF runtime shield for vulnerable kernel paths" | Broadly right. Shirudo ships signed BPF micropatches ("upatches") with TPM-signed attestation; it can also build custom sandboxes. It is host hardening, not an agent tool. | Positions it as an optional host layer with a pointer to its quickstart. |
| 3 Visibility | `numbat agents`, `numbat scan`, `numbat timeline` | All exist. Install is `go install github.com/perplexityai/numbat/cmd/numbat@latest`. Enforcement is off by default and opt-in per rule (`enforce: true` plus `--enforce`). | Adds install, custom rules with companion tests, and `numbat rules check`. |
| 4 Multi-step | Quarry rules "look like Snort or YARA" | Closest to YARA. Quarry is **alpha**, has no PyPI package (install from git), and its DSL may change before 1.0. Sequence rules use `after(within: N)`. | Adds working-pattern rules, a config file and synthetic traces you can scan. |
| 5 Red teaming | `garak --target_type openai --target_name gpt-4o-mini --spec probes.promptinject` | Valid syntax. Current docs use newer example models. | Keeps `--spec`; uses a placeholder model name. |
| 5 Red teaming | `--probes dan,promptinject` | Not in garak's current README, which documents `--spec` for probe selection. | Uses `--spec` only. Marked the old flag as unverified. |
| 5 Red teaming | `npx promptfoo@latest redteam init` | Still works (`--no-gui` for non-interactive). Current docs lead with `redteam setup` (UI). | Ships a ready `promptfooconfig.yaml` with agent plugins, so neither wizard is needed. |
| 5 Red teaming | "PyRIT (Microsoft)" | The `Azure/PyRIT` repo is archived; the live one is `microsoft/PyRIT`. | Links the live repo. |
| 5 Red teaming | AgentDojo | Exists; research benchmark, API still changing, slower activity. | Positions it as a benchmark, not a CI gate. |
| 6 Detection eng. | Caldera | Moved from `mitre/caldera` to `apache/caldera`. | Links the new home. |
| 6 Detection eng. | "Sigma: 3,000+ detection rules" | Sigma's repository is large, but we did not verify that count. | Drops the number. |
| 6 Detection eng. | "LLM SIEMulator" | `rsfl/splunk-mcp-llm-siemulator` (Windows) and a Linux variant; v3.2 is the latest tag. | Links both. |
| Supporting | "MITRE ATT&CK now includes prompt injection" | Correct: ATT&CK v20 (2026-10-13) added T1698 Indirect and T1699 Direct Prompt Injection, and T1700 AI-Enabled Exfiltration. | Uses those IDs in the mapping and rule metadata. |
| Supporting | OWASP Agentic Top 10 "ASI01-ASI10" | Correct IDs and names (2026 edition). | Full mapping in [threat-mapping.md](threat-mapping.md). |
| Supporting | TruffleHog, zizmor, Semgrep, Trail of Bits skills | All current. Trail of Bits skills are CC-BY-SA-4.0, not a code license. TruffleHog is AGPL-3.0. | Notes licenses in [tool-status.md](tool-status.md). |
