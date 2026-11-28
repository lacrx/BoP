#!/bin/sh
# Agent status symbols for the herdr sidebar, with a 3-frame "working" animation.
# Nerd Font Material Design glyphs (need a Nerd Font, which Ghostty bundles):
#   working  circle_slice_3 F0AA0, circle_slice_5 F0AA2, circle_slice_8 F0AA5
#   blocked  ×   done  ✓   idle  circle_outline F0766   unknown  help F02D6
#
# Herdr 0.9.5 hard-codes its state icons and plugins cannot run on a timer, so this
# runs as a tab_bar_right command (config.toml), which the herdr server re-runs every
# second whether or not a client is attached. It sets per-pane state labels; herdr
# shows the label for the pane's current state in the state_text token, so the
# static symbols switch with no lag and the working symbol advances one frame a run.
# Colours are rules on state_text in config.toml.
#
# Each report replaces every label from this source, so all five go in every call.
# A label change on the current state emits pane.agent_status_changed, so only
# working panes are reported every run; other panes once, when first seen.
# Prints nothing, so the tab bar stays empty. POSIX sh plus jq.

H=${HERDR_BIN_PATH:-herdr}
command -v "$H" >/dev/null 2>&1 || H="$HOME/.local/bin/herdr"
# Bump the version when the symbols change, so every pane is re-labelled once.
seen="${TMPDIR:-/tmp}/herdr-status-sprites.v2.$(id -u)"
touch "$seen"

case $(( $(date +%s) % 3 )) in
  0) W='󰪠' ;;
  1) W='󰪢' ;;
  *) W='󰪥' ;;
esac
I='󰝦'
U='󰋖'

"$H" agent list 2>/dev/null |
  jq -r '.result.agents[]? | "\(.terminal_id) \(.pane_id) \(.agent_status)"' |
  while read -r term pane status; do
    [ -n "$pane" ] || continue
    new=0; grep -qxF "$term" "$seen" || new=1
    [ "$new" = 1 ] || [ "$status" = working ] || continue
    "$H" pane report-metadata "$pane" --source status-sprites \
      --state-label "working=$W" --state-label "blocked=×" \
      --state-label "done=✓" --state-label "idle=$I" \
      --state-label "unknown=$U" >/dev/null 2>&1 &&
      [ "$new" = 1 ] && echo "$term" >> "$seen"
  done

# Space rows get no per-pane labels, only the plain state word, so each space gets a
# $sprite token instead: its most urgent agent state (blocked > done > working >
# idle, herdr's own roll-up order).
# Workspace token updates do not fire plugin event hooks.
"$H" agent list 2>/dev/null | jq -r '
  def rank: {"blocked":4,"done":3,"working":2,"idle":1}[.] // 0;
  [.result.agents[]? | {w: .workspace_id, s: .agent_status}]
  | group_by(.w)[] | "\(.[0].w) \(max_by(.s | rank).s)"' |
  while read -r ws status; do
    [ -n "$ws" ] || continue
    case $status in
      working) set -- --token "sprite=$W" ;;
      blocked) set -- --token "sprite=×" ;;
      done)    set -- --token "sprite=✓" ;;
      idle)    set -- --token "sprite=$I" ;;
      *)       set -- --token "sprite=$U" ;;
    esac
    "$H" workspace report-metadata "$ws" --source status-sprites "$@" >/dev/null 2>&1
  done
exit 0
