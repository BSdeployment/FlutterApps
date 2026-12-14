# Repository instructions
Read README.md, docs/REQUIREMENTS.md and docs/DECISIONS.md first. Read the relevant architecture and engine documents before changing code.
- This repository initially contains specifications only. Do not scaffold or implement until explicitly authorized by the owner.
- Preserve local-only operation: no telemetry, analytics SDKs, advertising SDKs, remote APIs, accounts, cloud sync, or third-party user-data transfer. Do not add network permissions or dependencies that transmit data without explicit approval. Never upload real user data, backups, sounds or secrets to AI tools or Git.
- Use Flutter/Dart as proposed; verify dependencies and platform feasibility before adoption. Domain logic must be pure Dart and independent of Flutter, Riverpod, Drift and OS APIs.
- Keep one active execution session, allow parallel activities, and block new starts while decisions are pending. Never infer completion from timer expiry. Preserve original plan snapshots and independent repeated executions.
- Keep UI modern, accessible, responsive, Hebrew/English RTL/LTR, light/dark/system; advanced controls progressively disclosed. Do not add deferred features.
- Work in small reviewable increments. Before changes state scope, requirement IDs, affected modules, tests and unresolved assumptions. Ask for approval on material product changes; record decisions in docs/DECISIONS.md.
- Inject clocks and platform ports; test deterministic time, persistence, recovery, concurrency, migrations and platform behavior. Do not claim tests passed unless actually run. Report commands, results, limitations and remaining risks.
- Do not edit generated files manually; keep dependencies minimal, review licenses, never commit signing keys. Update docs and tests with behavior changes.
- User-facing strings must be localized; no hardcoded language direction. Do not introduce future task/goal/habit schemas or speculative abstractions.
