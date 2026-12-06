# Tasks

## 1. Provider client

- [x] 1.1 Add `ProviderRefusedError` to `lib/race-sync/types.ts` and `providerRefused?: boolean` to `ResultsSyncSummary`; throw it from the Jolpica client on 403. Verify with a new test in `tests/jolpica-provider.test.ts` that a 403 rejects with `ProviderRefusedError` and is not retried.
- [x] 1.2 Send `user-agent` on every Jolpica request (option `userAgent`, default `race-sync (+<siteUrl>)`). Verify with a test that captures request headers.

## 2. Results sync

- [x] 2.1 Add `suggested_result` to `LockedMarket` and the `listLockedMarkets` select; skip the race fetch for first-retirement markets that already have one. Verify with a test where only suggested first retirements are locked and no request is made.
- [x] 2.2 Process Grands Prix by round descending. Verify with a test that records request order (round 23 before round 20).
- [x] 2.3 Stop provider requests for the rest of the run after a refusal and set `providerRefused`. Verify with a test where a 403 on the first round leaves later rounds unrequested.
- [x] 2.4 Status from outcome: `completed` on a fetched classification, unchanged on a failed fetch, never `completed` → `in_progress`. Verify with tests for each case; existing tests keep passing.

## 3. Integration check

- [x] 3.1 `vitest run`, `tsc --noEmit`, `node_modules/.bin/biome check .` and `openspec validate harden-results-sync --strict` all pass.

## Workflow follow-up

- After deploy: repair rounds 1–21 status to `completed` with one SQL update (production write, needs approval).
- Archive the change.
