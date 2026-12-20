#!/usr/bin/env bash
# Usage: run_ple_eval.sh <out-name> [task1,task2,...] [extra eval/run.py args...]
set -euo pipefail
OUT_NAME="${1:-subset}"
TASKS="${2:-}"
shift 2 || true
HARNESS=/home/ubuntu/main_GA/kaggle/_ple_harness_v2
ENVFILE=/home/ubuntu/main_GA/kaggle/ple_local.env
OUTDIR=/home/ubuntu/main_GA/kaggle/_ple_runs/$OUT_NAME
mkdir -p "$OUTDIR"
CMD=(uv run python eval/run.py "$HARNESS" --env-file "$ENVFILE" --out "$OUTDIR" --trials 1 --no-export)
if [[ -n "$TASKS" ]]; then CMD+=(--tasks "$TASKS"); fi
CMD+=("$@")
cd /tmp/ple_repo
exec sg docker -c "$(printf '%q ' "${CMD[@]}")"
