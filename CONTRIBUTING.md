# Contributing to Bifrost Session Guard

Thanks for helping make unattended AI agents more reliable. This repository is an independently maintained Bifrost plugin. Please search existing issues before opening a new one.

## Run the checks

Use Linux (or WSL/Docker on Windows), the Go version in `go.mod`, Node.js 22+, git and a C compiler. From the repository root:

```sh
make test
go vet ./...
node --test test/study-config.test.mjs
make e2e
make demo
STATIC=1 make e2e-builtin
```

The unit, configuration and scripted integration tests do not need model credentials. The integration suite builds the gateway at the version pinned in `BIFROST_VERSION`. Use the [Docker instructions](README.md#run-the-demo) if your platform cannot load Go plugins.

## Changes and review

1. For non-trivial work, describe the problem and agree on the scope in an issue.
2. Fork the repository and create a branch. Keep each pull request focused.
3. Add a regression test for behavior changes, including false positives and unrelated session isolation if relevant.
4. Run the checks above and format Go files with `gofmt`. Document any test you could not run and the gateway version used.
5. Explain changes, limitations and backward compatibility in the pull request. AI-assisted code is welcome when you understand and verify it.

By contributing you agree to license your contributions under Apache-2.0. Report security vulnerabilities privately following [SECURITY.md](SECURITY.md). Never include keys, tokens, private conversations, payment details or production data in an issue or fixture.

## Real-world feedback

If you try the [demo or plugin](README.md), report your environment, gateway version, anonymized scenario, expected and actual behavior, false positives and whether dry run was enabled. Reproducible reports are more useful than stars. Do not share confidential logs. Start in dry run on production-like traffic; actual deployment remains your responsibility.
