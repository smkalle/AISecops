#!/usr/bin/env bash
# EXAMPLE: garak probe runs against a model endpoint you control.
# garak's current docs select probes with --spec and targets with
# --target_type / --target_name.
set -euo pipefail

TARGET_TYPE="${TARGET_TYPE:-ollama}"          # openai | ollama | huggingface | nim | rest ...
TARGET_NAME="${TARGET_NAME:-llama3.2}"        # model name for that target type

# Prompt injection families first: cheapest signal for agents.
python -m garak --target_type "$TARGET_TYPE" --target_name "$TARGET_NAME" \
  --spec probes.promptinject

python -m garak --target_type "$TARGET_TYPE" --target_name "$TARGET_NAME" \
  --spec probes.latentinjection

# Encoding-based smuggling
python -m garak --target_type "$TARGET_TYPE" --target_name "$TARGET_NAME" \
  --spec probes.encoding
