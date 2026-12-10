#!/bin/sh
# The tab name follows the focused pane. Name each tab of this Zellij session
# after the title of the pane that has the focus in the tab. Zellij does this
# only for a tab that has one pane (single_pane_tab_name in zellij-server).
#
# config.fish starts this script in each new pane. A lock lets one copy run for
# each session. The script reads `zellij events` and stops when the session
# stops. Needs zellij 0.46.1 or later (`zellij events`) and jq.
#
# A tab name that you set stays. The script renames a tab only if the tab name
# is empty, is the default name (Tab #N), is the last name that the script set,
# or is the title of a pane in the tab. To give a tab back to the script, clear
# its name: prefix , then Enter. The script renames no tab while a client is in
# the RenameTab mode.

set -u

session="${ZELLIJ_SESSION_NAME:-}"
[ -n "$session" ] || exit 0
command -v jq >/dev/null 2>&1 || exit 0
zellij events --help >/dev/null 2>&1 || exit 0

lock_dir="${XDG_STATE_HOME:-$HOME/.local/state}/zellij-tab-follows-pane"
mkdir -p "$lock_dir" || exit 0

# The lock of a session is a symlink. Its target is the PID of the copy that
# holds the lock. ln -s is atomic, so only one copy makes the link.
lock_of() { printf '%s/%s' "$lock_dir" "$(printf '%s' "$1" | tr '/' '_')"; }

# Return 0 if the PID in the lock is a running copy of this script.
lock_is_live() {
    pid="$(readlink "$1" 2>/dev/null)" || return 1
    ps -p "$pid" -o command= 2>/dev/null | grep -q 'tab-follows-pane'
}

# Take the lock. Remove a lock whose copy stopped. Return 1 if a running copy
# holds the lock.
take_lock() {
    ln -s "$$" "$1" 2>/dev/null && return 0
    lock_is_live "$1" && return 1
    rm -f "$1"
    ln -s "$$" "$1" 2>/dev/null
}

holds_lock() { [ "$(readlink "$1" 2>/dev/null)" = "$$" ]; }

# Run a command and kill it after 5 seconds. `zellij action` can wait forever
# if the session server stops during the call.
with_timeout() {
    "$@" &
    cmd=$!
    (sleep 5 && kill -KILL "$cmd") 2>/dev/null &
    watchdog=$!
    wait "$cmd"
    status=$?
    pkill -P "$watchdog" sleep 2>/dev/null
    wait "$watchdog" 2>/dev/null
    return "$status"
}

lock="$(lock_of "$session")"
take_lock "$lock" || exit 0

# The jq program keeps the state of the session from the events. After each
# event, it prints one line for each action, with tab-separated fields:
#   rename <tab_id> <name>
#   session <new session name>
# Tab IDs are object keys, so the program keeps them as strings.
# shellcheck disable=SC2016 # The $ names are jq variables.
program='
def plugin: startswith("plugin_");
def default_name: . == "" or test("^Tab #[0-9]+$");
def pane_entry: {key: .pane_id, value: {tab: (.tab_id | tostring), title: .title}};

def step($e):
  if $e.event == "initial_state" then
    .tabs = ($e.tabs | map({key: (.tab_id | tostring), value: .name}) | from_entries)
    | .panes = ($e.panes | map(pane_entry) | from_entries)
    | .focus = ($e.clients
        | map(select(.tab_id != null and .pane_id != null)
              | {key: (.tab_id | tostring), value: .pane_id})
        | from_entries)
    | .renaming = ($e.clients | map(select(.mode == "renametab")
        | {key: (.client_id | tostring), value: true}) | from_entries)
  elif $e.event == "pane_opened" then .panes += ([$e.pane | pane_entry] | from_entries)
  elif $e.event == "pane_closed" then del(.panes[$e.pane_id])
  elif $e.event == "pane_focused" then .focus[$e.tab_id | tostring] = $e.pane_id
  elif $e.event == "pane_renamed" then
    .panes[$e.pane_id] = {tab: ($e.tab_id | tostring), title: $e.title}
  elif $e.event == "pane_moved" then
    if .panes[$e.pane_id] then .panes[$e.pane_id].tab = ($e.tab_id | tostring) else . end
  elif $e.event == "tab_created" then .tabs[$e.tab.tab_id | tostring] = $e.tab.name
  elif $e.event == "tab_closed" then ($e.tab_id | tostring) as $t
    | del(.tabs[$t], .focus[$t], .set[$t], .pending[$t])
  elif $e.event == "tab_renamed" then ($e.tab_id | tostring) as $t
    | .tabs[$t] = $e.name
    | if .pending[$t] == $e.name then del(.pending[$t]) else . end
  elif $e.event == "mode_changed" then
    if $e.mode == "renametab" then .renaming[$e.client_id | tostring] = true
    else del(.renaming[$e.client_id | tostring]) end
  elif $e.event == "client_detached" then del(.renaming[$e.client_id | tostring])
  elif $e.event == "session_renamed" then .out += [["session", $e.name]]
  else . end;

# Rename each tab whose name the script manages to the title of its focused
# pane. .set keeps the last name that the script set for each tab. .pending
# keeps a name until its tab_renamed event comes, so that the script does not
# send the same rename again.
#
# `zellij action rename-tab` sends two events: a clear name, then the new name.
# So a tab_renamed event to an empty name does not start a rename of its tab.
# The next event does. In the RenameTab mode, mode_changed is the next event.
def reconcile($e):
  (if $e.event == "tab_renamed" and $e.name == "" then $e.tab_id | tostring
   else null end) as $cleared
  | if (.renaming | length) > 0 then . else
    reduce (.focus | to_entries[]) as $f (.;
      $f.key as $t | $f.value as $p
      | .tabs[$t] as $name
      | (.panes[$p].title // "") as $title
      | if $name == null or $t == $cleared or ($p | plugin) or .panes[$p].tab != $t
           or $title == "" or $title == $name or $title == .pending[$t] then .
        elif ($name | default_name) or $name == .set[$t]
             or any(.panes | to_entries[];
                    (.key | plugin | not) and .value.tab == $t and .value.title == $name)
        then .set[$t] = $title | .pending[$t] = $title
          | .out += [["rename", $t, $title]]
        else . end)
  end;

foreach inputs as $e (
  {tabs: {}, panes: {}, focus: {}, set: {}, pending: {}, renaming: {}};
  .out = [] | step($e) | reconcile($e);
  .out[] | map(tostring | gsub("[\\t\\n\\r]"; " ")) | join("\t"))
'

tab="$(printf '\t')"

zellij --session "$session" events \
    --type pane_opened pane_closed pane_focused pane_renamed pane_moved \
    tab_created tab_closed tab_renamed mode_changed client_detached \
    session_renamed 2>/dev/null |
    jq -nr --unbuffered "$program" 2>/dev/null |
    {
        while IFS="$tab" read -r kind field1 field2; do
            # Stop if another copy took the lock, for example after a race.
            holds_lock "$lock" || exit 0
            case "$kind" in
            rename)
                with_timeout zellij --session "$session" action \
                    rename-tab-by-id "$field1" "$field2" >/dev/null 2>&1
                ;;
            session)
                # Move the lock to the new session name. Then a new pane of the
                # session finds the lock.
                new_lock="$(lock_of "$field1")"
                take_lock "$new_lock" || {
                    rm -f "$lock"
                    exit 0
                }
                rm -f "$lock"
                lock="$new_lock"
                session="$field1"
                ;;
            esac
        done
        holds_lock "$lock" && rm -f "$lock"
    }
exit 0
