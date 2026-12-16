# Changelog

## Unreleased

### Added
- Contributor and security guidance, compatibility verification procedure and maintenance roadmap.
- Explicit optional OpenAI model study configuration with separate results and a bounded smoke procedure.
- Regression coverage for Responses-format loop blocking and session isolation, and for unauthorized status/reset requests.
- Offline study-configuration checks in CI.

### Changed
- Status reset requests must use application/json; the dashboard client has been updated.
- Bearer authentication now requires the scheme rather than accepting a raw token.
- Status API request and response deadlines limit stalled connections.
- CI workflow uses read-only repository permissions and cancels superseded runs.

### Known limitations
- Current documented gateway target: Bifrost v2.5.0. Newer releases must be tested.
- Live OpenAI/Codex compatibility and independent adoption remain unverified.
- This entry is a candidate, not a published release. After candidate CI and clean-checkout verification, tag the first version and attach release notes.
