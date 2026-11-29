# Agent guide: quiet-storage

One-switch macOS utility (Swift, SwiftUI) that hides the "Store in iCloud" card in System Settings. Released as 1.0.0; public. Human guide: `README.md`.

> Drafted 29 Nov 2026 from the overnight survey. The commands were not run when this was written: correct anything that is wrong.

## Commands

```sh
swift build
scripts/build-app.sh <version>   # universal .app, path-leak check, ad-hoc signing, zip and SHA-256
```

## What to know

- Releases are uploaded by the owner. The build script fails if the binary contains the home folder path; keep that check.
- No tests and no CI yet.

## Handoff

Rewrite `STATUS.md` before stopping (shape: `kit/repo-kit/templates/STATUS.md`): decisions settled,
verified against not verified, waiting on the owner, next steps in order.

## Shared resources (source of truth: ~/Projects/knowledge)

- Conventions: `shared/dev-conventions.md`. Rules: `shared/agent-rules.md`. Delegation: `shared/tooling.md`.
- Hosts, IPs and ports: `~/Projects/knowledge/inventory/kb host <name>`. Do not hard-code them here.
- Secrets never go in the repo or in a prompt. See `SECRETS.md` at the top of the projects folder.
