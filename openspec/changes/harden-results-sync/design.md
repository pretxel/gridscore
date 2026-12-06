# Design

## Context

- `runResultsSync` groups locked markets by Grand Prix (`Map` in query order) and loads each session at most once per Grand Prix through `load()`, which swallows errors into `null` and counts them.
- After its markets, each Grand Prix gets `completed` when `cache.race` is truthy, otherwise `in_progress`. A failed or never-attempted race fetch therefore writes `in_progress`, including over `completed`.
- First-retirement markets are only ever suggested (admin confirms). `hasRecentLocks` already ignores ones that have a suggestion; the main loop does not.
- The Jolpica client spaces requests (300 ms), retries 429 once, throws on any other non-OK status, and sends only `accept`.

## Goals / Non-Goals

**Goals:** fewer requests per run, the newest weekend first, no further requests once refused, no status corruption.

**Non-Goals:** retrying 403s (a refusal will not clear in seconds), changing the calendar sync beyond the shared `User-Agent`, repairing existing data.

## Decisions

1. **Skip suggested first retirements before fetching.** `LockedMarket` gains `suggested_result` (already a column). A market with a suggestion counts as pending and does not call `load("race")`. Alternative: keep fetching to refresh the suggestion. Rejected: classifications are final within days, and the admin owns the decision.
2. **Sort by round descending.** Done on the grouped entries. Cheap, and it puts the weekend people are waiting for ahead of backlog.
3. **Typed refusal error.** The Jolpica client throws `ProviderRefusedError` (status 403) from `types.ts`. `load()` sets a run-level `refused` flag on it; later `load()` calls return `null` without fetching and mark that session as failed. The loop ends after the current Grand Prix. `ResultsSyncSummary.providerRefused` is `true` then. Alternative: abort by throwing. Rejected: markets resolved earlier in the run should still be saved, and the summary should still be recorded.
4. **Status from outcome.** Track failed session keys per Grand Prix. `completed` if `cache.race`; leave unchanged if the race fetch failed; otherwise `in_progress` unless the Grand Prix is already `completed`.
5. **User-Agent.** `JolpicaOptions.userAgent`, defaulting to `race-sync (+<env.siteUrl>)`. It identifies the deployment to the provider so a block can be traced to a contact point.

## Risks / Trade-offs

- [Refusal is by IP or policy, not volume] → The run still stops cleanly and reports `providerRefused`, so the admin knows to enter results by hand.
- [A suggestion was wrong and the provider later corrected it] → The admin still confirms every first retirement.
- [Rounds 1–21 stay `in_progress` until repaired] → One-off SQL after deploy, tracked outside this change.
