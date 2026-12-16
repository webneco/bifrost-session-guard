# Compatibility and validation

## Evidence, not claims

The existing end-to-end suite drives a real Bifrost gateway pinned to v2.5.0 with a scripted provider. It covers chat completions, streaming, Responses-format function calls and Anthropics Messages-format calls. The added Responses regression exercises blocking the exhausted conversation while a distinct session remains allowed. This is synthetic protocol coverage; it is **not** a certification that a particular Codex CLI version has been tested live.

The recorded real-model experiment in [study](../study/README.md) used two Anthropic models. It includes negative findings from healthy controls. OpenAI live model results and direct Codex CLI tests must be recorded separately when performed.

## No-key checks

```sh
make test
node --test test/study-config.test.mjs
make e2e
STATIC=1 make e2e-builtin
```

## Automated actual CLI protocol smoke (no API key)

The separate `Codex CLI protocol smoke` workflow installs a pinned official Codex CLI, runs it against the real Bifrost gateway with a local Responses SSE fixture, and checks a successful session, a blocked subsequent request to that session, and successful isolation for a second session. The fixture never invokes an AI provider. This is a **real CLI transport integration test**, not a live-model effectiveness test. Check the specific workflow result and CLI version before describing compatibility.

Run it on a Linux system with Codex CLI and the prerequisites installed:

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
| Not run | v2.5.0 target | — | — | Direct Codex CLI | — | — | Pending |

Never include model keys, real source code or private prompts in public evidence.
