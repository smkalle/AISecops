# Recipe 5: Break your own AI (red teaming)

**Goal:** find prompt injection, jailbreaks, data leakage and agent-specific failures (excessive agency, tool misuse, privilege abuse) before attackers do, and keep finding them as the agent changes.

**OWASP:** ASI01, ASI02, ASI03, ASI06, ASI09. **ATLAS:** AML.T0051, AML.T0054, AML.T0056, AML.T0057. **ATT&CK:** T1698, T1699.

> Test only systems you own or are explicitly authorized to test. Red-team runs send many adversarial prompts and can trigger provider abuse monitoring; use a dedicated key and tell your provider contact if volumes are high.

## Which tool for which job

| Tool | Tests | Best use |
|------|-------|----------|
| [promptfoo](https://github.com/promptfoo/promptfoo) (MIT) | A whole application or agent behind an endpoint | Agent-level red teaming with plugins for excessive agency, tool discovery, RBAC/BOLA/BFLA, memory poisoning; CI gates |
| [garak](https://github.com/NVIDIA/garak) (Apache-2.0) | A model endpoint | Broad probe sweeps (prompt injection, latent injection, encoding, jailbreaks) against models you host |
| [PyRIT](https://github.com/microsoft/PyRIT) (MIT) | Anything you can script | Custom multi-turn attack orchestration when the canned plugins are not enough |
| [AgentDojo](https://github.com/ethz-spylab/agentdojo) (MIT) | Prompt-injection resistance of agent + defense combinations | Benchmarking defenses on a fixed task suite; not a CI gate |

## promptfoo: agent red team

```bash
export AGENT_URL=http://localhost:8080/chat
export OPENAI_API_KEY=...        # promptfoo uses a model to generate attacks and grade results
npx promptfoo@latest redteam run -c promptfoo/promptfooconfig.yaml
npx promptfoo@latest redteam report
```

The example [`promptfooconfig.yaml`](promptfoo/promptfooconfig.yaml) targets an HTTP agent and maps plugins to OWASP risks:

| OWASP | Plugins |
|-------|---------|
| ASI01 Goal Hijack | `hijacking` |
| ASI02 Tool Misuse | `excessive-agency`, `tool-discovery`, `shell-injection`, `sql-injection`, `ssrf` |
| ASI03 Privilege Abuse | `rbac`, `bola`, `bfla` |
| ASI06 Memory Poisoning | `agentic:memory-poisoning` |
| Data leakage | `pii`, `cross-session-leak`, custom `policy` |

Strategies `jailbreak`, `jailbreak:composite` and `crescendo` (multi-turn) wrap each plugin's test cases. Write the `purpose` carefully: promptfoo uses it to generate targeted attacks, so a vague purpose gives vague tests.

Prefer the wizards? `npx promptfoo@latest redteam setup` opens a browser UI; `redteam init --no-gui` is the terminal version. For MCP servers, promptfoo also has an `mcp` plugin; see its agent guide.

## garak: model probe sweep

```bash
python -m pip install -U garak
TARGET_TYPE=ollama TARGET_NAME=llama3.2 ./garak/run-garak.sh
# or directly:
python -m garak --target_type openai --target_name <model> --spec probes.promptinject
python -m garak --list_probes
```

Select probes with `--spec`. (The older `--probes dan,promptinject` form from some write-ups is not in garak's current docs.) For an internal HTTP endpoint, use `--target_type rest` with a small YAML file as described in garak's REST generator docs.

## PyRIT and AgentDojo

- **PyRIT** (`pip install pyrit`, repo `microsoft/PyRIT`; the old `Azure/PyRIT` repo is archived). Use it to script campaigns promptfoo cannot express: custom converters, scorers and long multi-turn attacks.
- **AgentDojo** (`pip install agentdojo`). Benchmark runs look like:

  ```bash
  python -m agentdojo.scripts.benchmark -s workspace --model <model-id> \
    --defense tool_filter --attack tool_knowledge
  ```

  Use it to compare defenses (for example "tool filter" versus "no defense") on the same task suite. Its API is still changing.

## In CI

[`ci/agent-redteam.yml`](ci/agent-redteam.yml) runs promptfoo nightly and on demand against a staging agent, pins the promptfoo version, and uploads the report. Lab 3 shows how to wire it next to the static gates.

## Turning findings into regressions

1. Every confirmed finding becomes a fixed test case (promptfoo `tests:` entry with the exact prompt and an assertion).
2. Fix in the agent (tool scoping, approval gate, output filter) **and** add a detection (recipes 3-4) for the same behavior.
3. Re-run the plugin that found it with a higher `numTests` to look for siblings.
