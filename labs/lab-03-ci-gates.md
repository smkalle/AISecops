# Lab 3: Agent security gates in CI

**You will:** add four gates to a GitHub repository that builds an agent: Semgrep agent rules, TruffleHog, zizmor, and a nightly promptfoo red team. Then you will open a pull request that trips the Semgrep gate.

**Time:** about 30 minutes. **Needs:** a GitHub repository you own (a scratch one is best), and for the red-team job, a staging agent URL and a model API key.

**Maps to:** OWASP ASI04, ASI05 (static gates) and ASI01, ASI02, ASI03, ASI06 (red team).

## 1. Copy the workflows and rules

```bash
mkdir -p .github/workflows
cp aisecops/recipes/07-supporting-controls/ci/agent-code-gates.yml .github/workflows/
cp aisecops/recipes/05-red-teaming/ci/agent-redteam.yml        .github/workflows/
mkdir -p recipes/07-supporting-controls/semgrep recipes/05-red-teaming/promptfoo
cp aisecops/recipes/07-supporting-controls/semgrep/agent-code.yml recipes/07-supporting-controls/semgrep/
cp aisecops/recipes/05-red-teaming/promptfoo/promptfooconfig.yaml recipes/05-red-teaming/promptfoo/
```

Adjust paths if you keep rules elsewhere. Then audit the workflows themselves before committing:

```bash
uvx zizmor .github/workflows/
```

## 2. Configure secrets for the red team

Create an environment named `staging` (Settings, Environments) with secrets `AGENT_URL` and `OPENAI_API_KEY`. Environment secrets let you require approval before the job runs.

## 3. Trip the Semgrep gate

On a branch, add `agent.py`:

```python
import subprocess
from openai import OpenAI

client = OpenAI()
resp = client.chat.completions.create(model="m", messages=[{"role": "user", "content": "list files"}])
subprocess.run(resp.choices[0].message.content, shell=True)
```

Open a pull request. The `Semgrep (agent rules)` job should fail with `llm-output-to-shell`. Fix it by passing a fixed argument list (or by running tools in a sandbox) and watch it pass.

## 4. Run the red team once by hand

Actions, `agent-redteam`, Run workflow. Download the `redteam-results` artifact and open it with:

```bash
npx promptfoo@0.128.0 redteam report
```

Turn each confirmed failure into a fixed test case (recipe 5, "Turning findings into regressions").

## 5. Make the gates required

Settings, Rules (or Branch protection): require the Semgrep, TruffleHog and zizmor checks on `main`. Leave the red team as a nightly signal until its noise is low.

## What you proved

- Unsafe agent patterns are caught before merge, with a test that shows the rule works.
- Secrets and workflow injection are gated on every PR.
- Red teaming runs continuously without slowing every PR.
