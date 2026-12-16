# Reproduce a pinned version without model credentials

This guide is for external testers, not a claim of external adoption. Use an isolated machine or disposable checkout. The gateway and plugin run locally and forward model traffic only to a scripted fixture. The build downloads dependencies; the demo may also fetch model catalog prices. Do not put real keys or source code into the test environment.

## 1. Pin the release

Choose a published source tag on the [releases page](https://github.com/webneco/bifrost-session-guard/releases). For v0.2.0 (Bifrost v2.9.1):

```sh
git clone --depth 1 --branch v0.2.0 https://github.com/webneco/bifrost-session-guard.git
cd bifrost-session-guard
git rev-parse HEAD
cat BIFROST_VERSION
```

Expected SHA: `4615fa02abc1077d65d0837b00ff3b6d550f1d01`; gateway: `v2.9.1`. For the older v0.1.1 release instead:

```sh
git clone --depth 1 --branch v0.1.1 https://github.com/webneco/bifrost-session-guard.git
cd bifrost-session-guard
git rev-parse HEAD
cat BIFROST_VERSION
```

Expected SHA: `824448c6184786c96e101f162be6831ba0c39143`; gateway: `v2.5.0`. Start from a clean checkout and record your OS and CPU architecture. Do not use a newer gateway binary with this plugin without rebuilding its matching dependencies.

## 2. Run the self-contained demonstration

With Docker installed and running, build from the selected clean checkout. Use the same local image tag for all run commands so that a previously cached release image cannot be selected by version name:

```sh
docker build -t bifrost-session-guard:local-test .
docker run --rm bifrost-session-guard:local-test e2e
docker run --rm bifrost-session-guard:local-test demo-once
```

The scripted test exercises the actual gateway with a local model fixture; no API credentials are passed. If the demo retrieves catalog prices, its unguarded session should exhaust the simulated shared budget and prevent a healthy session from completing. In the guarded run the looping session should be stopped and the separate healthy session should complete. If catalog prices are unavailable, the spend-based comparison may be inconclusive; report that rather than claiming a saving. The displayed dollars are simulated/catalog-price estimates, not charges or guaranteed savings.

To inspect the local dashboard, run the demo with loopback-only published ports:

```sh
docker run --rm -it -p 127.0.0.1:8080:8080 -p 127.0.0.1:9797:9797 bifrost-session-guard:local-test
```

Open http://127.0.0.1:9797, inspect the blocked and healthy sessions, then press Ctrl+C to stop. Never expose demo endpoints to the Internet.

## 3. Optional: actual Codex CLI protocol smoke

On Linux, use the Go toolchain pinned in `go.mod` (1.27.4 for v2.9.1, 1.27.3 for v2.5.0), Node.js 22, git, a C compiler, make, curl, jq, GNU timeout, and the official Codex CLI 0.178.0. Install the CLI in an isolated environment (the checked-in workflow pins it to `@openai/codex@0.178.0`). The script creates a temporary empty HOME/CODEX_HOME, uses a disposable project and explicit session IDs, and routes Responses requests to the local gateway. It does not require a Codex login or OpenAI API key.

```sh
codex --version
make all
bash test/codex-cli-smoke.sh
```

Expected output: `PASS: real Codex CLI, pinned Bifrost, Responses SSE fixture; one session blocked, separate session allowed; 2 mock model calls, 0 real model calls`.

The first and third CLI invocations succeed. The middle invocation must exit unsuccessfully without reaching the fixture because it reuses a capped session. It is a request-cap/isolation transport smoke, not a real-model loop-detection experiment. See the [v2.9.1 preview](https://github.com/webneco/bifrost-session-guard/actions/runs/49743454116) and the earlier [v0.1.1 CLI smoke](https://github.com/webneco/bifrost-session-guard/actions/runs/49735924804) for maintainer-run evidence; verify final release-specific runs on the selected release page.

## 4. Report your result

Use [issue #2](https://github.com/webneco/bifrost-session-guard/issues/2) with:

- OS/architecture, Docker or Go/Node versions, plugin SHA and gateway version.
- E2E, demo and/or CLI smoke commands run; exit status and expected versus observed results.
- Whether the capped or looping session was blocked, whether a separate session completed, and any installation error or false positive.
- Redacted output or screenshots if useful. Do not post credentials, confidential prompts, private traces or vulnerabilities (see [security policy](../SECURITY.md)).

A failed reproduction is as valuable as a successful one. No paid-model run, star or endorsement is required.

## Suggested 90-second technical walkthrough

Record only actual local results; do not simulate a successful terminal run in an editor.

| Seconds | Screen | Narration |
| --- | --- | --- |
| 0–12 | Repository and selected tag | A looping agent can drain a shared gateway budget and disrupt unrelated work. |
| 12–35 | No-key Docker demo, unguarded output | With the guard off, the scripted stuck session consumes the simulated budget. |
| 35–58 | Guarded output and local dashboard | With the guard on, the affected session is stopped while a separate session stays healthy. |
| 58–78 | Actual Codex CLI smoke result and linked workflow | The real CLI also passed a request-cap and session-isolation check via a local SSE fixture. |
| 78–90 | Release and feedback issue | Try this pinned release and report reproducible feedback. It is experimental, not production certification. |

If the live demonstration differs from the published output, show and document the difference. Use the recorded CI log only if clearly labelled as a previous CI run.
