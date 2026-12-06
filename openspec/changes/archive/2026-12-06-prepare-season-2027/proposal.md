# Proposal

## Why

The 2026 season ends in December 2026, and the app has no way to load the 2027 races ahead of time. The calendar sync only imports races for the season marked `active`. That leaves two bad choices: make 2027 active early and drop 2026 for every visitor, or wait until after the finale and run with an empty calendar. The admin panel can already be pointed at an `upcoming` season, but the calendar sync's "Run now" ignores that choice.

## What Changes

- Add a seed for the 2027 season. It creates the season as `upcoming`, with a locale-neutral name, the Jolpica provider mapping, and the same default scoring rules as 2026. Like the 2026 seed, it can be run again safely, and edits made in the admin panel survive a re-run.
- Calendar sync "Run now" on Admin → Operations imports into the season the admin panel is pointed at (the managed season). Today it always uses the active season. When no other season has been picked, the managed season is the active one, so nothing changes until an operator switches season.
- The Operations page shows which season the calendar sync "Run now" will import into, so an operator can't import into the wrong year by accident.
- The daily calendar cron, the results sync (cron and "Run now"), and reminders keep using only the active season.
- The operator guide's off-season section explains the rollover: seed 2027, point the panel at it, import the calendar, then after the 2026 finale set 2026 to `finished` and 2027 to `active`.
- Out of scope: writing to any database, and entering the 2027 races by hand. The races come from Jolpica once it publishes the 2027 calendar.

## Capabilities

### New Capabilities

- `season-management`: how seasons are seeded and rolled over: an upcoming season can be created with default scoring rules, and its calendar can be imported while a different season stays active.

### Modified Capabilities

_None._ No existing spec covers seasons or race sync.

## Impact

- `supabase/seed/season-2027.sql` (new).
- `app/[locale]/(admin)/admin/operations/actions.ts`: the calendar branch of `runNow` resolves the season through `getManagedSeason()`.
- `app/[locale]/(admin)/admin/operations/page.tsx` plus `messages/*`: shows which season the calendar sync targets.
- `tests/operations-actions.test.ts`: covers the active and upcoming cases.
- `docs/operator-guide.md`: rollover steps.
- No schema migration, no new dependency, no change to cron routes or `active_season_id()`.
