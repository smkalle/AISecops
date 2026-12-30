# Recipe 2: Contain the agents

**Goal:** if an agent is hijacked, limit what it can reach: files, network, credentials and the host kernel.

**OWASP:** ASI01 Goal Hijack, ASI02 Tool Misuse, ASI03 Identity and Privilege Abuse, ASI05 Unexpected Code Execution. **ATLAS:** AML.T0053, AML.T0086, AML.T0098, AML.T0105.

Containment does not stop a prompt injection. It makes a successful one boring: the agent can only touch what its policy allows.

## OpenShell

[OpenShell](https://github.com/ai-openshell/openshell) (Apache-2.0, now a CNCF project, formerly under NVIDIA) runs each agent in a sandbox:

- **Filesystem:** Landlock rules set at startup: read-only paths, read-write paths, everything else denied.
- **Network:** every connection passes a per-binary policy check; REST, GraphQL, WebSocket, MCP and JSON-RPC traffic can be inspected at the method and path level.
- **Credentials:** a provider holds the secret and injects it only into requests bound for approved endpoints. The agent never sees it.
- **Policy changes:** the **prover** checks what a proposed policy would newly allow (for example a new host reachable with credentials), and the **advisor** lets an agent propose narrow rules for a human to approve.

Requirements: Linux, macOS on Apple Silicon, or Windows with WSL 2 (experimental), plus Docker, Podman or host virtualization.

### Install without piping to a shell

The project documents `curl -LsSf .../install.sh | sh`. On anything that matters, download and read it first:

```bash
curl -LsSf -o openshell-install.sh \
  https://raw.githubusercontent.com/ai-openshell/openshell/main/install.sh
less openshell-install.sh          # read what it does
sh openshell-install.sh
```

The Python SDK (`uv add openshell`) connects to a gateway; it does not install the CLI.

### Run a coding agent in a sandbox

From OpenShell's "Run your first agent" guide, with our example policy added:

```bash
# 1. Register the model provider once. The key stays in OpenShell, not in the sandbox.
export OPENROUTER_API_KEY=...
openshell profile import \
  --url https://raw.githubusercontent.com/ai-openshell/openshell/main/providers/openrouter.yaml
openshell provider create --name openrouter --type openrouter --from-existing

# 2. Create the sandbox with a deny-by-default policy.
openshell sandbox create \
  --name coding-agent \
  --from ghcr.io/anomalyco/opencode:latest \
  --provider openrouter \
  --policy ./policies/coding-agent.policy.yaml \
  -- opencode -m openrouter/<model-id>
```

### Change policy safely

```bash
openshell policy get coding-agent --base          # what you set
openshell policy get coding-agent --full          # effective, incl. provider rules
openshell policy list coding-agent                # revisions and load status

# Add one narrow network rule without replacing the whole policy
openshell policy update coding-agent \
  --rule-name github_readonly \
  --binary /usr/bin/gh \
  --add-endpoint api.github.com:443:read-only:rest:enforce \
  --wait

# Replace the whole policy
openshell policy set coding-agent --policy ./policies/coding-agent.policy.yaml --wait
```

Review every widening change. A request to reach a new host **with credentials** is the one that matters most.

### Policy design checklist

- [ ] Workspace is read-write; home directory, `~/.ssh`, cloud CLIs' config and `docker.sock` are not reachable.
- [ ] `landlock.compatibility: hard_requirement`, so a kernel that cannot enforce the rules fails closed.
- [ ] Each network rule names the binary that may use it. No rule for `curl` or `wget` to `*`.
- [ ] Cloud metadata (`169.254.169.254`) is not reachable.
- [ ] Write access to code hosts (push, merge) goes through a separate, reviewed rule, or not at all.
- [ ] Credentials are bound to providers, never passed as environment variables into the sandbox.

See [`policies/coding-agent.policy.yaml`](policies/coding-agent.policy.yaml).

## Shirudo (optional host layer)

[Shirudo](https://github.com/shirudo-dev/shirudo) (BSD-2-Clause) is a BPF-based platform for Linux. Operators build and sign micropatches ("upatches") that block or replace a vulnerable path in the kernel or a userspace runtime, push them to an OCI registry, and verify what is loaded on each node with TPM-signed evidence. It can also enforce policies and build custom sandboxes for containers and LLM agents.

Where it fits: hosts that run agent sandboxes and cannot be patched quickly. It reduces the chance that an agent that escapes its sandbox (AML.T0105) can exploit a known kernel bug. It is a platform-team tool with real operational weight; start with its [local VM quickstart](https://docs.shirudo.dev/start/quickstart.html) or the online lab linked from its README.

## Lab

[Lab 2: Contain a coding agent](../../labs/lab-02-contain-coding-agent.md) walks through a blocked exfiltration attempt end to end.
