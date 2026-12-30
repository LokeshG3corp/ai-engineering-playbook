# Delta for <capability>
<!-- File: openspec/changes/<change-id>/specs/<capability>/spec.md
     Use only the sections you need. Every requirement has an ID [CAP-n], a SHALL statement and at least one scenario.
     Include error, edge and abuse scenarios. Specs describe WHAT, never HOW. -->

## ADDED Requirements

### Requirement: <short name> [CAP-n]
WHEN <trigger>, THE SYSTEM SHALL <response>.

#### Scenario: <happy path>
- **GIVEN** <context>
- **WHEN** <action>
- **THEN** <observable outcome>

#### Scenario: <error / edge case>
- **WHEN** <condition>
- **THEN** <outcome>

#### Scenario: <abuse case> (security)
- **WHEN** <a user acts on a resource they don't own>
- **THEN** the system responds 404 and reveals nothing

## MODIFIED Requirements
<!-- Paste the COMPLETE updated requirement (same header + ID), with ALL its scenarios. Not a diff. -->

### Requirement: <existing name> [CAP-n]
<full updated SHALL statement>

#### Scenario: <…>
- **WHEN** …
- **THEN** …

## REMOVED Requirements

### Requirement: <name> [CAP-n]
**Reason:** <why it's removed>
**Migration:** <what replaces it; the impact on users/data>

## RENAMED Requirements
- FROM: `### Requirement: <old name> [CAP-n]`
- TO: `### Requirement: <new name> [CAP-n]`
