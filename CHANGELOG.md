# Changelog

## Unreleased

- Add a pinned real Codex CLI protocol smoke workflow with a deterministic SSE provider, and a separately authorized manual live-model study. Check the actual workflow runs before asserting compatibility.

## v0.1.0 — 2026-12-16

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
- Published as [v0.1.0](https://github.com/webneco/bifrost-session-guard/releases/tag/v0.1.0) after the main-branch CI passed.
