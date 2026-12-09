# Feature request for Herdr: re-run plugin panes on session restore

**Tracked in [pbrazier/herdr-queue#1](https://github.com/pbrazier/herdr-queue/issues/1).** Not filed separately. Herdr takes feature requests in Discussions, and this is
already requested in [herdrdev/herdr#1367](https://github.com/herdrdev/herdr/discussions/1367)
("Plugin panes: identity, documented HERDR_PLUGIN_STATE_DIR, restore across restarts").
Add our use case there instead of opening a new discussion. The notes below are background.

## Summary

When Herdr restores a session after a restart, plugin panes opened with
`plugin.pane.open` come back as a plain shell in the plugin folder. Their command is not
re-run, so the plugin is not running and users must close the pane and open it again.

## Current behaviour

- While the pane is open, `session.json` records it with `launch_argv`, for example
  `["sh", "run.sh", "tui"]`, along with its `cwd` and `label`.
- After a restart the pane is recreated with the same label and folder, but it runs the
  default shell instead of `launch_argv`. Agents are resumed through `agent_resume` and
  `resume_agents_on_restore`, but there is no equivalent for plugin panes.
- The `env` passed to `plugin.pane.open` is not saved, so even a re-run command would
  not know the context it was opened with.

## Requested behaviour

Any of these would solve it:

1. Re-run a plugin pane's manifest `command` (or saved `launch_argv`) on restore, ideally
   behind a per-pane manifest option such as `restore = true`, or a config setting like
   `resume_agents_on_restore`.
2. Persist the `env` given to `plugin.pane.open`, or let a plugin store a small restore
   payload for its pane.
3. Let a running pane register a resume command, like
   `herdr pane report-agent-session -- <argv>`, without being treated as an agent.

## Why it matters

Herdr Queue (https://github.com/pbrazier/herdr-queue, a fork of Wormav/herdr-queue) opens
a pane beside an agent for drafting prompts. Today, after every restart, each Queue pane
is left at a shell prompt. The current workaround is pressing the Queue shortcut in each
tab, which starts Queue inside the restored pane. A shell start-up hook was tried first
and dropped, because new tabs and panes also start in the plugin folder.

## Environment

- Herdr 0.9.5, macOS
