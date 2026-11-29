# Key cheatsheet

This file lists the keys of the Zellij terminal, Zellij, nvim and fish. Use it to find the key for an action and to see which Layer reads the key.

On macOS, the Terminal is the Zellij terminal (Zellij.app). On WSL, the Terminal is Windows Terminal, so the Cmd shortcuts, the window keys and the Option keys do not apply. The Zellij and nvim keys are the same on both Platforms.

## Key path

A key press goes through the Layers in this order. On macOS, one program fills two Layers: the Zellij terminal is the Terminal and the Multiplexer. In Normal mode, Zellij binds only Ctrl+Space and the Cmd shortcuts. Zellij sends all other keys to the pane, so that nvim and fish get all Alt and Ctrl keys.

```mermaid
flowchart LR
    K[Key press] --> W[Zellij terminal window]
    W -->|window keys: Cmd+C, Cmd+V, Cmd+=, Cmd+-, Cmd+0, Cmd+N, Cmd+W, Cmd+Q, Cmd+H, Cmd+M| WA[Window action]
    W -->|Cmd as Super, Option as Alt, other keys| Z[Zellij Normal mode]
    Z -->|Ctrl+Space| P[Zellij prefix table]
    Z -->|Cmd shortcut: written as Alt+key| F[fish or nvim in the pane]
    Z -->|all other keys| F
    F -->|fish keys| FI[Alt+Left, Alt+Right, Alt+s, Alt+p, Ctrl+Space, Ctrl+n]
    F -->|nvim keys| NV[Alt+key maps, Ctrl+o, Ctrl+h, Ctrl+n, Ctrl+p, leader keys]
```

## Window keys

The Zellij terminal window keeps these keys. They do not reach Zellij.

| Key | Action |
|---|---|
| Cmd+C | Copy the selected text. Only when text is selected |
| Cmd+V | Paste |
| Cmd+= / Cmd+- / Cmd+0 | Make the text larger / smaller / the configured size |
| Cmd+N | Open a new window. Each window opens a new session |
| Cmd+W | Close the window. The session detaches and continues to run |
| Cmd+Q | Quit Zellij.app |
| Cmd+H / Cmd+M | Hide the window / minimize the window |

A drag selects text in one pane. Zellij does this selection. A Shift+drag selects text across the panes. The window does this selection.

To go to a named session, press Ctrl+Space `w` (session manager). To end a session that you do not need, press Ctrl+Space `q`, not Cmd+W.

## Cmd shortcuts

The Zellij terminal sends Cmd as the Super modifier. In Normal mode, Zellij binds each Cmd shortcut (`Super` in `config.kdl`) and writes Alt+key (ESC and the key) to the pane. nvim maps the `<M-key>` form. Each map works in normal, insert and visual mode. Only the exceptions are in the table. In the other Zellij modes, the Cmd shortcuts do nothing.

| Cmd shortcut | Zellij writes | nvim map | nvim action |
|---|---|---|---|
| Cmd+P | Alt+p | `<M-p>` | Quick open (find files) |
| Cmd+Shift+P | Alt+Shift+p | `<M-P>` | Command palette |
| Cmd+Shift+F | Alt+Shift+f | `<M-F>` | Search in files (live grep) |
| Cmd+B | Alt+b | `<M-b>` | Toggle the file tree |
| Cmd+S | Alt+s | `<M-s>` | Save the file |
| Cmd+J | Alt+j | `<M-j>` | Toggle the terminal panel (also in terminal mode) |
| Cmd+/ | Alt+/ | `<M-/>` | Toggle the comment |
| Cmd+Shift+V | Alt+Shift+v | `<M-V>` | Toggle the Markdown preview (markdown buffers only) |

Do not use the Alt+key keys at the fish prompt. fish reads Alt+s as "put `sudo` before the command" and Alt+p as "add `| less`".

## Option+Left and Option+Right

The Zellij terminal sends both Option keys as Alt (`macos_option_as_alt "both"` in `config.kdl`). Option+Left and Option+Right arrive as the Alt arrow sequences, not as ESC b and ESC f. So nvim can tell Option+Left from Cmd+B, which arrives as ESC b.

| Key | fish | nvim |
|---|---|---|
| Option+Left | Move one word back. If the command line is empty: go to the previous directory | Move one word back (`<M-Left>` is `<S-Left>`) |
| Option+Right | Move one word forward. If the command line is empty: go to the next directory | Move one word forward (`<M-Right>` is `<S-Right>`) |

## Zellij prefix table

Press Ctrl+Space, then the key. Each key does one action and goes back to Normal mode, except the keys that the table marks as "stays".

