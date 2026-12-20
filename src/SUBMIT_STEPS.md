# PLE submission steps (ready except GitHub account push + Kaggle Writeup form)

Current local entry repo: `/home/ubuntu/main_GA/kaggle/_ple_entry`
Commit created locally: `68f532c37dacb752065c7927327fd1efa3509822` (template harness + dev artifacts unchanged; `kit check` PASS except model-proxy env check).

Because GitHub CLI here is logged in as `ARtorias742` and you corrected the account is `artorias10`, I did NOT push.

1. Create a public repo under `artorias10` (e.g. `ple-harness-entry`) and push:
   ```bash
   cd /home/ubuntu/main_GA/kaggle/_ple_entry
   git remote add origin git@github.com:artorias10/ple-harness-entry.git
   git branch -M main
   git push -u origin main
   ```
   (If using HTTPS: `https://github.com/artorias10/ple-harness-entry.git`.)
2. Copy the pushed 40-char commit SHA.
3. Kaggle Writeup page for `physical-engineerings-last-exam`: paste `WRITEUP_DRAFT.md` (~1,172 words, <=2,000), upload the 3 figures from `writeup_assets/`, include GitHub repo URL + commit SHA. Submit writeup before 2027-01-05 23:59 UTC.
4. If the repo is private, install the PLE-submission GitHub App on the repo.

Prepared assets:
- `WRITEUP_DRAFT.md`
- `writeup_assets/fig1_architecture.png`, `fig2_score_vs_cost.png`, `fig3_failure_breakdown.png`
- `writeup_assets/dev_task_rewards.csv` (trajectory stats incl. steps/tool calls)
