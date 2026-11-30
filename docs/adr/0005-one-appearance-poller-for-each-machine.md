---
status: accepted
date: 2026-11-30
---

# One Appearance poller for each Machine

Zellij and nvim follow the Appearance through one Appearance poller on each Machine. The poller, `follow-appearance.sh`, reads the Appearance every 5 seconds. It applies the Appearance to each running Zellij session only when the Appearance changed, and it writes the Appearance to `~/.local/state/appearance` for nvim. On macOS, a launchd agent runs the poller. On WSL, a systemd user timer runs it. Each scheduler runs one copy at a time, so the number of poller processes does not depend on the number of tabs or sessions. Other Linux Machines have no poller, because Zellij follows a Terminal that sends CSI 2031 reports.

The poller replaces a zjstatus command widget that ran `follow-appearance.sh` in each tab. zjstatus v0.25.0 starts a command again at each render while the last run has no result ([zjstatus#327](https://github.com/dj95/zjstatus/issues/327)). In a test on 2026-11-30, 10 tabs took a Zellij server from 104 to 5,244 file descriptors in 3 minutes, and the server stopped with `Too many open files`.

```mermaid
flowchart LR
    MAC["macOS: defaults read -g AppleInterfaceStyle"] --> LA["launchd agent"]
    WIN["WSL: reg.exe, AppsUseLightTheme"] --> ST["systemd user timer"]
    LA --> P["follow-appearance.sh"]
    ST --> P
    P -- "only on a change" --> Z["each running Zellij session"]
    P -- "only on a change" --> F["~/.local/state/appearance"]
    F -- "file watcher" --> N["nvim"]
```

## Source of the Appearance

| Platform | Source | Reason |
|---|---|---|
| macOS | `defaults read -g AppleInterfaceStyle` | With the Zellij terminal (ADR 0004), the window sent no CSI 2031 report to Zellij. With Ghostty (ADR 0006), Zellij asks only when a client starts, so a session made inside Zellij starts dark. nvim also reads the poller file. |
| WSL | `reg.exe query HKCU\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize /v AppsUseLightTheme` | Windows Terminal sends no CSI 2031 report. The pull request that adds the reports was closed without a merge ([microsoft/terminal#20335](https://github.com/microsoft/terminal/pull/20335)). |
| Other Linux | None | Zellij 0.46.0 subscribes to CSI 2031 when a client starts, and follows each report of the Terminal ([source](https://github.com/zellij-org/zellij/blob/v0.46.0/zellij-client/src/lib.rs#L74)). |

On WSL, the poller is the one Dotfile that calls into Windows. ADR 0001 and the WSL rule in `AGENTS.md` record this exception. The poller reads one registry value and changes nothing on the Windows side. On native Linux, the WSL branch does not run.

## Considered options

- **A zjstatus command widget with a longer interval.** Rejected: zjstatus starts the command again at each render while a run is pending, so a widget can start an unlimited number of processes at any interval.
- **One loop for each session, in a Zellij pane.** Rejected: nobody verified a way to hide a pane in Zellij 0.46.0, and a closed pane stops the follow.
- **No follow.** Rejected: the Zellij terminal starts each window dark, so Zellij on macOS stays dark in light mode, and nvim does not match Zellij.
- **Only the Terminal on Linux.** Rejected: Zellij on WSL stays dark until Windows Terminal sends CSI 2031 reports.
- **nvim reads the source itself.** Rejected: each nvim started `defaults` every 3 seconds with no check for a pending run, which is the pattern of zjstatus#327. On WSL, each nvim would also start `reg.exe`.

## Consequences

- Do not add a zjstatus command widget. `layouts/main.kdl` has no widget that runs a command.
- The poller keeps the last Appearance that it applied to each session in `~/.local/state/zellij-appearance/`. A new session starts dark and gets the Appearance in 5 seconds or less.
- The poller kills a `zellij action` call after 5 seconds. A call can wait forever if its session server stops during the call. In a test, one call waited 28 minutes. The scheduler starts no new run while the last run waits.
- Setup loads the poller: the run_onchange script `load-appearance-poller.sh` when the plist or the units change, and `install.sh` when the poller is not loaded. `install.sh --check` reports a poller that is not loaded as Drift.
- On a Mac with no GUI session, or on WSL with no systemd, Setup cannot load the poller. `install.sh --check` then reports the poller as `ok`.
- nvim watches `~/.local/state/` for the Appearance file. Without the file, nvim reads the macOS appearance itself, one read at a time, or uses its own OSC 11 detection off macOS.
- On native Linux, a client that switches to a new session does not ask the Terminal again, so that session starts dark.
