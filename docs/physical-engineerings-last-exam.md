# Physical-Engineering's Last Exam (PLE) — experiment trace

## Format / grading
Stage 1 100-point writeup gate (≤2000 words, 3 required figures, GitHub repo + 40-char SHA, `kit check`/artifacts);
Stage 2 hidden 56 tasks × 3 runs in isolated containers (2 CPU, 4GB, 6h), verifier/LLM judge; performance-cost Pareto
frontier with mean score threshold ≥0.138.

## Harness / evidence completed
- Baseline from official template: Pi coding agent at max reasoning + container-proxied tools (`read/write/edit/bash` +
  MCP), bounded retries on 429/5xx, context compaction, 90s-before-deadline stop guard, model-agnostic protocol.
- Audited 29 public dev tasks in `submission-template/artifacts/`: baseline **mean reward 0.4912** (median .516;
  25/29 nonzero; 7 ≥0.80; 4 at 0). Failure modes: 2 no-deliverable zeros, 2 code-only MEP zeros, 13 low-partial
  (<.40) missing fields/units, format/archive drift, stopping before self-verification.
- Proposed verify-first model: instruction-contract extraction, early scaffold checkpoint, pre-exit delivery gate,
  numeric/unit self-verification, persistent partial outputs on disk; controlled ablation plan A baseline / B early
  scaffold / C numeric verify / D cross-model comparison.
- Writeup assets: `WRITEUP_FINAL.md`; figures `fig1_architecture.png`, `fig2_score_vs_cost.png`,
  `fig3_failure_breakdown.png` in `writeup_assets/`; evidence public notebook `artorias12/ple-harness-evidence`
  COMPLETE; `STRATEGY_V2.md`, `run_ple_eval.sh`.
- Background local eval: `_ple_runs/full1` (`uv run python eval/run.py ... --trials 1 --no-export`) running since
  16:44 UTC, currently building Docker verifier images (HF dataset fetched 33,337 files; Docker build images such as
  data-hall-mep-routing, fire-test-validation-memo, engineers-estimate-check, etc). Still running at 19:55 UTC.
- Status: writeup/evidence largely ready; GitHub push/commit SHA + kit check still needed once model proxy/credentials
  and full eval complete. No metric LB submission; Stage 1 writeup is the gate.
