# Herdr Queue

## About this fork

This repository is a fork of [Wormav/herdr-queue](https://github.com/Wormav/herdr-queue),
the original Herdr Queue by Wormav. Full credit for the design and most of the code goes
to the upstream project.

The fork exists for two reasons:

1. **UK English.** Upstream's interface is in French. Here the terminal interface,
   messages, CLI help and installer are in UK English.
2. **Workflow features.** It adds features suited to the maintainer's way of working
   that may be useful to others, such as [one queue per project](#one-queue-per-project)
   that survives restarts and reboots.

Releases, with notes for each version, are published from this repository; see
[CHANGELOG.md](CHANGELOG.md) and [Releases](https://github.com/pbrazier/herdr-queue/releases).
Changes that would suit everyone may be offered upstream. The screenshot below still
shows the original French interface.

For **Herdr Desktop**, see the [Desktop installation and controls](desktop/README.md).

Draft, queue, and send prompts to your AI coding agents from a dedicated terminal panel.

Write your next prompts while your agent is working. Keep them in a list, edit or reorder
them, then send the one you want. Open Queue beside an agent in [Herdr](https://herdr.dev),
or launch it in another terminal and choose an agent from a searchable list.

![Herdr Queue beside Codex, showing queued prompts and the terminal's native colours](docs/images/herdr-queue.png)

## Install in Herdr

You need **Herdr 0.9.3+**, on **macOS or Linux** (Apple Silicon, Intel, or Linux ARM64).
Queue is a native Rust executable. **Python, uv, and a Rust installation are not required.**

```sh
herdr plugin install pbrazier/herdr-queue
```

Herdr downloads the repository, then the installer downloads the matching native executable
and verifies its SHA-256 checksum. The installer uses `curl`, `tar`, and `shasum` or
`sha256sum`. Linux binaries require glibc 2.35 or newer (Ubuntu 22.04 or equivalent).

The internal plugin ID is **`herdr-drafts`**; use that ID in Herdr commands and keybindings.
Upgrading from the Python version keeps your existing drafts, unfinished text, and history.
Close the old Queue window before opening the new version.

### Upgrade

```sh
herdr plugin update herdr-drafts
```

Herdr installs each version in its own folder, and Queue panes that are already open keep
running the old version. To finish an upgrade, **close every open Queue pane and reopen it**
with your shortcut. Then check that nothing still runs from an old version:

```sh
pgrep -fl "herdr-queue tui" | while read -r pid _; do lsof -a -p "$pid" -d cwd -Fn | grep '^n'; done
```

Every path listed should be the folder `herdr plugin list` installed most recently.

> **Keep old version folders until their panes are reopened.** Herdr restores a Queue
> pane after a restart from the folder of the version it was opened with. If you delete
> an old folder under `~/.config/herdr/plugins/github-installations/` while a pane, or
> Herdr's saved session, still uses it, that pane cannot start after the next restart.
> The restore hook cannot start it either. Close it and reopen it with your shortcut to
recover. Delete old folders only after
> every Queue pane has been reopened on the new version.

### Open it beside an agent

Add a shortcut to `~/.config/herdr/config.toml`. This example uses **Cmd+I** on macOS;
choose a key your terminal and Herdr do not already use.

```toml
[[keys.command]]
key = "cmd+i"
type = "plugin_action"
command = "herdr-drafts.open"
description = "Open Herdr Queue"
```

For a prefix shortcut instead, set `key = "prefix+d"`. With Herdr's default prefix,
press **Ctrl+B**, then **D**. Use a prefix shortcut in macOS Terminal.app, which keeps Cmd
shortcuts for itself. Plain `prefix+d` is free in Herdr's default keymap; note that
`prefix+shift+d` closes the current workspace.

Validate and reload the configuration:

```sh
herdr config check
herdr server reload-config
```

Select your **agent's terminal** in Herdr, then press the shortcut. Queue opens to its
right, bound to that conversation. Selecting another terminal does not change the recipient.
Installing the plugin does not add this shortcut automatically.

If you already linked a local checkout, keep using it or run `herdr plugin unlink herdr-drafts`
before switching to the GitHub installation. Herdr will not install over a local link.

### Restore after a restart

Herdr brings back your agents when it restarts or the Mac reboots, but it does **not**
re-run Queue: a Queue pane comes back as a plain shell prompt in the plugin folder, such
as `you@mac checkout %`. Add a small hook to your shell so such a pane starts Queue again.

For **zsh** (the macOS default), append the hook to `~/.zshrc`:

```sh
curl -fsSL https://raw.githubusercontent.com/pbrazier/herdr-queue/main/scripts/restore-hook.zsh >> ~/.zshrc
```

or copy [`scripts/restore-hook.zsh`](scripts/restore-hook.zsh) in by hand. It needs `jq`,
which macOS includes. The hook only acts on an interactive Herdr shell that starts inside
a Queue plugin folder:

- If the pane is labelled **Drafts**, it is a restored Queue pane, and the hook starts
  Queue in it.
- Otherwise it is a new tab or pane opened while Queue had focus. Herdr's default
  `new_cwd = "follow"` opens it in the focused pane's folder, which is the plugin folder.
  The hook moves it to the project folder of an agent in the same tab, or else in the
  same workspace, falling back to your home folder.

Remove the lines between the `herdr-queue restore` markers to undo it. For bash, put the
same block in `~/.bashrc`, replacing `-o interactive` with `$- == *i*`.

When Queue starts this way it reconnects to the agent in its own tab, waiting up to ten
seconds for restored agents to start. If the tab has more than one agent without a Queue,
it shows the agent picker instead. To check the hook without restarting, run `exec zsh -i`
at the prompt of a restored Queue pane.

Without the hook, close the restored pane and reopen Queue with your shortcut.

## Use it from another terminal

```sh
git clone https://github.com/pbrazier/herdr-queue.git
cd herdr-queue
./run.sh
```

The launcher downloads and verifies the native executable on the first run. Herdr must be
running, and its CLI must be available in your `PATH`. A standalone executable is also
available in [Releases](https://github.com/pbrazier/herdr-queue/releases).

Search for an agent by project, name, or type, then select it with a click or **Enter**.
Its queue opens in the terminal where you launched the app. Use **Agents** or **Cmd+O**
to switch agents; each project folder keeps its own drafts and unfinished text.
The picker refreshes every five seconds.

To select a particular local session or socket:

```sh
./run.sh --session default
./run.sh --socket /path/to/herdr.sock
```

Only one Queue window can own a given agent terminal at a time. Close its existing
Queue window before opening it elsewhere. The standalone app and Herdr panel share storage.

Try the interface without connecting to an agent:

```sh
./run.sh demo
```

The demo uses temporary drafts and simulates every send.

## Resource use

On macOS Apple Silicon, the native release used **4.64 MiB peak resident memory** in the
two-message demo, compared with **49.69 MiB** for the previous Python version in the same
scenario. The executable is **1.82 MiB**. These are local measurements, not a memory limit;
large queues and longer sessions can use more. See the [benchmark method](docs/PERFORMANCE.md).

## Work with your queue

1. Write a prompt. **Enter** adds it to the list; **Shift+Enter** inserts a new line.
2. Prepare more prompts while your agent works. Edit, delete, or reorder them with the
   controls on each card.
3. Click **Send** on a particular prompt, or press **Cmd+Y** to send the first one.
4. Open **History** to see transmitted messages and **Reuse** their text.

The interface follows your terminal's background, text colours, and ANSI palette.

### Keyboard shortcuts

| Action | macOS | Other keys |
| --- | --- | --- |
| Add a draft / save an edit | Enter or **Cmd+U** | Enter, Ctrl+S, or F2 |
| Insert a new line | Shift+Enter | Shift+Enter or Ctrl+J |
| Send the first queued prompt | **Cmd+Y** | Ctrl+T or F8 |
| Start a new draft | Cmd+P | Ctrl+N or F4 |
| Choose another agent (standalone) | Cmd+O | Ctrl+G or F3 |
| Refresh | Cmd+R | Ctrl+R or F5 |
| Close and keep drafts | Cmd+L | Ctrl+Q or F10 |

Cmd shortcuts require a terminal that forwards them through the Kitty keyboard protocol.
Terminal and Herdr shortcuts take precedence; the letters above avoid the bindings in
our Ghostty/Herdr development setup. On Mac keyboards, function keys may require **fn**.
Buttons are also accessible with **Tab** and **Shift+Tab**.

Sending the first prompt follows the queue's current order and keeps unfinished text in
the editor. It sends one prompt per activation. A prompt being edited, an unresolved send,
or an active transmission blocks this shortcut. It is inactive in history and confirmation dialogs.

## Sending and recovery

Sending is manual. Herdr Queue submits text through Herdr's `agent.prompt` API.
**Transmis au terminal** means Herdr confirmed submission to the terminal; it does not
mean the agent has processed the prompt. Your CLI decides whether a message received
during a run is queued or used to steer the current task. Check that behaviour with your
versions of Codex, Claude Code, or Antigravity.

If an agent needs an interactive response or its status is unknown, sending is refused
and the draft is kept. Answer the agent in its terminal, then retry.

If a connection drops during submission, the draft becomes **Envoi à vérifier** (“Check
delivery”). Inspect the agent's terminal, then mark it **Déjà transmis** (“Already sent”)
or **Remettre en brouillon** (“Return to drafts”). Returning it to drafts does not send it.
There is no automatic retry or queue draining.

### One queue per project

Drafts belong to the **project folder** the agent was started in, not to its terminal or
conversation. Every agent started in the same folder shares one list, and the list is
still there after you restart Herdr or reboot: open Queue beside any agent in that folder
and your drafts, unfinished text and history come back. The folder is shown under the
Queue title. A subfolder counts as a different project, so start your agents from the
project's root folder.

Each Queue window still sends only to the agent it was opened beside. If the agent's
conversation is replaced, close Queue and reopen it beside the new conversation.

After a restart or reboot, Queue panes come back connected to their agents if you have
set up [Restore after a restart](#restore-after-a-restart). See [Upgrade](#upgrade)
before deleting old plugin folders.

Upgrading from 0.2.x merges the separate lists that earlier versions kept for each
terminal in the same folder into one, oldest drafts first. If more than one of them had
unfinished text, the newest stays in the editor and the others are added as drafts.

## Local storage

Drafts and unfinished text are saved in a local SQLite database at:

```text
$XDG_STATE_HOME/herdr/plugins/herdr-drafts/drafts.sqlite3
```

The default is `~/.local/state/herdr/plugins/herdr-drafts/drafts.sqlite3`.
`HERDR_PLUGIN_STATE_DIR` overrides the directory when supplied by Herdr.
Close Queue before copying the database, or use SQLite's backup API to include active WAL data.

Herdr Queue does not call a model, start an HTTP server, or interpret prompts as shell commands.
Each prompt is limited to **64 KiB of UTF-8 text**. Terminal control characters are rejected,
except for new lines and tabs.

For a local version and storage diagnostic, run `./run.sh doctor` from a checkout.

## Development

```sh
git clone https://github.com/pbrazier/herdr-queue.git
cd herdr-queue
cargo test --locked
cargo fmt --check
cargo clippy --locked --all-targets -- -D warnings
HERDR_QUEUE_BUILD_FROM_SOURCE=1 sh install.sh
```

Building from source requires **Rust 1.88+**, Cargo, and a C compiler for the bundled
SQLite library. Link a checkout to Herdr with `herdr plugin link "$PWD"`. After changing
the code, run the source installation command again, then close and reopen Queue.

Tests cover persistence, agent identity changes, duplicate sends, connection failures,
uncertain delivery, agent discovery, keyboard shortcuts, native rendering, and installation
without Python or a compiler. Transport tests use real Unix `socketpair` streams and do not
contact your agents. Storage tests include the Python version's SQLite schema and keys.
The [manual test checklist](docs/TESTING.md) is still in French and refers to the
original French labels.

Native CI tests and builds macOS Apple Silicon, macOS Intel, Linux x86-64, and Linux ARM64.
Version tags produce release archives and SHA-256 checksums for each platform.
The Apple Silicon binary is cross-compiled on the Intel macOS runner, because GitHub's
macOS arm64 runners are often too busy to start the job.

### Releasing

Every release has notes. While you work, describe each user-visible change under
`## [Unreleased]` in [CHANGELOG.md](CHANGELOG.md). Then, from an up-to-date `main` with a
clean working tree:

```sh
scripts/release.sh 0.3.1 --dry-run   # bump, run fmt/clippy/tests, then restore the files
scripts/release.sh 0.3.1             # same checks, then commit, tag v0.3.1 and push
```

The script refuses to run if `## [Unreleased]` is empty. It turns that section into
`## [0.3.1] - <date>`, starts a new empty one, and updates the version in `Cargo.toml`,
`Cargo.lock`, `herdr-plugin.toml`, `install.sh`, and the launcher tests. The release
script then pushes `main` and the tag together. The tag starts the workflow, which
publishes the release with that changelog section as its notes. When the release is
published, run `herdr plugin update herdr-drafts` to install it.

## Uninstall

```sh
herdr plugin uninstall herdr-drafts
```

For a linked checkout, use `herdr plugin unlink herdr-drafts` instead.
Local drafts and your Herdr keybinding configuration are kept.

## License

[MIT](LICENSE).
