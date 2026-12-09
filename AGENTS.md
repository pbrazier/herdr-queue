# Agent guide: Herdr Queue (pbrazier fork)

Instructions for AI coding agents working in this repository.

## What this repository is

A fork of [Wormav/herdr-queue](https://github.com/Wormav/herdr-queue), a Herdr plugin
for drafting, queueing and sending prompts to AI coding agents. The `upstream` remote
points at Wormav; `origin` is `pbrazier/herdr-queue`. The fork exists to:

1. Provide the interface in **UK English** (upstream is French).
2. Add features suited to the maintainer's workflow that may help others, such as one
   queue per project folder.

The plugin ID is `herdr-drafts`. The native app is Rust (ratatui + rusqlite) under
`native/`; Herdr Desktop files are under `desktop/`.

## Language

- Everything user-facing (interface text, errors, CLI help, installer output, docs,
  changelog) is written in **UK English**: colour, behaviour, organise, cancelled.
- Code identifiers, and names from libraries or Herdr's API, keep their own spelling
  (`Color::Cyan`, `agent.prompt`).
- Some upstream docs, such as `docs/TESTING.md`, are still in French. Do not add new
  French text.

## Checks

Run these before committing; CI runs the same ones:

```sh
cargo fmt --check
cargo clippy --locked --all-targets -- -D warnings
cargo test --locked
```

Add or update tests with every behaviour change. Storage changes need a migration
(`PRAGMA user_version` in `native/src/store.rs`) and a test that opens a database in
the old format, because users upgrade with existing drafts.

## Release notes are required

Every release must have release notes in [CHANGELOG.md](CHANGELOG.md):

- When you make a user-visible change, add a line for it under `## [Unreleased]`, in
  the matching `### Added`, `### Changed`, `### Fixed` or `### Removed` group. Write
  for users: what changed and why it matters to them, not how the code works.
- Do not edit the sections of versions that are already released.
- Do not write a version heading by hand. `scripts/release.sh` turns `## [Unreleased]`
  into `## [X.Y.Z] - <date>`, starts a new empty section and updates the links.
- The release script refuses to run while `## [Unreleased]` is empty, and the release
  workflow fails if the tag's version has no notes. The workflow publishes that section
  as the GitHub release notes.

## Releasing

Only release when the maintainer asks. From an up-to-date `main` with a clean tree:

```sh
scripts/release.sh X.Y.Z --dry-run   # check everything, change nothing
scripts/release.sh X.Y.Z             # commit, tag vX.Y.Z and push main with the tag
```

Use semantic versions: a patch for fixes, a minor version for new features or storage
migrations. Pushing the tag builds every platform and publishes the release; then
install it with `herdr plugin update herdr-drafts`. Running Queue panes keep the old
version until they are closed and reopened.

After an upgrade, **never delete an old version's install folder** (under
`~/.config/herdr/plugins/github-installations/herdr-drafts-*/`) while any Queue pane
still runs from it: Herdr restores Queue panes after a restart from the folder they were
opened with, so the pane would fail to start. First have every Queue pane closed and
reopened, then confirm with `lsof` that no `herdr-queue tui` process has an old folder as
its working directory. Say this in the upgrade instructions you give the maintainer.

## Restored panes

Herdr re-runs only agents when it restores a session. Other panes, Queue included, come
back as a plain shell in their saved folder. Queue relies on `scripts/restore-hook.zsh`
in the user's shell config to start again, then rebinds itself to the agent in its tab
(`restored_target` in `native/src/entry.rs`). Test restore behaviour in a real Herdr
restart before describing it in docs or release notes.

## Contributing upstream

Keep changes that would suit every user separable from fork-only ones (English text,
the `pbrazier` URLs), so they can be offered to Wormav as pull requests.
