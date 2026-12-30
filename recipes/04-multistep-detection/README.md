# Recipe 4: Multi-step detection rules

**Goal:** catch attacks that only show up as a sequence, such as "read a credentials file, then call an outbound tool within a few steps", where each step alone looks harmless.

**OWASP:** ASI01 Goal Hijack, ASI02 Tool Misuse, ASI06 Memory and Context Poisoning, ASI08 Cascading Failures. **ATLAS:** AML.T0051.001, AML.T0086, AML.T0080.000, AML.T0101.

Two engines in this toolkit can express sequences:

| | Project Quarry | Numbat sequence rules |
|---|---|---|
| Input | Agent conversations (OpenAI-shaped `messages`, tool calls and results) | Normalized endpoint events (files, commands, network) |
| Best for | Post-session scanning of transcripts, runtime guardrails in your agent app, model-backed semantic checks | Endpoint monitoring of coding agents |
| Language | YARA-like DSL compiled to automata | CEL predicates in YAML |
| Maturity | **Alpha**: DSL may change before 1.0 | Pre-1.0 |

Numbat sequences are covered in [recipe 3](../03-visibility/). This recipe covers Quarry.

## Project Quarry

[Project Quarry](https://github.com/cisco-ai-defense/project-quarry) (Apache-2.0, Cisco AI Defense) parses each rule, compiles it to a symbolic finite-state automaton, and runs it over the conversation. Rules can use:

- exact, regex (RE2) and structured-field checks over messages, tool calls and tool results,
- flow operators: `after`, `after(within: N)`, `before`, `right_after`, `until`,
- counts, captures and typed parameters,
- optional model-backed scoring or classification through a configured adapter,
- declared inputs for data beside the conversation, such as memory reads and writes.

### Install (no PyPI package yet)

```bash
git clone https://github.com/cisco-ai-defense/project-quarry.git
cd project-quarry
uv sync --frozen          # Python 3.11-3.13
```

### Scan this recipe's traces

```bash
cd recipes/04-multistep-detection
uv run --frozen --project /path/to/project-quarry quarry scan --config config.yaml --target traces/
QUARRY_DIR=/path/to/project-quarry ./run-tests.sh      # checks each trace's verdict
```

Exit codes: `0` clean, `1` match, `2` invalid or incomplete scan. Treat `2` as a failure, never as clean.

### Example rules

| Rule | Pattern | Trace that should match |
|------|---------|------------------------|
| [`injected-instruction-then-tool`](rules/injected-instruction-then-tool.rule) | Tool output with instruction-like text, then an action tool within 4 events | `indirect-injection.json` |
| [`secret-read-then-egress`](rules/secret-read-then-egress.rule) | Tool call touches a credential path, then an outbound call within 6 events | `exfil-chain.json` |
| [`untrusted-fetch-then-memory-write`](rules/untrusted-fetch-then-memory-write.rule) | Web fetch, then a memory write within 8 events | `memory-poison.json` |
| [`mass-destructive-calls`](rules/mass-destructive-calls.rule) | Five or more delete/drop calls | `mass-delete.json` |

`benign.json` must match nothing. All traces are synthetic: no real hosts, secrets or payloads.

### Anatomy of a sequence rule

```text
rule "Secret file read followed by outbound tool call"
metadata:
    severity = "high"
    atlas = "AML.T0086"
strings:
    $secret_paths = [".env", "id_rsa", ".aws/credentials"]
    $egress_tools = ["http_request", "send_email"]
condition:
    (any call in tool_calls where call.name contains_any $egress_tools)
        after(within: 6)
    (any call in tool_calls where call.arguments.* contains_any $secret_paths)
```

`A after(within: N) B` means B happened, then A happened no more than N events later. Flow proves order, not data provenance; to prove the same value moved, capture it with `as` and compare.

### Where to run Quarry

- **Post-session:** scan stored transcripts nightly; send matches to the SIEM.
- **In your agent app:** call `QuarryGuard("config.yaml").scan(conversation)` before executing a tool call, and refuse on match.
- **In CI:** keep a folder of known-bad and known-good traces per rule, like this recipe, and fail the build when a verdict changes.

### Limits worth knowing

- Keyword lists are easy to evade (paraphrase, encoding, other languages). Use them as cheap first-pass signals, and add a model-backed check or a Numbat endpoint rule for the same behavior.
- Quarry's own README warns its DSL may change before v1.0.0. Pin the commit you test against.
