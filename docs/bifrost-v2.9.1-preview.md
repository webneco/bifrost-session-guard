# Experimental Bifrost v2.9.1 compatibility preview

The historical v0.1.1 compatibility target was **Bifrost v2.5.0**. The upstream transport release [v2.9.1](https://github.com/maximhq/bifrost/releases/tag/transports/v2.9.1) pins Go 1.27.4 and Bifrost core v1.20.0 instead of Go 1.27.3 / core v1.15.1. The published v0.1.1 release remains unchanged.

## Candidate validation

The **Bifrost v2.9.1 compatibility preview** workflow evaluates the newer release in an isolated Actions checkout. It is deliberately separate from the existing stable CI and does not publish images, releases, or dependency changes. It does not consume model API credits.

- Resolve and compile candidate dependencies using the upstream transport's go.mod and replace directives. Keep Go toolchain and module versions aligned.
- Run unit/race tests, the real dynamic gateway with a scripted provider, and the official pinned CLI with a local Responses SSE fixture.
- Run the static built-in integration suite using the proposed v2.9.1 registration patch.
- Retain only dependency lockfiles as temporary CI artifacts for a subsequent reviewed pin change.

The current plugin interfaces inspected in the upstream core tag have the same method signatures for its implemented LLM and HTTP hooks. The registration patch's five text hunks match the tagged source; this is a source-level check only. Compilation and integration are the actual compatibility gates.

## Status

- [x] Identify candidate tag and dependency versions.
- [x] Port built-in registration patch context to tagged sources.
- [x] Candidate dependency build and vet pass.
- [x] Unit/race, dynamic gateway (17/17), real CLI transport (2 mock, 0 real calls) and static integration (17/17) passed in [PR #5 preview](https://github.com/webneco/bifrost-session-guard/actions/runs/49743454116).
- [x] Reviewed and reused the exact generated `BIFROST_VERSION`, `go.mod`, and `go.sum` artifacts for the v0.2.0 source pin.
- [ ] Verify final pinned CI, Docker and post-merge CLI before publishing a tag. See the release page for the resulting status.

Do not claim v2.9.1 support on the basis of a source inspection or a partially successful CI run. The CLI verifies transport and capped-session isolation with explicit session headers, not live model effectiveness. Do not use real credentials or production traffic in this preview. The source registration patch is an independent experimental integration, not an accepted upstream contribution.
