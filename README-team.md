# SQE Final Project — Team Working Notes

Team: Ashar Ahmed (24i-3072, area 1), Taimoor Khaliq (24i-3052, area 2), Ali Haider (24i-3102, area 3).
System under test: [healthchecks](https://github.com/healthchecks/healthchecks) (fork: https://github.com/ashar1x/healthchecks).
Baseline: tag `baseline` → commit `ac59dec93c5179cdff471894704f360d6ee5e02a`. Submission: **29 Nov 2026**.

Read `docs/01-scope-and-test-basis.md` first — it defines scope, environment, commands and the verified behavior matrix.

## Fresh clone: from zero to running

The default branch `master` is the old Phase 4 snapshot. **Check out the integration branch before running anything:**

```bash
git clone https://github.com/ashar1x/healthchecks.git
cd healthchecks
git checkout area1/ashar
# until PRs #10 and #11 are merged, the complete evidence set is on:
# git checkout ali-final-package

bash scripts/setup.sh         # .venv + requirements.txt + requirements-dev.txt (once)
bash scripts/setup-tests.sh   # pytest, pytest-django, mutmut, pip-audit + npm install
bash scripts/reset.sh         # delete hc.sqlite, migrate, seed (safe to repeat)
export SECRET_KEY=dummy-key ALLOWED_HOSTS=localhost,127.0.0.1
bash scripts/start.sh         # http://localhost:8000 (Ctrl+C to stop)
```

Windows equivalents are `scripts/setup.ps1`, `reset.ps1`, `start.ps1`, `seed.ps1`.
`scripts/setup.sh` does **not** install pytest or the Node packages; run
`scripts/setup-tests.sh` as well, or the test commands below will fail on a
fresh clone.

Prerequisites seen in the working environment: Python 3.12.3, Node 22.23.4,
npm 10.9.9, Google Chrome (Playwright uses `channel: 'chrome'`), `pandoc` for
the PDF build, Docker for the SonarQube/ZAP jobs in CI, and `gh` for PRs and
Issues.

### Address the app correctly

Use `http://localhost:8000`. The Django default derives `ALLOWED_HOSTS` from
`SITE_ROOT=http://localhost:8000`, so `127.0.0.1` returns HTTP 400 unless you
export `ALLOWED_HOSTS=localhost,127.0.0.1` (the Playwright config does this for
its own server). If a local proxy rewrites `Host`, use `curl --noproxy '*'`.

## Credentials (synthetic, local-only — see `.env.example`)

- Superuser: `admin@example.com` / `sqe-test-pass-2026`
- All seeded users share password `sqe-test-pass-2026`: `owner@`, `member-rw@`,
  `member-ro@`, `other-owner@example.com`
- Main project rw key: `hcw_A1b2C3d4E5f6G7h8I9j0K1l2M3n4`
- Main project ro key: `hcr_Z9y8X7w6V5u4T3s2R1q0P9o8N7m6`
- Other project rw key: `hcw_B2c3D4e5F6g7H8i9J0k1L2m3N4o5`

## Test and evidence commands

```bash
SECRET_KEY=dummy-key .venv/bin/python -m pytest tests/team/ -q
npx playwright test
python tools/traceability/coverage.py --pytest-report evidence/raw/pytest-report.json
python tools/mutation/score_gate.py --no-gate
python tools/evidence/pareto.py
python tools/evidence/index.py
node tools/evidence/build-report.mjs     # writes PDF to the parent folder
```

`npx playwright test` starts the Django server itself through the `webServer`
setting in `playwright.config.js`; do not run it against a different checkout's
server on port 8000.

## Test data (from `scripts/seed.py`)

| Check | Display status | How it's made |
|---|---|---|
| `seed-new` | new | never pinged |
| `seed-up` | up | last ping 1 h ago, timeout 1 d |
| `seed-grace` | grace | last ping 1 d 30 min ago → inside grace window |
| `seed-down` | down | last ping 1 d 2 h ago, alert_after in the past |
| `seed-paused` | paused | status=paused |
| `seed-paused-manual` | paused | status=paused + manual_resume=true |
| `other-up` | up | second project (cross-project access tests) |

Ping UUIDs are derived with `uuid5` from slugs, so ping URLs are stable across resets.

## Branches, PRs and commits

- `area1/ashar` — integration branch targeted by every PR.
- `ali-final-package` — complete evidence set (PR #10); `ali-disable-upstream-workflows` (PR #11).
- Commit format: `area<N>: <what> [REQ-x / BR-x / RISK-x]`.
- Evidence rule: no fabricated evidence. Own tests live in `tests/team/`; browser tests in `tests/e2e/`.
- Every member commits under their own identity; AI use is disclosed in `docs/ai-use-record.md`.

## Known environment notes

- mutmut 3 runs on Linux/WSL2; on native Windows run it in WSL2 or in CI.
- Healthchecks overrides `createsuperuser`: use `--email ... --password ...` (no `--username`).
- API `pause`/`resume` routes have **no trailing slash**.
- The unified CI gate is `.github/workflows/ci.yml`; upstream workflows are removed in PR #11.
- The Sonar CI job needs the `SONAR_TOKEN` repository secret.
