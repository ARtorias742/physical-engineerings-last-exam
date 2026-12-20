# Google — Agent Harness on Physical-Engineering's Last Exam (PLE) — Strategy

## 1. Grading (verified from Kaggle + official repo docs)
Two-stage:
- **Stage 1 — Kaggle Writeup + pre-screening gate (100 pts, Top 100 advance):**
  1. Insight & Failure Analysis — 25
  2. Engineering Reasoning — 25
  3. Cross-Model Generalizability — 15
  4. Efficiency & Scaling — 20
  5. Clarity & Visuals — 15
  Required: <=2,000 words, 3 figures (architecture diagram, score-vs-cost plot, dev-set failure breakdown), GitHub repo link + 40-char commit SHA, `submission.yaml`, `serve.py`/`harness.py`, MIT/Apache-2.0 license, unpacked `artifacts/` (<=512 MiB, <=10,000 files, no LFS/symlinks), `uv run python -m kit check` + `kit artifacts` passing. `model_api` must be one of the official `google-cloud/<id>` models.
- **Stage 2 — 56 hidden tasks, 3 independent runs (168 runs total):**
  - 6 Structural, 9 Civil, 18 Electrical, 23 Mechanical.
  - Each task: isolated container 2 CPUs / 4 GB RAM / 6 h limit; verification scripts grade quantitative/CAD/IFC/constraints; LLM judge (Claude Opus 5.5) grades open-ended deliverables 0–1.
  - Score = mean across tasks/runs; cost = average model cost (tokens/pricing). Prizes to top 3 systems on the **performance-cost Pareto frontier** with **mean Stage 2 score >= 0.138**.
  - Final rank: Stage 2 mean score among Pareto finalists; ties break on Stage 1 score then earlier Kaggle submission.

## 2. Public intel
- Top public notebooks: `PLE Agent Harness Baseline: Dev Mean Reward 0.491`, `PLE-Bench: Context Engineering for Agent Harnesses`, `PELE Dev Set Audit and Deterministic Verifiers`, `PLE Field Guide | Audit Excel and CAD Handoffs`, `Verifiable Physics-First Engineering Harness`, `Code-Gated Dual-Tier Agent Harness`.
- Official repo `google-research/ple` and template `physical-engineerings-last-exam/submission-template` are public; template (`pi-opus` on Claude Opus 5.5) already contains valid dev artifacts and scores ~0.49 mean reward.
- Dev tasks are on Hugging Face (`google/physical-engineerings-last-exam`), gated (HF token needed for local eval). Not on Kaggle dataset, so notebook works off attached artifacts/template.

## 3. Strategy to top 10
### 3.1 Harness design (biggest score lever)
- **Start from template** (`submission-template/` included) or `sample_submissions/plan-verify` / `custom-openai`.
- Add a **plan → verify → write deliverable** loop:
  - mandatory units/dimensional analysis and code-table lookup checks;
  - run local solvers/verifiers (e.g. calculations, geometry checks) before finalizing;
  - write a valid partial deliverable to the expected path early, then refine (failures still grade files already written);
  - budget time against 6 h/task and wrap up before timeout;
  - structured error recovery for tool failures and 429/5xx retries (never retry 400).
- **Context engineering:** task prompt + file tree summary + relevant drawing/CAD/code snippets, compact trajectory, avoid dumping whole large files.
- **Model choice:** test across models (Claude Opus 5.5, Gemini 3.8 Flash, Gemini 4 Argon, Qwen3 Coder 480B, DeepSeek-V3.2, GLM-5.2, etc.) on 29 dev tasks; pick model with best score/cost trade-off for Stage 2.

### 3.2 Stage 1 writeup (must not be an afterthought)
- Run controlled ablations on dev set (e.g. baseline vs +unit-check vs +solver-verify) and plot score vs tokens/calls/runtime.
- Categorize failures from trajectories: misread drawing callout, wrong code clause, unit error, stopped early, tool/protocol error.
- Compare at least two models and report which changes generalize.
- Keep under 2,000 words; put headline finding first; include the 3 required figures and >=2 model comparison table.

### 3.3 9-hour Kaggle plan
The actual Stage 2 runs happen on evaluator containers, not Kaggle. Use Kaggle GPU to:
1. Inspect/parse dev artifacts and build failure-analysis figures/table (notebook).
2. If internet + HF token allowed, run local dev harness / model comparisons with open-weight or hosted models (or run on your own machine; Docker/uv needed for full `kit check`).
3. Finalize writeup evidence and review commit/artifacts.

## 4. Deliverables
- `submission-template/`: working baseline harness + dev artifacts (`pi-opus`, Claude Opus 5.5) to fork into your GitHub repo.
- `notebook.ipynb`: Kaggle-ready evidence workbench — parses `artifacts/manifest.json`, creates required 3 figures, exports tables and writeup outline.
- To submit: commit harness + artifacts in one commit on GitHub, run `uv run python -m kit check`, then submit 40-char SHA via Kaggle Writeups.
