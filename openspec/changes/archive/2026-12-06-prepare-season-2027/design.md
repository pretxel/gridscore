# Design

## Context

- `seasons.status` is one of `upcoming | active | finished | manage`. `active_season_id()` and `getActiveSeason()` pick the newest season with status `active`. Everything a visitor sees is scoped through those two.
- `lib/admin/managed-season.ts` → `getManagedSeason()` reads the `gs_admin_managed_season` cookie set by the season switcher on Admin → Grands Prix. The Drivers, Grands Prix, Leagues, Scoring and dashboard admin pages already use it. Fallback order: the season in the cookie, then the active season, then the newest season.
- `runNow` in `app/[locale]/(admin)/admin/operations/actions.ts` resolves `getActiveSeason()` for both race-data kinds.
- `runCalendarSync({ seasonYear })` only upserts: it never deletes rows, and it does nothing harmful when the provider returns an empty calendar.
- `supabase/seed/season-2026.sql` is the pattern to follow: `on conflict do nothing` on both the season row and the rules.

## Goals / Non-Goals

**Goals:**
- Load 2027 data ahead of time without changing what visitors see.
- Keep the code change inside the admin "Run now" path.

**Non-Goals:**
- A generic "create season" form in the admin panel. A seed file per year matches how 2026 was set up.
- Automatic rollover from 2026 to 2027 when the finale finishes. Flipping `status` stays an operator step.
- Making the results sync follow the managed season.

## Decisions

1. **Use a static seed per year, not a templated script.** `season-2027.sql` copies `season-2026.sql` with the year changed and `status = 'upcoming'`. A generic "next season" script would need to know which year comes next and might copy scoring rules an admin edited during 2026. Each year's defaults should be decided on purpose. Alternative considered: copy the scoring rules from the active season with SQL. Rejected, because it would carry over mid-season tuning without anyone noticing.

2. **Only the calendar sync follows the managed season.** A calendar import only adds or updates teams, drivers and Grands Prix, so importing into the wrong season is easy to see and fix. The results sync scores picks and changes the leaderboard, so it stays tied to the active season. Alternative considered: make both kinds follow the managed season, which would allow fixing a finished season's results. Rejected as out of scope, and riskier.

3. **Resolve the season inside `runNow`, from the cookie.** Call `getManagedSeason()` in the `sync_calendar` branch and pass `season.year`. The form doesn't carry the season, so an old browser tab can't send a different year than the one the page shows. The page and the action read the same cookie.

4. **Show the target on the Operations page.** The page calls `getManagedSeason()` and shows the season's year next to the calendar sync section. When `isActive` is false, it adds a note that the season is not active. The text goes in `messages/en.json` and `messages/es.json`, and the year is interpolated so the strings stay locale-neutral.

5. **The cron routes don't change.** They have no admin cookie, and the daily job should never import into anything but the active season.

## Risks / Trade-offs

- [An operator forgets the panel is pointed at 2027 and imports there when they meant to refresh 2026.] → The Operations page shows the target season and flags a non-active one (decision 4). The import is harmless either way: it only upserts.
- [Jolpica hasn't published the 2027 calendar yet.] → The run records zero Grands Prix and changes nothing. Run it again later.
- [2027 driver and team provider keys clash with 2026 rows.] → Teams and drivers are scoped by season (`upsertTeams(season.id, …)`), so the 2026 rows are untouched.
- [Seed run against a database where a 2027 row already exists with a different status.] → `on conflict (year) do nothing` keeps the existing row. This is intended.

## Migration Plan

1. Deploy the code.
2. Run `supabase/seed/season-2027.sql` in the SQL editor (operator step; this change doesn't write to any database).
3. On Admin → Grands Prix, switch to 2027. On Operations, run the calendar sync with "Run now". Check the Grands Prix list.
4. After the 2026 finale is scored: `update seasons set status = 'finished' where year = 2026; update seasons set status = 'active' where year = 2027;`. The daily cron then takes over.

Rollback: revert the commit. A seeded 2027 row with status `upcoming` is invisible to visitors and can stay.
