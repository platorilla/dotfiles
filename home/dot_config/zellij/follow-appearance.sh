#!/bin/sh
# The Appearance poller (docs/CONTEXT.md, ADR 0005). Read the Appearance of
# this Machine. Apply it to each running Zellij session: theme_dark or
# theme_light in config.kdl. Write it to ~/.local/state/appearance for nvim.
#
# A launchd agent runs this script every 5 seconds on macOS. A systemd user
# timer runs it every 5 seconds on WSL. Each scheduler runs one copy at a time.
# Do not run this script from a zjstatus command widget (layouts/main.kdl).
#
# The source of the Appearance:
# - macOS: `defaults read -g AppleInterfaceStyle`.
# - WSL: the Windows value AppsUseLightTheme, through reg.exe.
# - Other Linux: none. The script does nothing, because Zellij follows the
#   Terminal through CSI 2031.
#
# The script calls `zellij action` only when the Appearance differs from the
# last value that it applied to a session. A new session starts with the dark
# theme. It has no state, so it gets the Appearance at the next run.

set -u

# Print dark or light. Return 1 if this Machine has no source.
read_appearance() {
    case "$(uname -s)" in
    Darwin)
        if defaults read -g AppleInterfaceStyle 2>/dev/null | grep -q Dark; then
            echo dark
        else
            echo light
        fi
        ;;
    Linux)
        grep -qi microsoft /proc/sys/kernel/osrelease 2>/dev/null || return 1
        # A systemd service has no Windows directories on PATH.
        reg="$(command -v reg.exe || echo /mnt/c/Windows/System32/reg.exe)"
        [ -x "$reg" ] || return 1
        value="$("$reg" query 'HKCU\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize' \
            /v AppsUseLightTheme 2>/dev/null | tr -d '\r' | awk '$1 == "AppsUseLightTheme" { print $3 }')"
        case "$value" in
        0x0) echo dark ;;
        0x1) echo light ;;
        *) return 1 ;;
        esac
        ;;
    *) return 1 ;;
    esac
}

# Print the path of zellij. A launchd agent and a systemd service have a short
# PATH, so also look in the Homebrew prefixes.
find_zellij() {
    for zellij in "$(command -v zellij 2>/dev/null)" \
        /opt/homebrew/bin/zellij /home/linuxbrew/.linuxbrew/bin/zellij; do
        if [ -n "$zellij" ] && [ -x "$zellij" ]; then
            echo "$zellij"
            return 0
        fi
    done
    return 1
}

mode="$(read_appearance)" || exit 0

state_dir="${XDG_STATE_HOME:-$HOME/.local/state}"
sessions_dir="$state_dir/zellij-appearance"
mkdir -p "$sessions_dir" || exit 0

# Write in place, so that the file keeps its inode. Write only on a change.
if [ "$(cat "$state_dir/appearance" 2>/dev/null)" != "$mode" ]; then
    printf '%s\n' "$mode" >"$state_dir/appearance"
fi

zellij="$(find_zellij)" || exit 0

# zellij finds the sessions through TMPDIR. A launchd agent can start without
# TMPDIR.
if [ -z "${TMPDIR:-}" ] && [ "$(uname -s)" = Darwin ]; then
    TMPDIR="$(getconf DARWIN_USER_TEMP_DIR)"
    export TMPDIR
fi

# Keep the running sessions only. `--short` also lists the sessions that
# exited, and an exited session has no server to apply the theme to.
sessions="$("$zellij" list-sessions --no-formatting 2>/dev/null |
    grep -v '(EXITED' | sed -n 's/ \[Created .*$//p')" || sessions=""

# The name of the state file of a session: the session name without slashes.
state_name() { printf '%s' "$1" | tr '/' '_'; }

# Run a command and kill it after 5 seconds. Return the exit status of the
# command. `zellij action` can wait forever if the session server stops during
# the call, and the scheduler starts no new run while the last run waits.
with_timeout() {
    "$@" &
    cmd=$!
    (sleep 5 && kill -KILL "$cmd") 2>/dev/null &
    watchdog=$!
    wait "$cmd"
    status=$?
    # Kill the sleep of the watchdog, so that the watchdog ends without a kill.
    pkill -P "$watchdog" sleep 2>/dev/null
    wait "$watchdog" 2>/dev/null
    return "$status"
}

printf '%s\n' "$sessions" | while IFS= read -r session; do
    [ -n "$session" ] || continue
    state="$sessions_dir/$(state_name "$session")"
    [ "$(cat "$state" 2>/dev/null)" = "$mode" ] && continue
    if with_timeout "$zellij" --session "$session" action "set-$mode-theme" >/dev/null 2>&1; then
        printf '%s\n' "$mode" >"$state"
    fi
done

# Remove the state of each session that is not running. A session that starts
# again with the same name then gets the Appearance again.
names="$(printf '%s\n' "$sessions" | tr '/' '_')"
for state in "$sessions_dir"/*; do
    [ -e "$state" ] || continue
    printf '%s\n' "$names" | grep -qxF "${state##*/}" || rm -f "$state"
done
exit 0
