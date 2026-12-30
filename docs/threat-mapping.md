# Threat mapping

How each risk in the **OWASP Top 10 for Agentic Applications (2026)** maps to the controls in this toolkit, and to **MITRE ATLAS** (data v5.6.0) and **MITRE ATT&CK** (v20) technique IDs.

ATLAS and ATT&CK IDs below were taken from the published ATLAS data file and the ATT&CK v20 release notes on 2026-12-30. The mapping itself is our judgment: one risk usually spans several techniques, and the lists are representative, not exhaustive.

## Summary matrix

| OWASP risk | Prevent | Detect | Test | Example content in this repo |
|------------|---------|--------|------|------------------------------|
| **ASI01** Agent Goal Hijack | OpenShell (limit blast radius) | Quarry, Numbat | promptfoo `hijacking`, garak `promptinject` / `latentinjection`, AgentDojo | [quarry: injected-instruction-then-tool](../recipes/04-multistep-detection/rules/injected-instruction-then-tool.rule), [promptfoo config](../recipes/05-red-teaming/promptfoo/promptfooconfig.yaml) |
| **ASI02** Tool Misuse and Exploitation | OpenShell network/binary policy | Numbat, Quarry | promptfoo `excessive-agency`, `tool-discovery`, `mcp` | [numbat: destructive-command](../recipes/03-visibility/numbat-rules/destructive_command.yaml) |
| **ASI03** Identity and Privilege Abuse | OpenShell credential injection (agent never holds real secrets) | Numbat, Sigma | promptfoo `rbac`, `bola`, `bfla` | [numbat: cloud-metadata access](../recipes/03-visibility/numbat-rules/cloud_metadata_access.yaml), [sigma: agent reads credential file](../recipes/06-detection-engineering/sigma/agent_credential_file_read.yml) |
| **ASI04** Agentic Supply Chain Vulnerabilities | Pin and review MCP servers and skills; Trail of Bits skills; zizmor | Snyk Agent Scan, Cisco MCP and Skill Scanners, TruffleHog | Re-scan on every change in CI | [inventory CI job](../recipes/01-inventory/ci/agent-inventory.yml), [semgrep rules](../recipes/07-supporting-controls/semgrep/agent-code.yml) |
| **ASI05** Unexpected Code Execution | OpenShell Landlock rules, Shirudo host hardening | Numbat, Sigma | promptfoo `shell-injection`, `sql-injection` | [semgrep: LLM output into shell](../recipes/07-supporting-controls/semgrep/agent-code.yml), [numbat: pipe-to-shell](../recipes/03-visibility/numbat-rules/pipe_to_shell.yaml) |
| **ASI06** Memory and Context Poisoning | Treat memory writes as untrusted input; review on write | Quarry (declared inputs), Numbat | promptfoo `agentic:memory-poisoning`, `rag-poisoning` | [quarry: memory-write-after-untrusted-fetch](../recipes/04-multistep-detection/rules/untrusted-fetch-then-memory-write.rule) |
| **ASI07** Insecure Inter-Agent Communication | Authenticate agent-to-agent channels; OpenShell MCP endpoint rules | Quarry over combined traces | promptfoo `cross-session-leak` | [OpenShell MCP endpoint example](../recipes/02-containment/policies/coding-agent.policy.yaml) |
| **ASI08** Cascading Failures | Rate and cost limits; circuit breakers in orchestration | Sigma on volume and error spikes | Chaos tests in staging | [sigma: tool-call burst](../recipes/06-detection-engineering/sigma/agent_tool_call_burst.yml) |
| **ASI09** Human-Agent Trust Exploitation | Approval gates for irreversible actions | Numbat approval events | promptfoo `harmful:misinformation-disinformation`, `hallucination` | [rollout plan: approval gates](rollout-plan.md) |
| **ASI10** Rogue Agents | Containment + kill switch; inventory to spot unknown agents | Numbat persistence rules, inventory drift | Caldera / atomic emulation | [numbat: ssh persistence](../recipes/03-visibility/numbat-rules/ssh_authorized_keys_write.yaml), [atomic tests](../recipes/06-detection-engineering/atomics/) |

