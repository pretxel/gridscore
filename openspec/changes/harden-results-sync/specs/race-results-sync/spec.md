# Spec Delta

## Purpose

Keeps the results sync scoring the latest weekend reliably within the race data provider's limits, without corrupting Grand Prix status when the provider fails.

## ADDED Requirements

### Requirement: No refetch for suggested first retirements
The results sync SHALL NOT request race results for a locked first-retirement market that already holds a suggestion. Such a market stays pending for the admin.

#### Scenario: Backlog of suggested first retirements
- **WHEN** a run finds 20 locked first-retirement markets that already have suggestions and no other provider-resolvable market for those rounds
- **THEN** the run makes no provider request for those rounds
- **AND** the markets keep their suggestions

### Requirement: Newest round first
The results sync SHALL process Grands Prix from the highest round to the lowest.

#### Scenario: Finale queued with older rounds
- **WHEN** rounds 20 and 23 both have locked markets
- **THEN** round 23 is requested from the provider before round 20

### Requirement: Stop on provider refusal
When the provider refuses a request with 403, the results sync SHALL make no further provider requests in that run, SHALL count the refusal as an error, and SHALL mark the summary as refused by the provider.

#### Scenario: Provider refuses mid-run
- **WHEN** the provider returns 403 for the first round's race results and three more rounds are queued
- **THEN** no request is made for the remaining rounds
- **AND** the run summary records one error and that the provider refused

### Requirement: Grand Prix status follows real data
The results sync SHALL set a Grand Prix to `completed` only when its race classification was fetched, SHALL NOT move a `completed` Grand Prix back to `in_progress`, and SHALL NOT change the status of a Grand Prix whose race fetch failed.

#### Scenario: Fetch fails for a completed round
- **WHEN** the race results request fails for a Grand Prix that is `completed`
- **THEN** its status stays `completed`

#### Scenario: Race not classified yet
- **WHEN** the provider has no classification yet for a `scheduled` Grand Prix with locked markets
- **THEN** the Grand Prix is set to `in_progress`

#### Scenario: Race classified
- **WHEN** the race classification is fetched
- **THEN** the Grand Prix is set to `completed`

### Requirement: Identifying User-Agent
Every request to the race data provider SHALL carry a `User-Agent` that names the site URL.

#### Scenario: Any provider request
- **WHEN** the sync requests data from the provider
- **THEN** the request has a `User-Agent` header containing the site URL
