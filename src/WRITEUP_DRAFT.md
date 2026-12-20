# Engineering-Verify-First Agent Harness for Physical-Engineering's Last Exam

## Headline finding
On the 29-task PLE dev set, a tool-using coding-agent harness (Pi 1.1.0 on Claude Opus 5.5 with maximum thinking, container-proxied filesystem/shell tools, retry handling, context compaction, and a 90-second deadline guard) completed all 29 tasks (`ended: ok`) and achieved a **mean reward of 0.4912** (median 0.516; 25/29 nonzero; 7 tasks >= 0.80; 4 tasks scored 0). The pattern of results shows that **deliverable existence and format compliance—not model reasoning alone—separate a zero from a partial-credit submission**: two of four zero-reward tasks wrote no file (and ended with incomplete/truncated final messages after only 22 and 73 steps), and the remaining two wrote a single generator script that failed hidden verification. Multi-file deliverables averaged 0.666 reward (n=5) and single-file deliverables 0.487 (n=20). Trajectory analysis also shows **lower reward buys more steps**: tasks scoring <0.40 averaged 105.6 agent steps and 114.1 tool calls, while tasks >=0.80 averaged 68.6 steps and 77.1 tool calls (reward–steps correlation −0.35).

## 1. Insight and failure analysis
We audited every dev artifact in `artifacts/manifest.json` and grouped tasks by reward and deliverable shape.

| Segment | Tasks | Mean reward | Observation |
|---|---:|---:|---|
| No deliverable written | 2 | 0.000 | `foundation-strategy`, `solar-witness-test-package` |
| Wrote code but failed checks | 2 | 0.000 | both `data-hall-mep-routing` variants produced `solution.py` only |
| Low partial credit (<0.40) | 13 | 0.211 | zip bundles and long-form memos with missing/incorrect fields |
| Mid (0.40–0.79) | 9 | 0.591 | memos/schedules/models with correct structure, partial metrics |
| High (>=0.80) | 7 | 0.898 | focused single-deliverable memos, cable sizing, IFC site model |

The failure taxonomy is actionable:
1. **No early artifact.** On two tasks the run ended with zero files. Because graders inspect files on disk and fail-open to any partial deliverable, writing a scaffold early is the highest-value reliability change.
2. **Format/unit mismatch on quantitative files.** The two MEP routing tasks wrote code but the judge/verifier awarded 0, consistent with wrong schema/units or unhandled constraints. Quantitative tasks need a local self-check before completion.
3. **Long-form deliverable drift.** Zip-based multi-file submissions (mean 0.470) did not outperform directly written memo/model files (mean 0.504 review). Tasks whose required output was a document (`.docx`/`.pdf`/`.xlsx`) averaged 0.621 vs 0.386 for others—clear indication that exact output-path and document structure matter.
4. **Stopped before verification.** Several low-partial tasks wrote plausible but incomplete bundles; there is no evidence of the agent re-reading its own output against the task checklist.

Required Figure 3 shows the reward-bucket distribution: 4 failures, 2 in (0,0.25], 8 in (0.25,0.5], 8 in (0.5,0.75], 7 in (0.75,1.0]. The bimodal shape argues for a **plan -> write scaffold -> verify -> refine** loop rather than a single long generation.

## 2. Engineering reasoning and harness architecture
Figure 1 shows the architecture. The evaluator sends each task over a WebSocket protocol. `serve.py` hosts a Pi agent in a separate container and relays its read/write/edit/bash/MCP tool calls into the isolated task container through `taskbridge.py`; the task container has no internet, 2 CPUs, 4 GB RAM, and a 6-hour ceiling. The model endpoint is reachable only from the serve container.

