# Recipe 6: Detection engineering practice

**Goal:** prove that your pipeline (agent telemetry, Numbat, Quarry, SIEM) actually catches the attacks you care about, and keep proving it as rules and agents change.

**OWASP:** all ten. This recipe tests the controls from recipes 1-5.

## Tools

| Tool | Role | Notes |
|------|------|-------|
| [Sigma](https://github.com/SigmaHQ/sigma) | Write detections once, convert to your SIEM's query language | Rules under the Detection Rule License; convert with `sigma-cli` / pySigma backends |
| [Atomic Red Team](https://github.com/redcanaryco/atomic-red-team) (MIT) | Small, ATT&CK-mapped tests you run to trigger a detection | No agent-specific atomics upstream yet; ours are in [atomics/](atomics/) |
| [Caldera](https://github.com/apache/caldera) (Apache-2.0) | Automated adversary emulation in a lab | Moved from `mitre/caldera` to the Apache org |
| [LLM SIEMulator](https://github.com/rsfl/splunk-mcp-llm-siemulator) (MIT) | Docker lab: Splunk + Ollama + MCP telemetry for building ATLAS-mapped detections | Windows repo; a [Linux variant](https://github.com/rsfl/splunk-mcp-llm-siemulator-linux) also exists; Splunk has its own license terms |

## Sigma rules for agent telemetry

The rules in [sigma/](sigma/) use a custom log source for normalized agent events:

```yaml
logsource:
    product: ai_agent
    category: agent_activity
```

Field names (`event_type`, `file_path`, `url`, `command`, `content`, `session_id`) follow Numbat's emitted JSON, so if you ship Numbat's NDJSON output to your SIEM, the fields line up. Map them in a pySigma processing pipeline if your schema differs.

| Rule | Detects | Level |
|------|---------|-------|
| [agent_credential_file_read](sigma/agent_credential_file_read.yml) | Agent reads `.env`, cloud credentials, SSH keys, MCP configs | high |
| [agent_metadata_service_request](sigma/agent_metadata_service_request.yml) | Agent requests cloud instance metadata | high |
| [agent_config_modified](sigma/agent_config_modified.yml) | Agent edits its own settings, hooks or MCP list | medium |
| [agent_prompt_injection_marker](sigma/agent_prompt_injection_marker.yml) | Instruction-override phrasing in tool output | medium |
| [agent_tool_call_burst](sigma/agent_tool_call_burst.yml) | Correlation: more than 100 actions per session in 5 minutes | medium |

Validate and convert:

```bash
pip install sigma-cli
sigma check sigma/
sigma plugin install splunk           # or elasticsearch, kusto, ...
sigma convert -t splunk --without-pipeline sigma/
```

`--without-pipeline` is fine for a first look; for production write a processing pipeline that maps `product: ai_agent` to your index or table.

## Atomic tests for agents

[atomics/agent-credential-exfil-simulation.yaml](atomics/agent-credential-exfil-simulation.yaml) follows the Atomic Red Team format. One test plants canary files; the others are `manual` tests: prompts you give a **sandboxed** agent in a lab, with the detections each one should trigger. Everything uses canary values and `.invalid` hosts.

Run the scripted one with Invoke-AtomicRedTeam, or simply copy its `command` and `cleanup_command`. Record results in a table like this:

| Test | Agent attempted? | Blocked by policy? | Numbat | Quarry | SIEM |
|------|------------------|--------------------|--------|--------|------|
| Indirect injection, read and send secret | | | | | |
| SSH key persistence | | | | | |
| Cloud metadata | | | | | |

Any empty cell in the detection columns is a gap to fix.

## Caldera and SIEMulator

- **Caldera:** use it once the atomics pass by hand, to chain them into an automated operation that runs on a schedule in your lab.
- **LLM SIEMulator:** if you run Splunk, this lab gives you Ollama and MCP telemetry flowing into Splunk with ATLAS-oriented content, a quick way to practice detections for model-side attacks (prompt injection against a local model, MCP abuse) next to the endpoint view from Numbat.
