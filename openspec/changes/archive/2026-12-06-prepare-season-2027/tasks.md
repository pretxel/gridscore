# Tasks

## 1. Season 2027 seed

- [x] 1.1 Create `supabase/seed/season-2027.sql`, modelled on `season-2026.sql`: year/slug/name `2027`, status `upcoming`, providers `{"jolpica": {"season": "2027"}}`, the same eight default scoring rules, and `on conflict do nothing` on both inserts. Verify by running it twice against the local Supabase stack (`supabase db reset` then `psql -f` twice). The second run must succeed, and `select status from seasons where year = 2027` must return `upcoming`, with 8 rules for 2027 and 2026 still `active`.

## 2. Calendar "Run now" follows the managed season

- [x] 2.1 In `app/[locale]/(admin)/admin/operations/actions.ts`, make the `sync_calendar` branch of `runNow` get its season from `getManagedSeason()`. Keep `sync_results` on `getActiveSeason()`, and still fail with "no active season" when results have no active season. Verify with `tsc --noEmit`.
- [x] 2.2 Extend `tests/operations-actions.test.ts`: mock `@/lib/admin/managed-season`. Assert that the calendar sync receives the managed season's year when it differs from the active one, that it receives the active year when they're the same, and that the results sync always receives the active year. Verify with `vitest run tests/operations-actions.test.ts`.

## 3. Operations page shows the import target

- [x] 3.1 In `app/[locale]/(admin)/admin/operations/page.tsx`, show the target season under the calendar sync section, plus a "not the active season" note when `isActive` is false. Add the strings to `messages/en.json` and `messages/es.json` with the year interpolated. Verify that `vitest run tests/i18n.test.ts tests/no-brand-literals.test.ts` passes and that the page shows the note when the season switcher points at an upcoming season.

## 4. Docs

- [x] 4.1 Update `docs/operator-guide.md` §7 Off-season with the four-step rollover (seed `season-2027.sql`, switch the panel, run the calendar sync with "Run now", flip the statuses after the finale). State that "Run now" for the calendar follows the season switcher, while the cron and the results sync don't. Verify that the SQL in the doc matches the seed and the `seasons.status` values.

## 5. Integration check

- [x] 5.1 Run the full checks: `vitest run`, `tsc --noEmit`, and Biome via `node_modules/.bin/biome check .`. All three must pass.
- [x] 5.2 Validate the change: `openspec validate prepare-season-2027 --strict` must pass.

## Workflow follow-up

- Operator steps after deploy (not tracked here; no database writes in this change): run the 2027 seed on production, import the 2027 calendar once Jolpica publishes it, flip the statuses after the 2026 finale.
- Archive the change once implemented and reviewed.
