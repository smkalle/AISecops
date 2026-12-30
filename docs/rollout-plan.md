# Rollout plan

A phased plan for a SecOps team adopting this toolkit. It assumes a pilot group of 10-50 developer machines running coding agents, and one CI platform.

## Days 0-30: know and contain

**Goal:** an inventory you trust, and one agent fleet in a sandbox.

| Step | Owner | Done when |
|------|-------|-----------|
| Agree data-handling rules for scanners that call cloud APIs (Snyk Agent Scan, LLM-judge modes) | Security + privacy | Written decision on which hosts may use cloud analysis |
| Run inventory on pilot machines ([recipe 1](../recipes/01-inventory/)) | SecOps | Every MCP server and skill on pilot hosts is listed with an owner |
| Remove or pin anything unowned or flagged | Platform | No unowned MCP servers; versions pinned in config |
| Run `numbat scan` read-only on pilot hosts ([recipe 3](../recipes/03-visibility/)) | SecOps | Baseline of findings triaged; noisy rules tuned |
| Sandbox one agent in OpenShell with the [example policy](../recipes/02-containment/policies/coding-agent.policy.yaml) | Platform | Developers can do normal work; denied requests reviewed weekly |
| Add inventory + supporting-controls CI to agent-related repos ([recipe 7](../recipes/07-supporting-controls/)) | AppSec | zizmor, TruffleHog and Semgrep run on every PR |

## Days 31-60: see and detect

**Goal:** live telemetry and multi-step detections that fire on real attacks and stay quiet otherwise.

| Step | Owner | Done when |
|------|-------|-----------|
| Install Numbat hooks in monitor mode on pilot hosts | SecOps | Events arrive in the SIEM or a local NDJSON sink |
| Load the [example Numbat rules](../recipes/03-visibility/numbat-rules/) and write 3 of your own | Detection eng. | `numbat rules check` passes in CI with companion tests |
| Add [Quarry rules](../recipes/04-multistep-detection/) for post-session scanning of agent transcripts | Detection eng. | Lab 1 passes against your own data shape |
| Convert [Sigma rules](../recipes/06-detection-engineering/sigma/) to your SIEM | Detection eng. | Rules deployed; each has a test event |
| Run the [atomic tests](../recipes/06-detection-engineering/atomics/) in a lab | Red team | Each test produces the expected alert |

## Days 61-90: break and gate

**Goal:** continuous red teaming and a small, trusted set of blocking rules.

| Step | Owner | Done when |
|------|-------|-----------|
| promptfoo red team on each in-house agent ([recipe 5](../recipes/05-red-teaming/)) | AppSec | Baseline report stored; regressions fail CI |
| garak scan of each model endpoint you host | ML platform | Report reviewed; findings ticketed |
| Turn on enforcement for 1-3 rules with near-zero false positives | SecOps | Enforced rules have run 30 days in monitor mode with no false positives |
| Approval gates for irreversible actions (deploy, delete, send, pay) | Platform | Agents cannot take these actions without a human click |
| Tabletop: a hijacked coding agent | SecOps + IR | Runbook updated with Numbat `timeline` and case-bundle steps |

## Metrics worth tracking

- Percentage of agent hosts with a current inventory scan.
- Number of MCP servers and skills without an owner.
- Percentage of agent sessions running inside a sandbox.
- Mean time from a red-team finding to a fixed regression test.
- Detection rules with a passing test case, out of all rules deployed.