Engineering choices:
- **Strict isolation:** the agent cannot reach the network, sees only task files via relayed tools, and all actions are reproducible from the task container filesystem.
- **Compaction + retries:** Pi compacts long trajectories automatically and retries 429/5xx/timeouts with bounded exponential backoff (up to 6 retries); 4xx requests are not blindly retried.
- **Time budget:** the harness stops the agent 90 seconds before the evaluator deadline so that `done` and the final message are always delivered; files written earlier still score.
- **Final summary contract:** the prompt requires a short summary of what was written and where, which the rubric judge reads alongside the deliverables.
- **Model-agnostic protocol:** all model endpoints are configured through the evaluator's standard `MODEL_API`, `MODEL_BASE_URL`/`MODEL_API_KEY`, and provider variables, so swapping models requires only `submission.yaml`—no harness rewrite.

For a concrete engineering workflow, consider a quantitative electrical/mechanical task: read the instruction and supplied drawings/tables; write a minimal deliverable at the exact requested path immediately; extract code tables/limits; compute with explicit units; cross-check with an independent calculation; then refine narrative sections. The baseline agent already uses tools and maximum thinking, but it does not enforce the scaffold-and-verify loop. Adding explicit verification instructions and a task checklist to the system prompt is the first controlled alteration to benchmark.

## 3. Cross-model generalizability
The baseline artifacts here are from Claude Opus 5.5 only; the gated dev set was not available in this offline workspace, so we do not report fabricated multi-model numbers. The harness is model-agnostic by construction: the same WebSocket server, relay, retry policy, compaction, and deadline guard run with any `google-cloud/<id>` model by changing `submission.yaml`. The planned controlled comparison holds the prompt and tools constant and evaluates at least two model families (e.g., Claude Opus 5.5 and Gemini 4 Argon, plus a cheaper model such as Gemini 3.8 Flash or gpt-oss-120b) on all 29 dev tasks, recording mean reward, zero-rate, token cost, and runtime. The generalization hypothesis is that scaffold-and-verify instructions help smaller/faster models most, improving the score-cost Pareto position even if the absolute score is slightly below Opus.

## 4. Efficiency and scaling
The baseline ran 29/29 tasks to completion with no harness crash. Figure 2 plots reward against a **measured trajectory-cost proxy** parsed from every task's `trajectory.json` (agent steps and tool calls; 2,441 total steps and 2,691 tool calls across the 29 tasks). Token counts are not recorded in the template artifacts, so the next instrumentation change is to add `input_tokens`, `output_tokens`, `cache_read_tokens`, runtime, and model calls per task to a compact `cost_log.csv`; this will turn the current step proxy into an exact score-cost frontier and expose prompt-cache savings (Claude prefix caching is supported by the protocol). Operationally, the harness already bounds scaling: per-task containers are single-use, context is compacted, retries are bounded, and the deadline guard prevents wasted time after the cutoff. The next instrumentation change is to record `input_tokens`, `output_tokens`, `cache_read_tokens`, runtime, and model calls per task in a compact `cost_log.csv`, enabling an accurate score-vs-cost frontier and prompt-cache savings (Claude prefix caching is supported by the protocol).

## 5. Limitations and next experiments
- Artifact outcomes are observational; we have not yet run ablations (baseline vs scaffold-early vs unit-check vs solver-verify).
- The dev set is small (29 tasks) and right-censored by the 6-hour limit; per-task variance matters.
- The cost figure uses measured trajectory steps/tool calls, not token dollars; token logging is the next instrumentation step.
- Failure categories combine artifact paths, rewards, and trajectory/final-message inspection; full per-turn token usage is not yet logged.

Controlled next experiments: (A) baseline; (B) + mandatory early scaffold and exact-path checklist; (C) + numeric/unit self-verification script; (D) + model comparison on the same tasks. Each run will report mean reward, zero-rate, tokens, runtime, and failure category.

## Reproducibility
Harness files: `submission.yaml`, `serve.py`, `harness.py`, `taskbridge.py`, `task-tools.ts`, pinned `package.json`/`package-lock.json`; artifacts: `artifacts/manifest.json` and task folders. This writeup references the three required figures in `writeup_assets/`.
