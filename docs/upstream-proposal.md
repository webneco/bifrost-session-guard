# Draft for upstream maintainer discussion

**Status: proposed, not endorsed or merged upstream.** Before posting, search current upstream issues and verify that the latest gateway has not introduced an equivalent feature. The plugin targets v2.5.0; adaptation to current upstream may be needed.

## Title

Proposal: optional session-level runaway-agent protection

## Problem

A coding or autonomous agent can repeat unsuccessful tool calls or receive repeated follow-up prompts from a controller. Shared virtual-key limits protect the total budget but can also stop unrelated tasks. Session-level controls complement that governance, particularly for long-running coding agents.

## Proposed approach

I maintain an independent Apache-2.0 prototype at https://github.com/webneco/bifrost-session-guard. It uses Bifrost's public hooks to inspect full conversation history for repeated tool calls and lack of progress, nudge before blocking, cap individual sessions, and report decisions. Dry run allows operators to measure false positives. It needs no additional inference call.

The pinned v2.5.0 prototype includes scripted gateway tests and a built-in registration patch. Its [recorded synthetic-tool study](../study/README.md) found 16/18 persistent stuck sessions blocked, and about 48% fewer tokens per session in that setting; this is not a production adoption claim. There was also a healthy-control completion regression and the report documents it. Newer gateway versions and multi-replica counters need further work.

## Questions before an upstream contribution

- Is session-level protection already covered by current session governance or planned changes?
- Would a built-in plugin or a separately maintained plugin be preferable?
- Where should the session identity, cache-hit accounting, replica state and observability surface live?
- What current integration test harness and schema conventions should a small initial PR follow?

If the approach is useful, I can adapt the smallest useful portion to the current branch and submit it with targeted tests. No request for endorsement or a merge before review.
