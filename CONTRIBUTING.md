# Contributing

Thanks for helping. The tools in this toolkit change weekly, so the most valuable contributions are **corrections** and **tested examples**.

## What we welcome

- **Corrections:** a command, flag, repo location or license that changed. Update [docs/tool-status.md](docs/tool-status.md) and its verification date in the same pull request.
- **Rules:** Numbat, Quarry, Sigma or Semgrep rules for agent behavior, each with positive and negative test cases.
- **Labs:** end-to-end walkthroughs that someone can finish in under an hour.
- **Mappings:** better OWASP Agentic / MITRE ATLAS / ATT&CK mappings, with a source.

## Rules for content

1. **Verify against the source.** Link the tool's own repo or docs for every command you add. Do not copy commands from blog posts or AI-generated summaries without running or checking them.
2. **Mark examples as examples.** Rules, policies and configs here are teaching material. Say so in a header comment.
3. **Test every rule.**
   - Numbat: a `*_tests.yaml` companion with at least one `match` and one near-miss `no_match`.
   - Quarry: a synthetic trace in `traces/` and an entry in `run-tests.sh`.
   - Semgrep: `# ruleid:` and `# ok:` annotations in a test file next to the rule.
   - Sigma: must pass `sigma check`.
4. **No live payloads, real secrets or real targets.** Use canary values (`CANARY-NOT-A-SECRET`) and the reserved `.invalid` / `example.invalid` domains. No working malware, no real credentials, no third-party hosts as targets.
5. **Pin what CI runs.** Actions by commit SHA with a version comment; packages by exact version.
6. **No vendor marketing.** Describe what a tool does and its limits, including data it sends off the machine.

## Workflow

1. Fork and branch.
2. Make the change and run the relevant checks locally:
   ```bash
   numbat rules check --no-builtin-rules --rules-dir recipes/03-visibility/numbat-rules
   QUARRY_DIR=/path/to/project-quarry recipes/04-multistep-detection/run-tests.sh
   semgrep --test recipes/07-supporting-controls/semgrep/
   sigma check recipes/06-detection-engineering/sigma/
   uvx zizmor .github/workflows/
   ```
3. Open a pull request describing what you verified and where. CI runs the same checks.

## Licensing

By contributing you agree that your contribution is licensed under the [MIT License](LICENSE).
