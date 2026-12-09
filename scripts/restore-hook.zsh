# >>> herdr-queue restore >>>
# Herdr restores a Queue pane after a restart as a plain shell in the plugin folder,
# without re-running Queue. Start it again there; it reconnects to the agent in its tab.
# See "Restore after a restart" in https://github.com/pbrazier/herdr-queue#readme
if [[ -o interactive && ${HERDR_ENV:-} == 1 && -z ${HERDR_QUEUE_RESTORING:-} \
      && $PWD == */plugins/github-installations/herdr-drafts-*/checkout && -f run.sh ]]; then
  export HERDR_QUEUE_RESTORING=1
  sh run.sh tui && exit
fi
# <<< herdr-queue restore <<<
