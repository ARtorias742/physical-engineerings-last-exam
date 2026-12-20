# Engineering-Verify-First Agent Harness for Physical-Engineering's Last Exam

## Abstract
We evaluate a tool-using coding-agent harness on the 29-task public dev set of Physical-Engineering's Last Exam (PLE). The baseline entry couples a Pi coding agent running at maximum reasoning effort with container-proxied filesystem, shell, and MCP tools, bounded retries, context compaction, and a deadline guard. It completes all 29 tasks and achieves a mean reward of **0.4912** (median 0.516; 25/29 nonzero; 7 tasks ≥0.80; 4 tasks at 0). Our artifact-level failure analysis shows that deliverable existence, exact path/format compliance, and self-verification—rather than model reasoning alone—separate zero-credit runs from partial credit. We use these observations to specify a verify-first harness design and a controlled ablation programme for PLE.

## 1. Setup and scoring
PLE Stage 1 is a 100-point writeup gate; Stage 2 evaluates the submitted harness on 56 hidden tasks across structural, civil, electrical, and mechanical engineering. Each task runs in an isolated container with no internet, 2 CPUs, 4 GB RAM, and a 6-hour limit; programmatic verifiers and an LLM rubric judge score deliverables on [0, 1]. The public dev set contains 29 tasks spanning the same four disciplines and is used here for diagnostic evidence.

## 2. Harness architecture
The submitted baseline is an unmodified Pi-based harness. The evaluator communicates with `serve.py` over WebSocket; the serve container hosts the agent and relays `read`, `write`, `edit`, `bash`, and MCP tool calls into the isolated task container through `taskbridge.py`. The model endpoint is reachable only from the serve container.

Key engineering properties:
- **Isolation and reproducibility:** the agent sees only the task container filesystem and cannot access external networks; all deliverables are written under task-specified paths.
- **Retry and compaction:** bounded exponential backoff handles transient 429/5xx responses (up to six retries); automatic context compaction keeps long trajectories within the model window.
- **Deadline guard:** the agent stops 90 seconds before the evaluator deadline so that `done` and the final message are delivered; files written earlier remain gradable.
- **Model-agnostic protocol:** model endpoints are configured through the evaluator's standard `MODEL_API`, `MODEL_BASE_URL`/`MODEL_API_KEY`, and provider variables, so changing `model_api` in `submission.yaml` requires no harness rewrite.
- **Final-summary contract:** the prompt requires a concise summary of what was written and where; rubric judges read this alongside deliverable files.

## 3. Dev-set evidence and failure analysis
We audited every task artifact in `artifacts/manifest.json`, including deliverables, final messages, and trajectory lengths.

| Segment | Tasks | Mean reward | Observation |
|---|---:|---:|---|
| No deliverable written | 2 | 0.000 | `foundation-strategy`, `solar-witness-test-package` |
| Wrote code but failed verification | 2 | 0.000 | both `data-hall-mep-routing` variants produced `solution.py` only |
| Low partial credit (<0.40) | 13 | 0.211 | zip bundles and long memos with missing/incorrect fields |
| Mid (0.40–0.79) | 9 | 0.591 | correct structure, partial quantitative content |
| High (≥0.80) | 7 | 0.898 | focused single-deliverable memos, cable sizing, IFC site model |

By grading mode, `checks` tasks average 0.414 (2 zeros), `rubric` tasks 0.577 (1 zero), and `checks-judge` tasks 0.403 (1 zero). Multi-file deliverables average 0.666 reward (n=5) versus 0.487 for single-file deliverables (n=20); document-format deliverables average 0.621 versus 0.386 for other formats. Trajectory statistics show an inverse relation between reward and effort: tasks scoring <0.40 average 105.6 agent steps and 114.1 tool calls, while tasks scoring ≥0.80 average 68.6 steps and 77.1 tool calls (reward–steps correlation −0.35).

Four failure mechanisms are actionable:
1. **No early artifact.** Two zero-score runs ended with no files, with incomplete/truncated final messages after only 22 and 73 steps. Because graders inspect files on disk, writing a valid scaffold early is the highest-value reliability change.
2. **Format/unit mismatch on quantitative outputs.** Both MEP routing runs wrote a generator script but received zero from hidden checks, consistent with schema, unit, or constraint failures. Quantitative tasks require local self-check scripts.
3. **Archive and multi-file drift.** ZIP-based multi-file submissions (mean 0.470) did not outperform direct document deliverables; missing or misnamed fields are common.
4. **Stopping before verification.** Several low-partial runs wrote plausible but incomplete bundles with no evidence of re-reading outputs against the task checklist.

