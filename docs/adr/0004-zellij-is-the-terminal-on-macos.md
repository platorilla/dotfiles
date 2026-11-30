---
status: superseded by 0006
date: 2026-11-29
---

# Zellij is the Terminal on macOS

On macOS, Zellij.app (the Zellij terminal) is the Terminal and the Multiplexer. Setup no longer installs Ghostty, and the Ghostty Dotfile is Archived. Zellij stays in each design, because on the WSL Machine the Terminal is Windows Terminal (ADR 0001). Only Zellij gives the same keys, panes and sessions on both Platforms. The Zellij terminal comes from the same `zellij` formula on macOS and Linux. It sends Cmd to Zellij as Super, so Zellij owns the Cmd shortcuts. The change removes one Package, one Dotfile and one Layer.

```mermaid
flowchart LR
    subgraph Before["Mac before"]
        G["Ghostty: Terminal"] --> Z1["Zellij: Multiplexer"] --> A1["fish, nvim, Claude Code"]
    end
    subgraph Now["Mac now"]
        ZT["Zellij.app: Terminal and Multiplexer"] --> A2["fish, nvim, Claude Code"]
    end
    subgraph WSL["WSL Machine, no change"]
        WT["Windows Terminal: Terminal"] --> Z3["Zellij: Multiplexer"] --> A3["fish, nvim, Claude Code"]
    end
```

## Considered options

- **Ghostty only.** The tabs, splits, key sequences and key tables of Ghostty 1.4 replace Zellij. Rejected: Ghostty has no Windows build and no Homebrew formula on Linux, so the WSL Machine keeps a second set of keys. Ghostty also has no sessions, no floating panes and no plugins.
- **Ghostty as a thin Terminal around Zellij** (the setup before this decision). Rejected: two programs own the Cmd keys and the tabs, and the repo keeps one more Package and Dotfile. On a native Linux Machine, Ghostty needs an installer outside Homebrew (ADR 0002).
- **A Zellij terminal on the WSL Machine**, native on Windows or under WSLg. Rejected: a native window needs a config on the Windows side (ADR 0001), and a Windows keyboard has no Cmd key.

## Consequences

- Zellij binds each Cmd shortcut as `Super` in Normal mode and writes ESC and the key. The window keeps Cmd+C, Cmd+V, Cmd+=, Cmd+-, Cmd+0, Cmd+N, Cmd+W, Cmd+Q, Cmd+H and Cmd+M.
- The Ghostty keys for tabs and splits (Cmd+T, Cmd+D, Cmd+1 to Cmd+9, Cmd+K) are gone. Zellij alone owns the tabs and the panes.
- Setup makes `~/Applications/Zellij.app` with `zellij setup --install-desktop-entry`. The app is a signed copy of the binary. Setup makes it again when its version differs from Homebrew's zellij, and `install.sh --check` reports the difference as Drift.
- Each Zellij.app window opens a new session. The session manager (`Ctrl+Space w`) replaces `zellij -s NAME` at a shell prompt.
- The Appearance poller sets the light or dark Zellij theme from the macOS appearance (ADR 0005). A zjstatus command widget cannot do it: zjstatus v0.25.0 starts the command again at each render while the last run has no result ([zjstatus#327](https://github.com/dj95/zjstatus/issues/327)). The switch needs both `theme_dark` and `theme_light`.
- nvim uses a block cursor in each mode, and the block blinks in Insert mode. The bar of the Zellij terminal is thin, and the Zellij terminal has no setting for its thickness.
- The Ghostty Dotfile stays in the repo, Archived. chezmoi still places it on macOS, so Ghostty works as a fallback where it is installed. The cheatsheet does not list its keys.
- To go back, add the `ghostty` cask to the Brewfile again and update the cheatsheet. Terminal.app is always available as an emergency Terminal.

## Open: the themes

`theme_dark "default"` and `theme_light "default-light"` stay until the owner makes a choice. The window takes its background, foreground and 16 colors from these two Zellij themes. A `theme` block in the `terminal` section overrides them, so `config.kdl` has none. The two options:

- Convert Andromeda and Atom One Light (the old Ghostty themes) into two Zellij theme files. Their backgrounds match nvim within 2 RGB units.
- Use a bundled pair, and set the background of nvim with the `colors` option of onedarkpro.

37 of the 44 bundled themes have their own 16 colors. No bundled theme has the background of onedark (`#282c34`) or onelight (`#fafafa`).

## Zellij terminal limitations

Researched on 2026-11-29 with Zellij 0.46.0. Check these again before you reopen this decision.

| Area | Status | Source |
|---|---|---|
| Maturity | 0.46.0 is the first release with the window. 12 issues about the window were opened in the 2 weeks before this date. | https://github.com/zellij-org/zellij/pull/5652, https://github.com/zellij-org/zellij/issues |
| Light and dark | The window does not read the macOS appearance and starts dark. It sends no light or dark report (CSI 2031) to Zellij. The Appearance poller changes the theme in 5 seconds or less (ADR 0005). | https://github.com/zellij-org/zellij/blob/v0.46.0/zellij-terminal/src/window/run.rs#L299 |
| Theme ecosystem | Zellij bundles 44 themes. Ghostty bundles 819. iTerm2-Color-Schemes has no Zellij port. | https://github.com/zellij-org/zellij/tree/v0.46.0/zellij-utils/assets/themes, https://github.com/mbadolato/iTerm2-Color-Schemes |
| Palette queries | A program that asks for a palette color (OSC 4) gets the values of the session, not the values of the window theme. | Test on 2026-11-29 |
| Cursor | No setting for the thickness of the bar. | The `terminal` section of `zellij setup --dump-config` |
| Menu keys | Cmd+N, Cmd+W, Cmd+Q, Cmd+H and Cmd+M have no setting. | https://github.com/zellij-org/zellij/issues/6021 |
| Session choice | The desktop app ignores `session_name` and `attach_to_session`. It also ignores `default_layout`. | Test on 2026-11-29, https://github.com/zellij-org/zellij/issues/5974 |
| App copy | Zellij.app is a copy of the binary. `brew upgrade zellij` does not change it. | https://github.com/zellij-org/zellij/blob/v0.46.0/zellij-utils/src/desktop_integration/macos_bundle.rs |
| Windows | The window runs natively on Windows since 0.46.0. Smart App Control or WDAC can block the unsigned binaries. | ADR 0001 |
