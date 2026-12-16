# Maintenance roadmap

The goal is to make session-level loop protection practical for Bifrost operators and other developers building long-running agents.

## Completed release gates and remaining checks

- [x] Run unit, race, scripted gateway, built-in and Docker CI on the candidate commit.
- [x] Verify status API authentication and reset regressions.
- [ ] Collect an independent clean-checkout installation result (see [reproduction guide](reproduce.md)).
- [x] Publish a tagged source release with tested compatibility and known limitations: [v0.1.0](https://github.com/webneco/bifrost-session-guard/releases/tag/v0.1.0), [v0.1.1](https://github.com/webneco/bifrost-session-guard/releases/tag/v0.1.1).

## Next development priorities

- [x] Compare upstream [transports/v2.9.1](https://github.com/maximhq/bifrost/releases/tag/transports/v2.9.1) with the v2.5.0 adapter; [preview passed](https://github.com/webneco/bifrost-session-guard/actions/runs/49743454116) unit/race, dynamic, CLI and static regression checks.
- [ ] Complete final pinned v2.9.1 release CI (including Docker and post-merge CLI) and tag the validated commit. Release status is tracked on the [releases page](https://github.com/webneco/bifrost-session-guard/releases).
- [x] Record actual Codex CLI transport results separately from scripted Responses coverage ([smoke workflow](https://github.com/webneco/bifrost-session-guard/actions/runs/49735924804)).
- [ ] Add separately authorized live OpenAI model observations; do not infer effectiveness from the fixture.
- [ ] Improve uncertainty around in-flight accounting, fingerprints and per-process state; document strict budget limitations.
- [x] Open [upstream discussion](https://github.com/maximhq/bifrost/issues/11365); await response before opening a large integration PR.
- [ ] Invite independent testing and collect anonymized reproductions; fix confirmed issues.

## Maintenance practice

Issue reports, release notes, tests, and incoming pull requests will be reviewed as maintainer capacity allows. We will not infer adoption from the upstream project's popularity. Public adoption claims should link to independently verifiable integrations or relevant feedback, with permission where needed.
