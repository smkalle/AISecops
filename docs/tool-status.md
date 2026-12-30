# Tool status

Every tool this toolkit relies on, checked against its own repository, package registry and docs.

**Last verified: 2026-12-30.** Star counts and versions move fast; treat them as a snapshot. "Maturity" is our reading of the project's own statements, not a guarantee.

| Tool | Layer | Repository | License | Latest version seen | Maturity | Notes |
|------|-------|-----------|---------|---------------------|----------|-------|
| Snyk Agent Scan | 1 Inventory | [snyk/agent-scan](https://github.com/snyk/agent-scan) | Apache-2.0 | `snyk-agent-scan` 0.7.5 (PyPI, 2026-12-22) | Pre-1.0, active | Needs a free `SNYK_TOKEN`. Sends tool descriptions and skill content to Snyk's analysis API (secrets redacted). Asks consent before contacting each MCP server in interactive runs. Free tier has a daily limit. |
| Cisco Skill Scanner | 1 Inventory | [cisco-ai-defense/skill-scanner](https://github.com/cisco-ai-defense/skill-scanner) | Apache-2.0 (per README; GitHub shows "other") | `cisco-ai-skill-scanner` 2.3.4 (PyPI, 2026-12-21) | Active | Static, bytecode and pipeline analyzers run offline. The recommended `--use-llm` mode needs an LLM API key. |
| Cisco MCP Scanner | 1 Inventory | [cisco-ai-defense/mcp-scanner](https://github.com/cisco-ai-defense/mcp-scanner) | Apache-2.0 | `cisco-ai-mcp-scanner` 4.8.9 (PyPI, 2026-12-15) | Active | YARA analyzer runs offline. LLM and Cisco AI Defense API analyzers need keys. Requires Python 3.13 per its install docs. |
| OpenShell | 2 Containment | [ai-openshell/openshell](https://github.com/ai-openshell/openshell) | Apache-2.0 | `openshell` 0.1.14 (PyPI, 2026-12-22) | 0.1.x, now a CNCF project (moved from NVIDIA) | Kernel-level (Landlock) filesystem rules, per-binary network policy, credentials injected only at approved endpoints, formal "prover" for policy changes. Linux, Apple Silicon macOS, or WSL 2 (experimental). Docs: docs.nvidia.com/openshell. |
| Shirudo | 2 Containment | [shirudo-dev/shirudo](https://github.com/shirudo-dev/shirudo) | BSD-2-Clause | Releases on GitHub | Active | BPF-based platform that ships signed micropatches ("upatches") to block vulnerable kernel or userspace paths, with TPM-signed attestation. Also usable for custom sandboxes. Host-hardening layer, not agent-specific. |
| Numbat | 3 Visibility | [perplexityai/numbat](https://github.com/perplexityai/numbat) | Apache-2.0 | Tag v0.3.0 (GitHub); install with `go install` | Pre-1.0 (event schema 0.5.0 on main) | Reads hooks, OTLP/HTTP logs and on-disk session files into one event model; local CEL rules incl. multi-step sequences; enforcement is off by default and opt-in per rule. |
| Project Quarry | 4 Multi-step detection | [cisco-ai-defense/project-quarry](https://github.com/cisco-ai-defense/project-quarry) | Apache-2.0 | Tag 0.2.0 (GitHub); no PyPI package, install from git with `uv sync --frozen` | **Alpha**; DSL may change before 1.0 | YARA-like rules over OpenAI-shaped conversations; flow operators (`after`, `after(within: N)`, `until`); optional model-backed checks. Python 3.11-3.13. |
| promptfoo | 5 Red teaming | [promptfoo/promptfoo](https://github.com/promptfoo/promptfoo) | MIT | `promptfoo` 0.128.0 (npm) | Mature, very active | Agent plugins include `excessive-agency`, `tool-discovery`, `mcp`, `agentic:memory-poisoning`, `bola`, `bfla`, `ssrf`. |
| garak | 5 Red teaming | [NVIDIA/garak](https://github.com/NVIDIA/garak) | Apache-2.0 | `garak` 0.18.0 (PyPI, 2026-12-04) | Pre-1.0, very active | Current docs select probes with `--spec`; targets with `--target_type` / `--target_name`. |
| PyRIT | 5 Red teaming | [microsoft/PyRIT](https://github.com/microsoft/PyRIT) | MIT | `pyrit` 1.2.1 (PyPI, 2026-11-16) | 1.x | The old `Azure/PyRIT` repository is archived; use `microsoft/PyRIT`. |
| AgentDojo | 5 Red teaming | [ethz-spylab/agentdojo](https://github.com/ethz-spylab/agentdojo) | MIT | `agentdojo` 0.1.35 (PyPI, 2025-10-27) | Research benchmark; API "still under development" | Slower activity than the others (last push 2026-06). Good for comparing defenses, not a CI gate. |
| Atomic Red Team | 6 Detection eng. | [redcanaryco/atomic-red-team](https://github.com/redcanaryco/atomic-red-team) | MIT | Rolling | Mature | ATT&CK-mapped small tests. No agent-specific atomics upstream; see our [examples](../recipes/06-detection-engineering/atomics/). |
| Sigma | 6 Detection eng. | [SigmaHQ/sigma](https://github.com/SigmaHQ/sigma) | Detection Rule License (DRL) 1.1 for rules | Rolling | Mature | Generic rule format, converted to SIEM queries with `sigma-cli` / pySigma. |
| Caldera | 6 Detection eng. | [apache/caldera](https://github.com/apache/caldera) | Apache-2.0 | Rolling | Mature | Moved from `mitre/caldera` to the Apache org. The older [mitre-atlas/caldera-atlas](https://github.com/mitre-atlas/caldera-atlas) plugin is inactive since 2023. |
| LLM SIEMulator | 6 Detection eng. | [rsfl/splunk-mcp-llm-siemulator](https://github.com/rsfl/splunk-mcp-llm-siemulator) (Windows), [rsfl/splunk-mcp-llm-siemulator-linux](https://github.com/rsfl/splunk-mcp-llm-siemulator-linux) | MIT | v3.2 tag (v3.3 unreleased on main) | Community lab | Docker lab: Splunk + Ollama + MCP telemetry for building ATLAS-mapped detections. Uses Splunk, which has its own license terms. |
| Semgrep | 7 Supporting | [semgrep/semgrep](https://github.com/semgrep/semgrep) | LGPL-2.1 (engine) | 1.190.0 (PyPI, 2026-12-17) | Mature | Community registry rules have their own license. |
| TruffleHog | 7 Supporting | [trufflesecurity/trufflehog](https://github.com/trufflesecurity/trufflehog) | AGPL-3.0 | Rolling | Mature | Use `--results=verified,unknown` (the older `--only-verified` style is superseded in current docs). |
| zizmor | 7 Supporting | [zizmorcore/zizmor](https://github.com/zizmorcore/zizmor) | MIT | 1.34.0 (PyPI, 2026-12-29) | 1.x, active | Official action: `zizmorcore/zizmor-action`. |
| Trail of Bits skills | 7 Supporting | [trailofbits/skills](https://github.com/trailofbits/skills) | CC-BY-SA-4.0 | Rolling | Active | Claude Code / Codex plugin marketplace. Includes `agentic-actions-auditor` for AI-agent risks in GitHub Actions. |
| MITRE ATLAS | Language | [mitre-atlas/atlas-data](https://github.com/mitre-atlas/atlas-data) | See repo | ATLAS data 5.6.0 | Maintained | Agent techniques such as AML.T0053, AML.T0080, AML.T0086, AML.T0110. |
| MITRE ATT&CK | Language | attack.mitre.org | ATT&CK terms of use | v20 (2026-10-13) | Maintained | v20 added T1698 Indirect Prompt Injection, T1699 Direct Prompt Injection, T1700 AI-Enabled Exfiltration. |
| OWASP Top 10 for Agentic Applications | Language | genai.owasp.org | CC BY-SA 4.0 | 2026 edition (ASI01-ASI10) | Published | See [threat-mapping.md](threat-mapping.md). |

## How to re-verify

```bash
# Package versions
for p in snyk-agent-scan cisco-ai-skill-scanner cisco-ai-mcp-scanner openshell garak pyrit agentdojo semgrep zizmor; do
  printf '%s ' "$p"; curl -s "https://pypi.org/pypi/$p/json" | python3 -c 'import sys,json;print(json.load(sys.stdin)["info"]["version"])'
done
npm view promptfoo version

# Repository metadata (license, stars, last push, archived)
gh api repos/perplexityai/numbat --jq '{license: .license.spdx_id, stars: .stargazers_count, pushed: .pushed_at, archived}'
```

Open a pull request that updates this table and the date at the top when anything changes.
