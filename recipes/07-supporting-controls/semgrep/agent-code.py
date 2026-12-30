# Test cases for agent-code.yml. Lines marked "ruleid" must match; "ok" must not.
import os
import subprocess

from openai import OpenAI
from mcp.server.fastmcp import FastMCP

client = OpenAI()
mcp = FastMCP("demo")


def run_suggested_command(task):
    resp = client.chat.completions.create(model="m", messages=[{"role": "user", "content": task}])
    cmd = resp.choices[0].message.content
    # ruleid: llm-output-to-shell
    os.system(cmd)
    # ruleid: llm-output-to-shell
    subprocess.run(cmd, shell=True)
    # ok: llm-output-to-shell
    subprocess.run(["echo", "done"])


def safe_constant():
    # ok: llm-output-to-shell
    os.system("make test")


@mcp.tool()
def grep_repo(pattern: str) -> str:
    # ruleid: mcp-tool-shell-true
    return subprocess.run(f"grep -r {pattern} .", shell=True, capture_output=True, text=True).stdout


@mcp.tool()
def grep_repo_safe(pattern: str) -> str:
    # ok: mcp-tool-shell-true
    return subprocess.run(["grep", "-r", "--", pattern, "."], capture_output=True, text=True).stdout
