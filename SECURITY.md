# Security policy

## Supported versions

Before the first stable release, fixes target the current main branch and the Bifrost gateway version pinned in `BIFROST_VERSION`. Builds against other versions are unverified unless explicitly documented.

## Reporting a vulnerability

Use [GitHub private vulnerability reporting](https://github.com/webneco/bifrost-session-guard/security/advisories/new) if it is enabled. If it is unavailable, contact the maintainer privately through the [project owner's GitHub profile](https://github.com/webneco) to arrange a confidential channel; do not publish an exploitable issue.

Include the affected commit/version, configuration with secrets removed, reproduction in a system you own or are authorized to test, impact and a possible fix. Do not test third-party gateways without permission. We will review reproducible reports as capacity permits; there is no promised response-time SLA or bounty.

## Deployment boundaries

- Use a unique status bearer token for any non-loopback binding. For remote access, use an authenticated TLS reverse proxy and restrict network access. The demo uses loopback host port bindings; do not expose its default unauthenticated status API publicly.
- The status API contains session identifiers, usage, recent decisions, and a reset operation. Treat it as an operator-only interface. It does not need provider API keys.
- Provider keys belong in environment variables or a secret manager, never committed configuration or logs.
- Start with dry run. False positives are possible, including unrelated requests with identical fingerprints. Use explicit session IDs and governance limits.
- Per-process counters are advisory, may reset on restart or eviction, and may exceed a configured cap by an in-flight request. Continue using provider-side budgets and upstream governance. This plugin is not a security boundary, authorization mechanism or strict monetary cap.
- The gateway sees model conversations. Review gateway logging, retention and data access before adopting it.

## Scope

Only this independent plugin is covered here. Report vulnerabilities in upstream Bifrost or dependencies to their respective maintainers.
