# Changelog

All notable changes to this fork of [Wormav/herdr-queue](https://github.com/Wormav/herdr-queue)
are recorded here. Each section becomes the notes of its GitHub release.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and versions
follow [Semantic Versioning](https://semver.org/).

## [Unreleased]

### Changed

- README: the Herdr Desktop port is marked as not supported in this fork; it is
  upstream's, in French and untested here. The sending section now uses the English
  labels the app shows, and the shortcut example uses Ctrl+B, then D.

## [0.3.2] - 2026-12-09

### Changed

- After a Herdr restart, your shortcut brings Queue back in the restored pane. Herdr
  restores each Queue pane as a plain shell labelled "Drafts" and does not re-run it.
  Pressing the shortcut beside the agent now starts Queue inside that pane instead of
  opening a second one, so it keeps its place and width and runs the newest installed
  version. See "After a restart or reboot" in the README.

### Fixed

- The 0.3.1 notes said restored Queue panes reconnect by themselves. Herdr does not
  restart them; use the shortcut as above.

### Upgrade notes

- If you added the shell hook (`scripts/restore-hook.zsh`) that was briefly documented
  in the README, remove the lines between its `herdr-queue restore` markers from
  `~/.zshrc`. It was never in a release and is no longer needed.

## [0.3.1] - 2026-12-09

### Fixed

- Queue panes now reconnect by themselves when Herdr restores a workspace after a
  restart or reboot. Herdr restores the pane without saying which agent it belongs
  to, so it used to stop with "Missing destination" until it was closed and reopened.
  It now binds to the agent in its own tab, waiting up to ten seconds for restored
  agents to start. If the tab has more than one free agent, it shows the agent picker.
  **Correction:** Herdr restores Queue panes as a plain shell and does not start Queue in
  them. From 0.3.2, press your shortcut beside the agent to start Queue in the restored
  pane; see "After a restart or reboot" in the README.

### Upgrade notes

- After `herdr plugin update herdr-drafts`, close and reopen every open Queue pane so
  it runs this version; panes restored from an older version do not get the fix.
- Do not delete an older version's folder under
  `~/.config/herdr/plugins/github-installations/` until every Queue pane has been
  reopened. Herdr restores panes from the folder they were opened with, so a pane whose
  folder is gone cannot start after a restart. See "Upgrade" in the README.

## [0.3.0] - 2026-12-09

### Added

- One queue per project folder. Drafts, unfinished text and history belong to the
  folder the agent was started in, not to its terminal or conversation, so they survive
  Herdr restarts and reboots. Every agent started in the same folder shares the list.

### Changed

- On first launch, the separate lists that earlier versions kept for each terminal in
  the same folder are merged into one, oldest drafts first. If more than one had
  unfinished text, the newest stays in the editor and the others become drafts.
- Opening Queue beside one agent no longer flags another agent's in-progress send in
  the same project as needing a delivery check.

### Fixed

- `doctor` printed "oui"/"non" instead of "yes"/"no".

## [0.2.2] - 2026-11-25

### Added

- `scripts/release.sh` to bump the version, run the CI checks, then commit, tag and
  push a release in one step.

### Fixed

- Translated twelve remaining French error messages.
- A timing test that failed intermittently.

## [0.2.1] - 2026-11-25

First release of this fork.

### Changed

- The terminal interface, messages, CLI help and installer are in English instead of
  French.
- The plugin installs from and downloads its binaries from `pbrazier/herdr-queue`.
- The Apple Silicon binary is cross-compiled on the Intel macOS runner, because GitHub's
  macOS arm64 runners are often too busy to start the job.

## [0.2.0]

Upstream release by Wormav that this fork is based on. See
[Wormav/herdr-queue](https://github.com/Wormav/herdr-queue) for its history.

[Unreleased]: https://github.com/pbrazier/herdr-queue/compare/v0.3.2...HEAD
[0.3.2]: https://github.com/pbrazier/herdr-queue/compare/v0.3.1...v0.3.2
[0.3.1]: https://github.com/pbrazier/herdr-queue/compare/v0.3.0...v0.3.1
[0.3.0]: https://github.com/pbrazier/herdr-queue/compare/v0.2.2...v0.3.0
[0.2.2]: https://github.com/pbrazier/herdr-queue/compare/v0.2.1...v0.2.2
[0.2.1]: https://github.com/pbrazier/herdr-queue/compare/v0.2.0...v0.2.1
[0.2.0]: https://github.com/Wormav/herdr-queue/releases/tag/v0.2.0
