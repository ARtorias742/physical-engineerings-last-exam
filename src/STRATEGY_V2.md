# PLE Strategy V2 — verify-first harness + cheap-model ablation programme

## Goal
Reach a top-10 Stage 1 writeup / Stage 2 Pareto position by combining (a) a reliability-gated
agent harness that never exits without a valid deliverable and (b) real controlled dev-set
evidence on at least two models. Final submission declares an official
`google-cloud/<id>` model; local dev artifacts may be generated with a cheaper
OpenAI-compatible model and documented (rules approved in staff clarification).

## Baseline audit (from `_ple_entry/artifacts/manifest.json`, 29 dev tasks, Pi/Opus)
- Mean reward **0.4912**, 4 zeros / 29; 25 nonzero.
- By grader: `checks` 0.414 (2 zeros), `rubric` 0.577 (1 zero), `checks-judge` 0.403 (1 zero).
- Two zeros (`foundation-strategy`, `solar-witness-test-package`) wrote **zero deliverables**:
  trajectories ended mid-work (73 and 22 steps) with no final file; task instructions explicitly
  asked for an early complete deliverable but the template harness had no enforcement.
- Two zeros (`data-hall-mep-routing`, `-offset`) wrote only `solution.py` with unresolved
  geometric/clearance guesses.
- `.zip` deliverables average much lower (0.28–0.69) than direct document deliverables
  (0.52–1.00), indicating schema/required-file mismatch is the main partial-credit loss.

## Harness V2 (`_ple_harness_v2/`, based on official `custom-openai` sample)
Adds to the robust official OpenAI-compatible loop (streaming, retries, context compaction,
MCP direct/proxy tools, signed-thinking preservation):
1. **Instruction contract extraction** — parses exact absolute/relative deliverable paths from
   the task instruction and injects them in a second user message.
2. **Baseline filesystem snapshot** — records all files under workdir, `/filesystem`, `/app/files`,
   `/app/output`, then detects created/modified files.
3. **Early-scaffold checkpoint** — after 12 assistant tool turns or 10% of the time budget, if
   no deliverable exists, injects a hard reminder into the tool result to write a complete first
   version immediately (repeats every 15 turns / +10% time).
4. **Pre-exit delivery gate** — before accepting a no-tool final answer, verifies a changed
   deliverable exists at an instruction path (or deliverable-like path) and runs format sanity
   checks: non-empty, zip/docx/xlsx integrity, `.py` compile, `.ifc` header, JSON parse. Failure
   sends a specific repair message back (up to 2 rounds).
5. **Cost/usage** — official loop reports token usage via `session.usage`, so `results.json`
   yields exact input/output/cached tokens per task for score-vs-cost analysis.

## Experimental plan once HF gate access is active
1. `kit check` V2 with OpenRouter `deepseek/deepseek-v4.1-flash` (already PASS build/model/listen/smoke/mcp).
2. Small representative subset (6 tasks) to validate gate and compare against baseline:
   zero-file (`foundation-strategy`, `solar-witness-test-package`), zero-check
   (`data-hall-mep-routing`), checks (`wind-diaphragm-shear`, `lv-cable-sizing`), rubric
   (`fire-test-validation-memo`).
3. Full 29-task run on `deepseek/deepseek-v4.1-flash` (very low $/M tokens, 1M context) with
   `anthropic/claude-opus-5.5` as judge (official judge family) for comparable rubric scores.
4. Cross-model ablation on the same subset with a second family (e.g.
   `nvidia/nemotron-3-ultra-550b-a55b:free` or `google/gemini-3.8-flash`), reporting mean
   reward, zero-rate, tokens/task, runtime.
5. Regenerate figures + writeup with measured numbers; switch `submission.yaml` to the chosen
   `google-cloud/<id>` model, commit artifacts + harness together, and submit via GitHub SHA.

## Files
- `_ple_harness_v2/` — experimental harness entry (working kit-check)
- `ple_local.env` — local secrets (chmod 600, outside entry, never committed)
- `_ple_runs/` — evaluation outputs for ablations
