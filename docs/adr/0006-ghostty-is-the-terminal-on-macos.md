---
status: accepted
date: 2026-11-30
supersedes: 0004
---

# Ghostty is the Terminal on macOS

On macOS, Ghostty is the Terminal again, and Zellij is the Multiplexer inside it. The Zellij terminal (Zellij.app) was the Terminal for one day (ADR 0004). It shows the Claude Code message bullet as an emoji box, and its config has no way to change that. The WSL Machine is unchanged: Windows Terminal is the Terminal there (ADR 0001).

```mermaid
flowchart LR
    subgraph Mac["macOS now"]
        G["Ghostty: Terminal"] --> Z1["Zellij: Multiplexer"] --> A1["fish, nvim, Claude Code"]
    end
    subgraph WSL["WSL Machine, no change"]
        WT["Windows Terminal: Terminal"] --> Z3["Zellij: Multiplexer"] --> A3["fish, nvim, Claude Code"]
    end
```

## What the test found

Tested on 2026-11-30 with Zellij 0.46.1 and `ComicShannsMono Nerd Font Mono`.

- Claude Code draws its message bullet as `⏺` (U+23FA). None of the six installed ComicShannsMono files has U+23FA, and none has U+25CF (`●`). Of the fonts that `fc-list` shows with U+23FA, only Apple Color Emoji, `.LastResort` and STIX Two Math have it. None of them is a monospace font that is installed here.
- With `system_fonts` on (the default), the Zellij terminal falls back to Apple Color Emoji and draws a boxed emoji. Apple Terminal, with the same font, draws a plain round bullet.
- The `terminal` section of `zellij setup --dump-config` has no option for a fallback font, a symbol map or text presentation. `system_fonts` only turns the fallback on or off. With `system_fonts false`, the window dropped the configured font and drew with another one.
- Claude Code has no documented setting for the bullet glyph.
- The Claude Code prompt placeholder was black, not gray, under the `light` and `light-ansi` themes. The cause is not known, and the test did not show that the Zellij terminal causes it.

## Considered options

- **Stay on the Zellij terminal and wait for an upstream option.** Rejected: no fallback-font option exists in 0.46.1, and no date is known.
- **A different font that has U+23FA.** Rejected: no installed monospace font has it. FiraCode Nerd Font Mono does not have it either.
- **`system_fonts false`.** Rejected: it breaks the configured font.

## Consequences

- The Brewfile installs the `ghostty` cask on macOS again. Setup no longer makes `~/Applications/Zellij.app`, and `install.sh`, `install.sh --check` and `tests/install_test.sh` have no Zellij.app step. A Zellij.app that an earlier Setup made stays in place. Remove it by hand.
- Ghostty owns the Cmd shortcuts again. `config.ghostty` sends each one as Alt+key, and the Zellij Normal mode binds only Ctrl+Space. `docs/cheatsheet.md` and the keybinding rules in `AGENTS.md` are back to the Ghostty form.
- The Ghostty Dotfile is not Archived. The term Archived leaves `docs/CONTEXT.md`, because no Dotfile has it now.
- `config.kdl` keeps its `terminal` block for a manual `zellij terminal` run. The Cmd shortcuts do nothing in that window.
- nvim and fish keep the block cursor in each mode.
- The reasons in ADR 0004 for leaving Ghostty still hold: two programs own the keys, and a native Linux Machine needs a Ghostty installer outside Homebrew (ADR 0002). Native Linux Ghostty is not part of this decision.
- Windows Terminal with this setup is not tested yet.
- The Appearance poller (ADR 0005) stays on macOS. Ghostty does not remove the need for it. Zellij asks the Terminal for the appearance only when a client starts, so a session that you make inside Zellij starts dark in light mode (the limitation that the README recorded on 2026-11-22, before the Zellij terminal). nvim also needs the poller file: the earlier setup started `defaults` in each nvim every 3 seconds, which ADR 0005 rejected. A session that you start from Ghostty with `zellij` gets the right theme without the poller.
- ADR 0004 stays as the record of the Zellij terminal test. Its table of limitations was researched on 2026-11-29 with Zellij 0.46.0. Check it again before you reopen the question.
