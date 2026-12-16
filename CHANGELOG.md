# Changelog

## v0.2.0

- Move the source compatibility pin from Bifrost v2.5.0 to v2.9.1, using Go 1.27.4 and core v1.20.0, with the exact dependency files from the successful [candidate preview](https://github.com/webneco/bifrost-session-guard/actions/runs/49743454116).
- Carry the v2.9.1 built-in registration patch; preview passed 17/17 dynamic and 17/17 static gateway tests, unit/race checks and real Codex CLI 0.178.0 fixture transport (2 mock model calls, 0 live model calls).
- Align the Docker build and CI toolchain, and run the no-key CLI smoke on relevant main pushes as well as pull requests.
- Make release evidence and no-key reproduction steps easier to find. Final published release status and validated commit are recorded on the [releases page](https://github.com/webneco/bifrost-session-guard/releases).
- Live OpenAI model effectiveness, deployment beyond the tested configurations and independent adoption remain unverified.

## v0.1.1 — 2026-12-16

- Added a pinned real Codex CLI protocol smoke workflow with a deterministic SSE provider and a separately authorized manual live-model study.
- [CLI smoke](https://github.com/webneco/bifrost-session-guard/actions/runs/49735924804) passed with CLI 0.178.0 and Bifrost v2.5.0: one session capped and blocked, one separate session unaffected, two fixture calls and zero live model calls.
- All three [post-merge CI jobs](https://github.com/webneco/bifrost-session-guard/actions/runs/49736709446) passed at `824448c`. Published [v0.1.1](https://github.com/webneco/bifrost-session-guard/releases/tag/v0.1.1).
- Live OpenAI model effectiveness, newer Bifrost versions and independent adoption remain unverified.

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
