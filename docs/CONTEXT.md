# Dotfiles

Personal configuration and software lists that set up the home directory of each Machine the owner uses, on macOS and Linux.

## Language

### Where things go

**Machine**:
One operating-system install whose home directory this repo sets up, such as a Mac, a WSL distro or a Linux computer. A Windows PC that runs WSL hosts a Machine but is not one.
_Avoid_: host, laptop, box

**Platform**:
The operating-system family of a Machine: macOS or Linux. WSL counts as Linux.
_Avoid_: OS, environment

**Checkout**:
The clone of the repo on a Machine. Each Dotfile links into the Checkout, so an edit to a Dotfile is an edit to the Checkout.
_Avoid_: source, clone, dotfiles dir

### What gets set up

**Dotfile**:
A configuration file this repo places in a Machine's home directory.
_Avoid_: config, config file

**Package**:
Software this repo installs on a Machine, whatever installer it uses.
_Avoid_: tool, app

**Archived**:
Describes a Dotfile that stays in the repo for history but is no longer maintained. Setup still places it, but no rule or doc keeps it up to date.
_Avoid_: deprecated, legacy, retired

**Local override**:
An untracked file on one Machine that a Dotfile includes, holding settings or Packages that are specific to that Machine or Private.
_Avoid_: vars, host vars

### Keeping a Machine in line

**Setup**:
Bringing a Machine in line with its Checkout, so that its Dotfiles, Packages and login shell match. The first run and each later run are the same Setup.
_Avoid_: sync, bootstrap, provisioning, install

**Drift**:
A difference between a Machine and its Checkout that Setup would remove. An outdated Package is not Drift, and neither is a Package that neither the Checkout nor a Local override lists, because Setup leaves both alone.
_Avoid_: diff, out of sync, divergence

### What stays out of the repo

**Private**:
Describes a setting or Package that a Machine may have but the public repo must not name, such as an internal tool or an organisation's name. Private items live only in Local overrides.
_Avoid_: employer, work, internal, confidential

**Secret**:
A credential, such as a private key or a token. Secrets are never stored in the repo or in Local overrides.
_Avoid_: private (for credentials)

### Layers

**Terminal**:
The program that draws the window and turns each key press into bytes for the programs inside it, such as Ghostty, Windows Terminal or the Zellij terminal.
_Avoid_: emulator, console

**Multiplexer**:
The program that splits a Terminal into panes, tabs and sessions, and keeps the sessions alive after the Terminal closes, such as Zellij or tmux.
_Avoid_: workspace, mux

**Layer**:
The Terminal, the Multiplexer or the program in a pane, in the order that a key press reaches them. One program can fill two Layers.
_Avoid_: level, tier

### Light and dark

**Appearance**:
The light or dark mode of the operating system that shows the Terminal: macOS on a Mac, or Windows on the PC that hosts a WSL Machine.
_Avoid_: theme (a program's set of colors), dark mode, color scheme

**Appearance poller**:
The one background job on a Machine that reads the Appearance and gives it to Zellij and nvim.
_Avoid_: theme follower, follow-appearance

### Keys

**Cmd shortcut**:
A VS Code-style Cmd+key press on macOS that reaches nvim as an Alt+key press.
_Avoid_: Mac shortcut, super key

**Prefix key**:
Ctrl+Space, the key that makes the Multiplexer (Zellij or tmux) read the next key as a command.
_Avoid_: leader (nvim's Space), tmux key
