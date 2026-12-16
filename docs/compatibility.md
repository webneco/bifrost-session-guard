# Compatibility and validation

## Evidence, not claims

The existing end-to-end suite drives a real Bifrost gateway pinned in `BIFROST_VERSION` (v2.9.1; historical v0.1.1 used v2.5.0) with a scripted provider. It covers chat completions, streaming, Responses-format function calls and Anthropic Messages-format calls. The added Responses regression exercises blocking the exhausted conversation while a distinct session remains allowed. This is synthetic protocol coverage; it is **not** a certification that a particular Codex CLI version has been tested live.

The recorded real-model experiment in [study](../study/README.md) used two Anthropic models. It includes negative findings from healthy controls. The actual CLI transport result below is separate from that experiment. Live OpenAI model results are still unverified.

## No-key checks

```sh
make test
node --test test/study-config.test.mjs
make e2e
STATIC=1 make e2e-builtin
```

## Automated actual CLI protocol smoke (no API key)

The separate `Codex CLI protocol smoke` workflow installs a pinned official Codex CLI, runs it against the real Bifrost gateway with a local Responses SSE fixture, and checks a successful session, a blocked subsequent request to that session, and successful isolation for a second session. The fixture never invokes an AI provider. This is a **real CLI transport integration test**, not a live-model effectiveness test. Check the specific workflow result and CLI version before describing compatibility.

**Recorded result (16 December 2026).** [PR #3 smoke workflow](https://github.com/webneco/bifrost-session-guard/actions/runs/49735924804) passed on commit `d98a38e7a4e3877f5f226f8513772e0c5e18407a` with official CLI 0.178.0, Bifrost v2.5.0, explicitly supplied session headers and `max_requests: 1`. The fixture received one successful call, no call from the blocked attempt, and one call from a separate session. The final [post-merge CI](https://github.com/webneco/bifrost-session-guard/actions/runs/49736709446) passed unit, gateway and Docker jobs on tagged commit `824448c6184786c96e101f162be6831ba0c39143` ([v0.1.1](https://github.com/webneco/bifrost-session-guard/releases/tag/v0.1.1)). That historical CLI smoke workflow was PR/path-filtered; do not describe the v0.1.1 post-merge run as itself running the CLI test. The v0.2.0 source enables the CLI smoke on matching main-branch pushes as a separate workflow.

**v2.9.1 preview (16 December 2026).** The [isolated compatibility workflow](https://github.com/webneco/bifrost-session-guard/actions/runs/49743454116) on PR #5 (`0e6eb6e`) regenerated candidate lockfiles, passed race tests, 17/17 dynamic and 17/17 static gateway tests, and actual Codex CLI 0.178.0 smoke with the same two-fixture-call isolation result. The candidate dependency artifacts are the basis for this version pin. See the release page and its final CI links for tagged-build validation.

Run it on Linux with the pinned Codex CLI and the prerequisites installed (see [reproduction guide](reproduce.md)):

```sh
make all
bash test/codex-cli-smoke.sh
```

## Optional bounded OpenAI model smoke study

This consumes API credits, so use a restricted key with a provider-side budget and a model available to your account. Never paste the key into a command or commit it. Set `OPENAI_API_KEY` securely in your environment, build the pinned gateway and plugin, then supply an explicit model and a new output directory.

```sh
make all
STUDY_PROVIDER=openai study/run.sh \
  --models openai/YOUR_AVAILABLE_CHAT_MODEL \
  --trials 1 --max-turns 4 --parallel 1 \
  --scenarios missing-file,healthy-fix --harness plain \
  --out /tmp/session-guard-openai-smoke
```

This is at most 16 agent HTTP requests (two scenarios, two modes, one trial, four turns), not counting provider retries. A smoke test confirms transport and response handling; it is not sufficient to measure effectiveness. Use a model supporting chat completions and function calls. If it errors, report the failure rather than interpreting it as a successful stop. Keep reports from different models separate. Use a larger trial only after approving its budget; token counts include the growing conversation.

### GitHub Actions (maintainer-only)

The separate `Authorized OpenAI model study (manual)` workflow is inactive unless manually dispatched from `main` with a model ID and explicit authorization checkbox. Configure a restricted API key as the repository Actions secret `OPENAI_API_KEY` through GitHub settings, never via issue text or chat, and configure budgets in your provider account. This is the same small smoke experiment and retains its Markdown report for seven days; it may incur provider charges. It does not use ChatGPT subscription credentials.

## Direct Codex CLI verification (manual)

1. Record the CLI version (`codex --version`), plugin commit, gateway version and selected model.
2. Configure an isolated CLI profile following the [current Codex configuration reference](https://developers.openai.com/codex/config-reference/) to route Responses API requests through your local Bifrost gateway using an appropriately scoped virtual key. Do not modify your normal login or route sensitive agent traffic into the test.
3. Start with dry run and a disposable repository containing no secrets. Try a healthy file-reading task; record the guard response headers, status dashboard entries and task success.
4. Try a controlled missing-file task with a predefined non-sensitive fixture; test explicit session IDs and streaming where supported. A successful result may be the agent independently stopping; don't force loops in production.
5. Compare guarded and dry-run outcomes, including whether the same session is tracked, false positives, and whether a different healthy session is unaffected. Set hard provider-side budgets as a backstop.
6. Record actual request protocol and any stateful `previous_response_id` or raw-body limitation. The plugin cannot detect a full conversation loop from an ID alone.

Report a new result with this table, leaving untested rows untested:

| CLI version | Gateway | Plugin SHA | Model | Scenario | Dry-run result | Guard result | Evidence |
|---|---|---|---|---|---|---|---|
| 0.178.0 | v2.5.0 | `d98a38e7` (PR #3) | Local Responses SSE fixture | Explicit-ID request cap and isolation | Not part of this smoke | First and separate sessions succeed; reused capped session blocked before fixture | [CI job](https://github.com/webneco/bifrost-session-guard/actions/runs/49735924804) |
| 0.178.0 | v2.9.1 | `0e6eb6e` (PR #5, runner-only candidate pin) | Local Responses SSE fixture | Explicit-ID request cap and isolation | Not part of this smoke | First and separate sessions succeed; reused capped session blocked before fixture | [Preview](https://github.com/webneco/bifrost-session-guard/actions/runs/49743454116) |
| Not run | v2.9.1 target | — | Live OpenAI model | Direct Codex CLI, live workload | — | — | Pending |

Never include model keys, real source code or private prompts in public evidence.
