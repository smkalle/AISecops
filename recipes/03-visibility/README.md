# Recipe 3: See what agents actually did

**Goal:** endpoint visibility into coding agents (Claude Code, Codex, Cursor, OpenCode and others), with local detection and forensic timelines.

**OWASP:** ASI02, ASI03, ASI05, ASI10. **ATT&CK:** T1552, T1059, T1098.004, T1485, T1567.

## Numbat

[Numbat](https://github.com/perplexityai/numbat) (Apache-2.0, from Perplexity) normalizes agent activity from three sources into one event model:

- **Hooks and plugins** installed into the agent (live, can optionally block),
- **OTLP/HTTP logs** exported by the agent (live, detection only),
- **On-disk session files** the agent already writes (after the fact, read-only).

It then runs local [CEL](https://cel.dev/) rules, including multi-step sequence rules, and writes findings to stdout or a file. Nothing leaves the machine unless you ship it. Enforcement is off by default and opt-in per rule.

### Install

```bash
go install github.com/perplexityai/numbat/cmd/numbat@latest
# or build from a checkout
CGO_ENABLED=0 go build -trimpath -o numbat ./cmd/numbat
```

### Step 1: read-only scan of history (installs nothing)

```bash
numbat agents                 # which agents are on this machine
numbat scan                   # scan all parser-backed agents' session history
numbat scan --agent codex     # one agent
numbat timeline               # per-session forensic timeline
```

### Step 2: add this repo's example rules

```bash
numbat rules check --rules-dir ./numbat-rules              # validate + run companion tests
numbat rules list  --rules-dir ./numbat-rules              # effective catalog (built-ins + ours)
numbat scan        --rules-dir ./numbat-rules
```

| Rule | What it catches | Severity |
|------|-----------------|----------|
| [`agent_config_credential_read`](numbat-rules/agent_config_credential_read.yaml) | Agent reads MCP / agent config files that often hold tokens | medium |
| [`agent_config_modified`](numbat-rules/agent_config_modified.yaml) | Agent edits settings, hooks or MCP server lists | medium |
| [`cloud_metadata_access`](numbat-rules/cloud_metadata_access.yaml) | Requests to cloud instance metadata services | high |
| [`destructive_command`](numbat-rules/destructive_command.yaml) | `rm -rf /`, forced push, `terraform destroy`, `kubectl delete namespace` | high |
| [`pipe_to_shell`](numbat-rules/pipe_to_shell.yaml) | `curl ... \| sh` patterns | high |
| [`ssh_authorized_keys_write`](numbat-rules/ssh_authorized_keys_write.yaml) | Writes to `authorized_keys` | critical |
| [`chain_agent_config_read_then_egress`](numbat-rules/chain_agent_config_read_then_egress.yaml) | Sequence: agent config read, then an outbound transfer within 32 events | high |

Every rule has a `*_tests.yaml` companion with positive and negative cases. Numbat also ships built-in rules (for example `chain.secret_read_then_egress` and `persistence.ssh_authorized_keys`); ours use the `toolkit.*` namespace so they add to the built-ins instead of replacing them.

### Step 3: live monitoring

```bash
numbat hook install --agent codex --emit all --rules-dir /etc/numbat/rules
numbat hook status  --agent codex
```

Keep the rules directory outside agent workspaces and read-only to the monitored user, so an agent cannot edit the rules that watch it.

### Step 4 (later): enforcement

Only after a rule has run in monitor mode without false positives:

1. Add `enforce: true` and a one-line `deny_message` to the rule, bump its `version`.
2. Add test cases with `expect_enforcement`.
3. Reinstall the hook with `--enforce`.

```bash
numbat hook install --agent codex --emit all --rules-dir /etc/numbat/rules --enforce
```

An enforced sequence rule can only block the action that matches its **last** step.

## Writing your own rules

Start from numbat's [rule docs](https://github.com/perplexityai/numbat/blob/main/docs/rules.md). Practical tips:

- Begin every expression by selecting the event types it understands (`file.read`, `file.write`, `command.exec`, `network.indicator`, `tool.call`...).
- Prefer `shell_commands` (parsed) over `event.command` (raw text) when a rule might block, so comments and quoted text do not trigger it.
- For command rules, use `event.event_type == "command.exec" || (event.source_type == "otel" && event.event_type == "command.result")` so OTLP-only sources are covered without double counting.
- Give every rule a negative test that looks almost like the positive one.
- Tag rules with ATT&CK, ATLAS and OWASP IDs so findings roll up by risk.

## Forensics workflow

When a finding fires:

1. `numbat timeline` for the session: what the user asked, what the agent read, ran and sent.
2. Export a case bundle (numbat produces portable bundles with SHA-256 manifests) before anything is cleaned up.
3. Check the inventory (recipe 1) for a recently added or changed MCP server or skill: the usual entry point.
4. Rotate any credential the agent could reach, not only the one that was read.