Figure 3 shows the reward-bucket distribution (4 zeros, 2 in (0, 0.25], 8 in (0.25, 0.5], 8 in (0.5, 0.75], 7 in (0.75, 1.0]); the bimodal shape motivates a plan → write scaffold → verify → refine loop.

## 4. Engineering reasoning and proposed verify-first loop
Consider a representative quantitative electrical or mechanical task: read the instruction and supplied drawings/tables; identify every requested deliverable path and format; write a minimal valid scaffold immediately; extract governing code tables and limits; compute with explicit units in Python; cross-check with an independent calculation; and finally refine narrative sections and re-open every file before finishing.

The baseline agent already uses tools and maximum thinking but does not enforce this loop. Our verify-first harness design adds:
- **Instruction-contract extraction:** parse required output paths from the task instruction and inject a deliverable checklist.
- **Early-scaffold checkpoint:** after a small number of turns or fraction of the time budget, detect whether a deliverable exists and, if not, force the model to write a complete first version.
- **Pre-exit delivery gate:** before accepting a no-tool final answer, verify that a deliverable exists at an instruction path (or acceptable output location) and sanity-check format: non-empty, valid zip/docx/xlsx archive, `.py` syntax, `.ifc` header, JSON parse. Failed checks are returned to the model for repair.
- **Persistent state on disk:** all intermediate scripts and partial outputs remain on the task filesystem, so a timeout still yields gradable files.

## 5. Cross-model generalizability
The baseline artifacts come from Claude Opus 5.5 only, so we do not report fabricated multi-model numbers. The harness is model-agnostic by construction: the same WebSocket server, relay, retry policy, compaction, and deadline guard can be run with any official `google-cloud/<id>` model by changing `submission.yaml`. A planned controlled comparison holds prompts and tools constant and evaluates at least two model families—for example Claude Opus 5.5, Gemini 4 Argon, and a lower-cost model such as Gemini 3.8 Flash or gpt-oss-120b—on all 29 dev tasks, reporting mean reward, zero-rate, token cost, and runtime. The working hypothesis is that scaffold-and-verify instructions help smaller/faster models most and improve the score–cost Pareto position even if absolute accuracy is slightly below the largest model.

## 6. Efficiency and scaling
The baseline completed 29/29 tasks with no harness crash. Figure 2 plots reward against a measured trajectory-cost proxy parsed from each task's `trajectory.json` (2,441 total steps and 2,691 tool calls across 29 tasks). Token counts are not recorded in the template artifacts; the next instrumentation step is to log `input_tokens`, `output_tokens`, `cache_read_tokens`, runtime, and model calls per task to a compact `cost_log.csv`. This will turn the current step/tool-call proxy into an exact score–cost frontier and expose prompt-cache savings (the protocol supports Claude prefix caching). Operationally, per-task containers are single-use, context is compacted, retries are bounded, and the deadline guard prevents wasted computation after cutoff.

## 7. Limitations and next experiments
- Artifact outcomes are observational; we have not yet completed controlled ablations on the full dev set.
- The dev set is small (29 tasks) and right-censored by the 6-hour limit; per-task variance matters.
- The cost figure uses trajectory steps/tool calls rather than token dollars; token logging is required for an accurate Pareto plot.
- Failure categories combine artifact paths, rewards, and trajectory/final-message inspection.

Controlled experiments currently specified: (A) baseline; (B) mandatory early scaffold and exact-path checklist; (C) numeric/unit self-verification script; (D) model comparison on the same tasks. Each run should report mean reward, zero-rate, tokens, runtime, and failure category.

## 8. Reproducibility
Harness files: `submission.yaml`, `serve.py`, `harness.py`, `taskbridge.py`, `task-tools.ts`, and pinned `package.json`/`package-lock.json`. Dev artifacts: `artifacts/manifest.json` and task folders. The three required figures are in `writeup_assets/` (`fig1_architecture.png`, `fig2_score_vs_cost.png`, `fig3_failure_breakdown.png`). The public evidence notebook is `notebook.ipynb`.
