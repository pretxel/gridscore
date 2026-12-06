# season-management Specification

## Purpose

Lets an operator create the next season and load its races ahead of time, while the current season stays live for every visitor until the operator rolls over.

## Requirements

### Requirement: Upcoming season seed
The project SHALL provide a seed that creates the 2027 season with status `upcoming`, slug `2027`, a name that is the bare year `2027`, and a Jolpica provider mapping to season `2027`. It SHALL also create the default scoring rules for 2027, with the same values as the 2026 defaults.

#### Scenario: Seeding a database that has no 2027 season
- **WHEN** an operator runs the 2027 seed on a database with no 2027 season
- **THEN** a 2027 season exists with status `upcoming`
- **AND** 2027 has one scoring rule for each default market and rule key, with the same points as the 2026 defaults
- **AND** the active season is unchanged

#### Scenario: Seeding again after admin edits
- **WHEN** an operator has changed a 2027 scoring rule or the 2027 season status and runs the 2027 seed again
- **THEN** the seed finishes without error
- **AND** the season row and the edited rule keep their current values

### Requirement: Calendar import targets the managed season
Calendar sync "Run now" in the admin panel SHALL import teams, drivers and Grands Prix into the season the admin panel is pointed at. When no other season has been picked, that is the active season.

#### Scenario: Importing an upcoming season's calendar
- **WHEN** the admin panel is pointed at the upcoming 2027 season while 2026 is active, and an admin runs the calendar sync with "Run now"
- **THEN** 2027 teams, drivers and Grands Prix are imported into the 2027 season
- **AND** the 2026 season's data is not changed
- **AND** 2026 stays the active season for visitors

#### Scenario: No season picked
- **WHEN** the admin panel is not pointed at any other season and an admin runs the calendar sync with "Run now"
- **THEN** the calendar is imported into the active season, as before this change

#### Scenario: Provider has no calendar yet
- **WHEN** an admin runs the calendar sync for a season the race data provider hasn't published yet
- **THEN** the run is recorded with its outcome in the operations log
- **AND** no Grand Prix of any other season is changed

### Requirement: Scheduled and results jobs stay on the active season
The daily calendar cron, the results sync (both the cron and "Run now"), and reminders SHALL only work on the active season, whichever season the admin panel is pointed at.

#### Scenario: Results run while the panel points at an upcoming season
- **WHEN** the admin panel is pointed at 2027 while 2026 is active, and an admin runs the results sync with "Run now"
- **THEN** results are synced for the 2026 season

#### Scenario: Daily calendar cron
- **WHEN** the daily calendar cron runs while an admin has the panel pointed at 2027
- **THEN** it imports the calendar for the active season only

### Requirement: Operations page shows the calendar import target
Admin → Operations SHALL show which season the calendar sync "Run now" will import into, and SHALL make it clear when that season is not the active one.

#### Scenario: Panel pointed at an upcoming season
- **WHEN** an admin opens Operations while the panel is pointed at the upcoming 2027 season
- **THEN** the calendar sync section names 2027 as its target and says that 2027 is not the active season
