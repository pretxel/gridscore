-- ===========================================================================
-- Season 2027 (upcoming) + default scoring rules
-- ---------------------------------------------------------------------------
-- Idempotent. Seeds next season as `upcoming` so its calendar can be imported
-- from Admin → Operations (with the season switcher on 2027) while 2026 stays
-- active. Neither insert overwrites an existing row, so admin edits — status
-- included — survive a re-run. Flip statuses by hand after the 2026 finale;
-- see docs/operator-guide.md §7.
-- ===========================================================================

-- `name` is rendered inside translated sentences ("Points per market in
-- {season}"), so it stays a bare year.
insert into public.seasons (year, slug, name, status, providers)
values (2027, '2027', '2027', 'upcoming', '{"jolpica": {"season": "2027"}}'::jsonb)
on conflict (year) do nothing;

-- Same defaults as 2026, written out rather than copied from the active season
-- so mid-season tuning in 2026 does not leak into 2027.
insert into public.scoring_rules (season_id, market_type, rule_key, points)
select s.id, r.market_type, r.rule_key, r.points
from public.seasons s
cross join (
  values
    ('podium', 'exact_position', 10),
    ('podium', 'in_podium', 4),
    ('podium', 'all_exact_bonus', 25),
    ('pole', 'exact', 8),
    ('fastest_lap', 'exact', 6),
    ('first_retirement', 'exact', 6),
    ('safety_car', 'exact', 3),
    ('sprint_winner', 'exact', 6)
) as r(market_type, rule_key, points)
where s.year = 2027
on conflict (season_id, market_type, rule_key) do nothing;
