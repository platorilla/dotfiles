#!/usr/bin/env bash
#
# Check the Appearance poller (ADR 0005) on this Machine, macOS or WSL. Run it
# by hand after Setup, with at least one Zellij session open. It reads the
# state of the poller, then asks you to switch the light or dark mode and
# waits for the poller to apply the change.
#
# Usage: tests/appearance_poller_check.sh. Set NO_SWITCH=1 to skip the switch.

set -euo pipefail

STATE="${XDG_STATE_HOME:-$HOME/.local/state}"
FILE="$STATE/appearance"
SESSIONS="$STATE/zellij-appearance"
LABEL=dotfiles.zellij-follow-appearance
TIMER=zellij-follow-appearance.timer
failed=0

pass() { printf 'PASS %s\n' "$*"; }
fail() {
    printf 'FAIL %s\n' "$*"
    failed=1
}
check() {
    local what="$1"
    shift
    if "$@" >/dev/null 2>&1; then pass "$what"; else fail "$what"; fi
}

# Print dark or light, read the same way as follow-appearance.sh does.
os_appearance() {
    if [ "$(uname -s)" = Darwin ]; then
        if defaults read -g AppleInterfaceStyle 2>/dev/null | grep -q Dark; then echo dark; else echo light; fi
        return
    fi
    local value
    value="$(reg.exe query 'HKCU\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize' \
        /v AppsUseLightTheme 2>/dev/null | tr -d '\r' | awk '$1 == "AppsUseLightTheme" { print $3 }')"
    case "$value" in
    0x0) echo dark ;;
    0x1) echo light ;;
    *) echo unknown ;;
    esac
}

# Print the running Zellij sessions, as follow-appearance.sh lists them.
running_sessions() {
    zellij list-sessions --no-formatting 2>/dev/null | grep -v '(EXITED' | sed -n 's/ \[Created .*$//p'
}

# Return 0 if the state of each running session is $1.
sessions_are() {
    local session
    while IFS= read -r session; do
        [ -n "$session" ] || continue
        [ "$(cat "$SESSIONS/$(printf '%s' "$session" | tr '/' '_')" 2>/dev/null)" = "$1" ] || return 1
    done <<<"$(running_sessions)"
}

echo "== The scheduler"
if [ "$(uname -s)" = Darwin ]; then
    check "the launchd agent $LABEL is loaded" launchctl print "gui/$(id -u)/$LABEL"
    code="$(launchctl print "gui/$(id -u)/$LABEL" 2>/dev/null | sed -n 's/^[[:space:]]*last exit code = //p')"
    check "the last run exited with 0 (got: ${code:-none})" [ "${code:-}" = 0 ]
elif grep -qi microsoft /proc/sys/kernel/osrelease 2>/dev/null; then
    check "systemd runs in WSL" [ -d /run/systemd/system ]
    check "the timer $TIMER is enabled" systemctl --user is-enabled --quiet "$TIMER"
    check "the timer $TIMER is active" systemctl --user is-active --quiet "$TIMER"
    result="$(systemctl --user show zellij-follow-appearance.service -p Result --value 2>/dev/null || true)"
    check "the last run of the service succeeded (got: ${result:-none})" [ "$result" = success ]
    check "reg.exe runs from this shell" command -v reg.exe
else
    echo "This Machine is not macOS or WSL, so it has no Appearance poller."
    exit 0
fi

echo "== The Appearance"
want="$(os_appearance)"
check "the OS reports dark or light (got: $want)" [ "$want" != unknown ]
check "$FILE holds the Appearance ($want)" [ "$(cat "$FILE" 2>/dev/null)" = "$want" ]
if [ -n "$(running_sessions)" ]; then
    check "each running Zellij session has the Appearance ($want)" sessions_are "$want"
else
    fail "no Zellij session runs. Open one and run this check again."
fi

if [ "${NO_SWITCH:-0}" != 1 ]; then
    echo "== A switch of the Appearance"
    echo "Switch the light or dark mode of the OS now. The check waits 30 seconds."
    other=light
    [ "$want" = light ] && other=dark
    i=0
    while [ "$i" -lt 30 ] && [ "$(cat "$FILE" 2>/dev/null)" != "$other" ]; do
        sleep 1
        i=$((i + 1))
    done
    check "$FILE changed to $other in ${i}s" [ "$(cat "$FILE" 2>/dev/null)" = "$other" ]
    sleep 6
    check "each running Zellij session changed to $other" sessions_are "$other"
    echo "Switch the light or dark mode back if you want to."
fi

if [ "$failed" = 0 ]; then
    echo "All checks passed."
else
    echo "Some checks failed."
    exit 1
fi
