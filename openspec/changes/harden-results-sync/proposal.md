# Proposal

## Why

Since 29 Nov 2026 every results sync ends `partial`: Jolpica answers the first one or two requests, then returns `403 Forbidden` for the rest (21 errors on 6 Dec). The run re-downloads race results for every round that still has a first-retirement market waiting for the admin, so it sends about 22 requests in a row, and it sends them with no identifying `User-Agent`. Each failed fetch also sets that Grand Prix back to `in_progress`, which has already flipped rounds 1–21 from `completed`. The season finale (Abu Dhabi, ×2) is scored by the next run, and it is queued behind those 21 rounds.

## What Changes

- The results sync no longer fetches race results only to re-suggest a first retirement that already has a suggestion.
- The sync handles the newest round first, so the latest weekend is fetched before older backlog.
- When the provider refuses a request (403), the sync stops making provider requests for the rest of the run instead of sending more, and the run summary says so.
- A Grand Prix status only moves on real information: `completed` when the race classification was fetched, never back from `completed` to `in_progress`, and unchanged when a fetch failed.
- Jolpica requests carry an identifying `User-Agent` built from the site URL.
- Out of scope: repairing rounds 1–21 already set to `in_progress` (a one-off data fix done separately), the safety-car backlog (admin-only by design), and a second provider.

## Capabilities

### New Capabilities

- `race-results-sync`: how the scheduled and manual results sync talks to the race data provider and updates markets and Grand Prix status.

### Modified Capabilities

_None._

## Impact

- `lib/race-sync/results.ts`, `lib/race-sync/store.ts` (`LockedMarket` gains `suggested_result`), `lib/race-sync/types.ts` (summary field, provider refusal error), `lib/race-sync/providers/jolpica.ts`.
- `tests/results-sync.test.ts`, `tests/jolpica-provider.test.ts`.
- No schema change, no new dependency.
