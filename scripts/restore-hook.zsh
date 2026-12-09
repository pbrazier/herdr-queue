# >>> herdr-queue restore >>>
# Herdr restores a Queue pane after a restart as a plain shell in the plugin folder,
# without re-running Queue. Start it again there; it reconnects to the agent in its tab.
# Only a restored Queue pane keeps the "Drafts" label. Any other shell that starts in
# the plugin folder (a new tab or pane opened while Queue had focus, because Herdr's
# new_cwd follows the focused pane) moves to the project folder of an agent instead.
# See "Restore after a restart" in https://github.com/pbrazier/herdr-queue#readme
if [[ -o interactive && ${HERDR_ENV:-} == 1 && -z ${HERDR_QUEUE_RESTORING:-} \
      && $PWD == */plugins/github-installations/herdr-drafts-*/checkout && -f run.sh ]] \
   && command -v jq >/dev/null; then
  if [[ $("${HERDR_BIN_PATH:-herdr}" pane get "${HERDR_PANE_ID:-}" 2>/dev/null \
          | jq -r '.result.pane.label // empty') == Drafts ]]; then
    HERDR_QUEUE_RESTORING=1 sh run.sh tui && exit
  else
    _herdr_queue_dir=$("${HERDR_BIN_PATH:-herdr}" pane list --workspace "${HERDR_WORKSPACE_ID:-}" 2>/dev/null \
      | jq -r --arg tab "${HERDR_TAB_ID:-}" '[.result.panes[] | select(.agent != null and (.cwd // "") != "")]
          | (map(select(.tab_id == $tab)) + .) | .[0].cwd // empty')
    cd "${_herdr_queue_dir:-$HOME}"
    unset _herdr_queue_dir
  fi
fi
# <<< herdr-queue restore <<<
