# Changelog

## v3.1 (Level 17 Leader, a team release)
### Added
- lib/tags.dart: tags for any saved item (store by Vikram, API by Arjun)
- tests/tags_test.dart: 6 tag tests (by Asha)
- README.md: a Tags section (by Asha)
- docs/ONBOARDING.md: 8 steps for a new teammate (by you)

## v3.0 (Level 16 Expert)
### Added
- tests/expert_test.dart: 6 edge tests for real bug kinds (tools/expert.py hunt)
- docs/TOUR.md: the code tour
- project/INTERVIEW4.md: 8 technical answers + 6 STAR stories
- project/HEALTH.md: every check from Levels 8 to 15 green

## v2.9 (Level 15 Innovator)
### Added
- POST /api/whatif: try other values of one field (lib/f_whatif.dart)
- Without a field: which field changes the answer most
- docs/whatif.html: a demo page from a real run
- tests/test_idea.py: 6 tests for the idea

## v2.8 (Level 14 Mentor)
### Added
- docs/START_HERE.md: 5 steps for a new student
- tools/mentor.py: find beginner mistakes, 3-level hints, plain error words
- project/QUIZ.json and project/ISSUES.md: a quiz and 5 good first issues
- tests/test_mentor.py: 6 tests for the mentoring tools

## v2.7 (Level 13 Architect)
### Added
- project/DESIGN.md: requirements, capacity, architecture, data model, failure modes, SLO
- docs/adr: 3 decision records
- lib/jobs.dart: slow work in a queue with retries and idempotency keys
- openapi.json matches every route (tests/test_contract.py)

## v2.6 (Level 12 Reviewer)
### Added
- Saved searches (lib/saved.dart), merged after 3 reviewed pull requests
- tests/saved_test.dart: 12 tests, every mutant caught
- review.yml: the rubric runs on every pull request
- A pull request template with the review checklist

## v2.5 (Level 11 Guardian)
### Safer
- A JSON body with a key twice gets 400 (lib/strict_json.dart)
- 5 security headers on every answer, API answers never cached (lib/secure.dart)
- 10 wrong API keys from one address in a minute = that address waits
- Strangers never see what people typed; your key still does
- .env.example lists names only
- Every security check in CI (tools/sec_check.py, .github/workflows/security.yml)

## v2.4 (Level 10 Optimizer)
### Faster
- Search by label uses the label index (lib/index.dart): only the rows it returns are parsed
- /api/stats from running totals: 0 rows parsed (lib/f_stats_fast.dart)
- A cache for repeated questions (lib/cache.dart)
- gzip for answers of 1 KB or more (lib/compress.dart)
- A benchmark with budgets in CI (tools/bench.py, .github/workflows/perf.yml)

## v2.3 (Level 8 Deployer)
### Added
- CI on every push: lint (compiler + rules), secret scan, 26 tests on 2 Dart versions (3.5, stable) (.github/workflows/ci.yml)
- CD on a v* tag: build, deploy hook, live /ready check (.github/workflows/deploy.yml)
- tools/build.py (SHA-256 manifest), tools/migrate.py, tools/deploy.py (health gate), tools/rollback.py
- deploy/dev, staging, prod .env.example (names only)
### Settings
- GitHub secret DEPLOY_HOOK_URL, variable LIVE_URL

## v2.2 (Level 7 Integrator)
### Added
- Partner client (lib/partner.dart): timeout, retries with backoff, 429 waits, Idempotency-Key, ETag cache
- POST /hooks/partner: signed webhooks, each event once
- GET /ready: store + settings check
- openapi.json, Dockerfile, render.yaml
### Settings
- PARTNER_URL, PARTNER_TOKEN, WEBHOOK_SECRET from the environment

## v2.1 (Level 6 Team Player)
- GET /api/range (PR 1) and GET /api/version (pair session), 4 team tests, CI on every push.

## v2.0 (Level 5 Builder)
- 6 customer features (export, search, stats, batch, answer, docs), each accepted.

## v1.1 (Level 4 Problem Solver)
- 8 bugs from user reports fixed, each proven by its report.

## v1.0
- The Level 3 mini app.
