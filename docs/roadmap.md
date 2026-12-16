# Maintenance roadmap

The goal is to make session-level loop protection practical for Bifrost operators and other developers building long-running agents.

## Next release candidate

- [x] Run unit, race, scripted gateway, built-in and Docker CI on the candidate commit.
- [x] Verify status API authentication and reset regressions.
- [ ] Validate the documented installation on a clean checkout.
- [x] Publish a tagged source release with tested compatibility and known limitations: [v0.1.0](https://github.com/webneco/bifrost-session-guard/releases/tag/v0.1.0).

## Next development priorities

- [ ] Compare the latest upstream open-source gateway release with the pinned v2.5.0 adapter; update the compatibility target with regression tests.
- [ ] Add real OpenAI model and direct Codex CLI observations separately from scripted Responses coverage.
- [ ] Improve uncertainty around in-flight accounting, fingerprints and per-process state; document strict budget limitations.
- [x] Open [upstream discussion](https://github.com/maximhq/bifrost/issues/11365); await response before opening a large integration PR.
- [ ] Invite independent testing and collect anonymized reproductions; fix confirmed issues.

## Maintenance practice

Issue reports, release notes, tests, and incoming pull requests will be reviewed as maintainer capacity allows. We will not infer adoption from the upstream project's popularity. Public adoption claims should link to independently verifiable integrations or relevant feedback, with permission where needed.
