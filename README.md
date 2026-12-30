# AI Agent SecOps Toolkit

A practical, defense-in-depth toolkit for security operations teams that run or defend **autonomous AI agents**: coding agents (Claude Code, Codex, Cursor, OpenCode), MCP servers, agent skills, and multi-step agent workflows.

Everything here is built on **free, open-source tools**. Each recipe was checked against the tool's own repository and docs, and the commands are the ones those projects document today. Where the community "cookbook" this toolkit grew out of had a wrong or stale command, the fix is recorded in [docs/cookbook-review.md](docs/cookbook-review.md).

> **Status:** early and moving fast. Most tools here are pre-1.0. Every tool's version, license and maturity are listed in [docs/tool-status.md](docs/tool-status.md) with the date they were last verified. Re-verify before you rely on a command in production.

> **All rules, policies and configs in this repo are examples.** They are written to teach the pattern and to be adapted. Test them against your own telemetry before turning on anything that blocks.

## Team briefing

**[OWASP for AI agents: threats, detections and our gaps](docs/presentations/owasp-ai-agent-security-briefing.pptx)** (PowerPoint, about 35 minutes, with speaker notes)

A technical deck for an AI SecOps team. It covers the OWASP Top 10 lists for LLM and agentic applications, a credential-theft walkthrough, the seven layers below, detection coverage by risk, and the 90-day plan. See the [slide sources and caveats](docs/presentations/README.md) before presenting.

## The layers

| # | Layer | Question it answers | Primary tools | OWASP Agentic |
|---|-------|--------------------|---------------|---------------|
| 1 | [Inventory and pre-trust scanning](recipes/01-inventory/) | What agents, MCP servers and skills are on this machine, and are any of them poisoned? | Snyk Agent Scan, Cisco MCP Scanner, Cisco Skill Scanner | ASI04, ASI02 |
| 2 | [Containment](recipes/02-containment/) | If an agent is hijacked, how far can it reach? | OpenShell, Shirudo | ASI01, ASI02, ASI03, ASI05 |
| 3 | [Visibility and forensics](recipes/03-visibility/) | What did the agents actually do? | Numbat | ASI02, ASI03, ASI05, ASI10 |
| 4 | [Multi-step detection](recipes/04-multistep-detection/) | Did a chain of harmless-looking steps add up to an attack? | Project Quarry, Numbat sequence rules | ASI01, ASI02, ASI06 |
| 5 | [Red teaming](recipes/05-red-teaming/) | Can we break our own agent before an attacker does? | promptfoo, garak, PyRIT, AgentDojo | ASI01, ASI06, ASI09 |
| 6 | [Detection engineering](recipes/06-detection-engineering/) | Would our pipeline actually catch the attacks we care about? | Sigma, Atomic Red Team, Caldera, LLM SIEMulator | all |
| 7 | [Supporting controls](recipes/07-supporting-controls/) | Is the code and CI that ships agents safe? | Semgrep, TruffleHog, zizmor, Trail of Bits skills | ASI04, ASI05 |

The full risk-to-control mapping, with MITRE ATLAS and ATT&CK technique IDs, is in [docs/threat-mapping.md](docs/threat-mapping.md).

## Start here

If you have one afternoon, do this:

1. **Inventory** every agent host: `uvx snyk-agent-scan@latest` (read [the data-sharing note](recipes/01-inventory/README.md#before-you-run-it) first).
2. **Scan what is already on disk**: `numbat agents` then `numbat scan`. This reads session history and installs nothing.
3. **Load the example detections** in [recipes/03-visibility/numbat-rules](recipes/03-visibility/numbat-rules/) and run `numbat rules check` against them.
4. **Pick one agent** and put it in an OpenShell sandbox with [the example policy](recipes/02-containment/policies/coding-agent.policy.yaml).
5. **Add CI** from [recipes/05-red-teaming/ci](recipes/05-red-teaming/ci/) and [recipes/07-supporting-controls/ci](recipes/07-supporting-controls/ci/).

A phased 30/60/90-day plan is in [docs/rollout-plan.md](docs/rollout-plan.md).

## Hands-on labs

| Lab | What you build | Needs |
|-----|---------------|-------|
| [Lab 1: Catch a credential-exfiltration chain](labs/lab-01-exfil-chain.md) | Replays a synthetic agent trace through Quarry and Numbat, proves both rules fire, and proves a clean trace stays quiet | Python 3.11+, uv, Go |
| [Lab 2: Contain a coding agent](labs/lab-02-contain-coding-agent.md) | Runs OpenCode in an OpenShell sandbox with a deny-by-default network policy, then watches a blocked egress attempt | Docker or Podman, an OpenRouter key |
| [Lab 3: Agent security gates in CI](labs/lab-03-ci-gates.md) | Wires promptfoo, Semgrep, TruffleHog and zizmor into GitHub Actions as pull-request gates | A GitHub repository |

## Repository layout

```
.
├── docs/
│   ├── tool-status.md        # every tool: repo, license, version, maturity, verification date
│   ├── threat-mapping.md     # OWASP ASI01-ASI10 -> controls -> MITRE ATLAS / ATT&CK
│   ├── cookbook-review.md    # what was corrected from the original cookbook
│   ├── rollout-plan.md       # 30/60/90-day adoption plan for a SecOps team
│   └── presentations/        # OWASP briefing deck for the AI SecOps team
├── recipes/
│   ├── 01-inventory/         # scan scripts, CI job
│   ├── 02-containment/       # OpenShell policies, Shirudo notes
│   ├── 03-visibility/        # Numbat CEL rules + companion tests
│   ├── 04-multistep-detection/  # Quarry rules, config, synthetic traces
│   ├── 05-red-teaming/       # promptfoo + garak configs, CI workflow
│   ├── 06-detection-engineering/  # Sigma rules, custom atomic tests
│   └── 07-supporting-controls/    # Semgrep rules for agent code, CI workflows
├── labs/                     # step-by-step walkthroughs
└── .github/workflows/        # this repo's own validation CI
```

## Safety notes for using this repo

- **Never pipe an installer into a shell on a production host** without reading it first. Where a tool only documents `curl | sh`, the recipes say so and show how to download and inspect it instead.
- **Scanners can execute what they scan.** Pointing an MCP scanner at a config can start the stdio servers in it. Scan untrusted configs inside a disposable VM or container.
- **Some scanners send content to a cloud API.** Snyk Agent Scan sends tool descriptions and skill content to Snyk for analysis; the Cisco scanners can call an LLM you configure. Check this against your data-handling rules before running them on sensitive machines.
- **Red-team only systems you own or are authorized to test.**

## Contributing

Corrections are the most valuable contribution: these tools change weekly. See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

Code, configs and rules: [MIT License](LICENSE). Third-party tools keep their own licenses; see [docs/tool-status.md](docs/tool-status.md).

This project is independent and is not affiliated with or endorsed by any of the vendors or projects it references.