| Key after Ctrl+Space | Action |
|---|---|
| `v` | New pane on the right |
| `s` | New pane below |
| `h` `j` `k` `l`, arrow keys | Move the focus left, down, up, right |
| `o` | Focus the next pane |
| `;` | Focus the last pane |
| `x` | Close the focused pane |
| `z` | Toggle full screen for the focused pane |
| `c` | New tab |
| `n` / `p` | Next tab / previous tab |
| `1` to `9` | Go to tab 1 to 9 |
| `,` | Rename the tab (stays in the rename mode) |
| `&` | Close the tab |
| `[` | Scroll mode (stays) |
| `d` | Detach the session |
| `w` | Session manager (floating) |
| `:` | Command palette (zellij-commandpalette, floating). Lists every bound action, including the palette-only ones in the `pane`, `tab` and `session` blocks of `config.kdl` |
| `Ctrl+Space` | Send Ctrl+Space to the pane. fish adds a space only if the command line has text |
| `f` | Show or hide the floating panes |
| `F` | New floating pane |
| `r` | Resize mode (stays) |
| `m` | Move mode (stays) |
| `q` | Quit (Zellij asks first) |
| `!` | Move the focused pane to a new tab |
| `{` / `}` | Move the pane back / forward |
| `$` | Rename the session (stays in the rename mode) |
| `(` / `)` | Previous session / next session |
| `PageUp` | Scroll mode, one page up (stays) |
| `?` | Show the keys of each mode (floating settings page) |
| `Esc` | Go back to Normal mode |

### Zellij modes with their own keys

The bar at the bottom of Zellij (zjstatus) shows the mode and the keys of the mode, and a clock.

| Mode | Keys |
|---|---|
| Scroll | `j` `k` line down and up. `Ctrl+d` `Ctrl+u` half page down and up. `Ctrl+f` `Ctrl+b` or `PageDown` `PageUp` page down and up. `g` `G` top and bottom. `/` or `?` search (both do the same). `[` `]` previous and next prompt. `m` select the command at the scroll position. `v` or `e` edit the scrollback in nvim (copy there with `"+y`). `c` copy the last command output. `q` or `Ctrl+c` go to the bottom and leave. `Esc` or `Enter` leave. |
| Search | `n` older match (up). `N` newer match (down). `/` or `?` new search. `c` case sensitivity. `w` wrap. `o` whole word. The Scroll keys for movement also work. |
| Resize | `h` `j` `k` `l` increase the pane in that direction. `H` `J` `K` `L` decrease. `=` or `+` increase. `-` decrease. `Esc` or `Enter` leave. |
| Move | `h` `j` `k` `l` or arrow keys move the pane. `n` or `Tab` move to the next position. `p` move back. `Esc` or `Enter` leave. |
| Rename | Type the name. `Enter` keep the name. `Esc` undo and leave. |

## nvim

The leader key is Space.

### Leader keys

| Key | Action |
|---|---|
| `<leader>p` | Quick open (find files) |
| `<leader>;` | Command palette |
| `<leader>g` | Text search (live grep) |
| `<leader>N` | Toggle the file tree |
| `<leader>t` | Toggle the terminal |
| `<leader>i` | Focus the terminal |
| `<leader>mp` | Toggle the Markdown preview (markdown buffers only) |
| `<leader>s` / `<leader>v` | Split the window horizontally / vertically |
| `<leader>h` `j` `k` `l` | Move to the window on the left, below, above, right |
| `<leader>` and an arrow key | Same as `<leader>h` `j` `k` `l` |
| `<leader>w` `b` `e` | CamelCaseMotion word motions |
| `Esc Esc` in the terminal | Go to normal mode |

### LSP keys

These keys are set when an LSP server attaches to the buffer.

| Key | Action |
|---|---|
| `gd` | Go to definition |
| `gD` | Peek definition |
| `gI` | Peek implementations |
| `gy` | Go to type definition |
| `gR` | References (list and preview) |
| `gh` | Hover |
| `<leader>o` | Document symbols |
| `<leader>O` | Workspace symbols |
| `<leader>rn` | Rename |
| `<leader>.` | Code action |

The built-in `gi` (insert at the last insert position) and `g]` (select a tag) are not changed.

### Other keys

| Key | Action |
|---|---|
| `gr`, `grr` | ReplaceWithRegister |
| `grx` | Run the code lens (nvim default) |
| `<` and `>` in visual mode | Change the indent and keep the selection |
| `Down` and `Up` in the command line | Pick a menu item while the menu is open. Otherwise browse the history |