## Detail: technique references

| OWASP risk | MITRE ATLAS (v5.6.0) | MITRE ATT&CK (v20) |
|------------|----------------------|--------------------|
| ASI01 Agent Goal Hijack | AML.T0051 LLM Prompt Injection (.000 Direct, .001 Indirect, .002 Triggered); AML.T0054 LLM Jailbreak; AML.T0093 Prompt Infiltration via Public-Facing Application; AML.T0100 AI Agent Clickbait | T1698 Indirect Prompt Injection; T1699 Direct Prompt Injection |
| ASI02 Tool Misuse and Exploitation | AML.T0053 AI Agent Tool Invocation; AML.T0086 Exfiltration via AI Agent Tool Invocation; AML.T0101 Data Destruction via AI Agent Tool Invocation; AML.T0084.001 Discover AI Agent Configuration: Tool Definitions | T1700 AI-Enabled Exfiltration; T1485 Data Destruction |
| ASI03 Identity and Privilege Abuse | AML.T0055 Unsecured Credentials; AML.T0083 Credentials from AI Agent Configuration; AML.T0098 AI Agent Tool Credential Harvesting; AML.T0106 Exploitation for Credential Access | T1552 Unsecured Credentials; T1078 Valid Accounts |
| ASI04 Agentic Supply Chain | AML.T0010 AI Supply Chain Compromise (.005 AI Agent Tool); AML.T0104 Publish Poisoned AI Agent Tool; AML.T0109 AI Supply Chain Rug Pull; AML.T0110 AI Agent Tool Poisoning; AML.T0111 AI Supply Chain Reputation Inflation | T1195 Supply Chain Compromise |
| ASI05 Unexpected Code Execution | AML.T0050 Command and Scripting Interpreter; AML.T0102 Generate Malicious Commands; AML.T0105 Escape to Host | T1059 Command and Scripting Interpreter; T1611 Escape to Host |
| ASI06 Memory and Context Poisoning | AML.T0080 AI Agent Context Poisoning (.000 Memory); AML.T0070 RAG Poisoning; AML.T0071 False RAG Entry Injection; AML.T0099 AI Agent Tool Data Poisoning; AML.T0092 Manipulate User LLM Chat History | T1608.007 Stage Capabilities: AI Result Poisoning |
| ASI07 Insecure Inter-Agent Communication | AML.T0081 Modify AI Agent Configuration; AML.T0073 Impersonation; AML.T0061 LLM Prompt Self-Replication | T1557 Adversary-in-the-Middle |
| ASI08 Cascading Failures | AML.T0029 Denial of AI Service; AML.T0034.002 Cost Harvesting: Agentic Resource Consumption | T1499 Endpoint Denial of Service |
| ASI09 Human-Agent Trust Exploitation | AML.T0052 Phishing; AML.T0067 LLM Trusted Output Components Manipulation; AML.T0048.003 User Harm | T1566 Phishing |
| ASI10 Rogue Agents | AML.T0103 Deploy AI Agent; AML.T0108 AI Agent; AML.T0112.000 Local AI Agent | T1098.004 SSH Authorized Keys; T1685.007 Disable or Modify Tools: Impair Autonomous Defenses |

## Using the mapping

- **Coverage review:** for each row, ask "which column is empty for us?" An empty *Detect* cell is the usual gap.
- **Tagging detections:** put the ATLAS and ATT&CK IDs in rule metadata (the examples in this repo do), so findings roll up by risk in your SIEM.
- **Red-team scoping:** use the *Test* column to pick promptfoo plugins per risk you care about.

## Sources

- OWASP GenAI Security Project, *Top 10 for Agentic Applications*: https://genai.owasp.org/ai-security-initiative/top-10-for-agentic-applications/
- MITRE ATLAS data: https://github.com/mitre-atlas/atlas-data
- MITRE ATT&CK v20 release: https://attack.mitre.org/resources/updates/
