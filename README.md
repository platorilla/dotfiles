# Gino Latorilla's dotfiles

This repo sets up the home directory of each Machine: [chezmoi](https://www.chezmoi.io/)
places the Dotfiles, and [Homebrew](https://brew.sh/) installs the Packages.
macOS is the primary Platform. Linux under WSL 2 (Ubuntu 24.04) is the
secondary Platform. [docs/CONTEXT.md](docs/CONTEXT.md) defines the terms that
this README uses.

```mermaid
flowchart LR
    subgraph Checkout["Checkout: ~/github.com/ginolatorilla/dotfiles"]
        SRC["home/: chezmoi source"]
        BF["home/dot_Brewfile"]
    end
    subgraph Home["Home directory"]
        DOT["Dotfiles: symlinks into home/"]
        GPG["~/.gnupg/gpg-agent.conf: copy from a template"]
        LO["Local overrides: *.local, not tracked"]
    end
    SRC -- "chezmoi apply" --> DOT
    SRC -- "chezmoi apply" --> GPG
    DOT -. "include" .-> LO
    BF -- "brew bundle --global" --> PK["Packages: formulae, casks, Go, npm, uv, krew, winget"]
```

Each Dotfile is a symlink into the Checkout, so an edit to a Dotfile is an
edit to the Checkout. Templates, such as `gpg-agent.conf`, are copies.

## Before you begin

- A Mac, or an Ubuntu 24.04 distro under WSL 2.
- A shell, `curl` and `git`. Setup needs no Python virtual environment.
- An account that can run `sudo`.

## Setting up a Machine

1. Run `install.sh` from the repo:

    ```sh
    bash -c "$(curl -fsSL https://raw.githubusercontent.com/ginolatorilla/dotfiles/main/install.sh)"
    ```

    If you already have a Checkout, run `./install.sh` in it instead.

    The script does these steps. It skips each step that is already done:

    1. On Linux, installs `build-essential procps curl file git` with
       `apt-get`.
    1. Installs Homebrew and chezmoi.
    1. Clones the repo to `~/github.com/ginolatorilla/dotfiles` if you run it
       from `curl`.
    1. Runs `chezmoi init --apply`, which places the Dotfiles and then runs
       `brew bundle --global` and `fisher update`, and loads the Appearance
       poller.
    1. Installs the Packages and fish plugins that are still missing.
    1. On macOS, makes `~/Applications/Zellij.app`, the Terminal. It makes
       the app again when the app is older than Homebrew's zellij.
    1. On macOS and WSL, loads the Appearance poller if it is not loaded
       (see [ADR 0005](docs/adr/0005-one-appearance-poller-for-each-machine.md)).
    1. Makes Homebrew fish the login shell.

1. Copy the Secrets by hand. The repo and the Local overrides never hold
   Secrets.
    - Copy the ssh key to `~/.ssh/id_rsa.ginolatorilla` and run
      `chmod 600 ~/.ssh/id_rsa.ginolatorilla`.
    - Import the gpg key with `gpg --import`.

1. Write the Local overrides for this Machine. See
   [Adding Machine-specific settings](#adding-machine-specific-settings).

1. Open a new Terminal and make sure that fish starts with no errors. On
   macOS, the Terminal is Zellij.app in `~/Applications`. On WSL, the
   Terminal is Windows Terminal.

### Using Zellij.app on macOS

Zellij.app is the Terminal and the Multiplexer in one program (see
[ADR 0004](docs/adr/0004-zellij-is-the-terminal-on-macos.md)).
[`docs/cheatsheet.md`](docs/cheatsheet.md) lists the keys.

- Each window opens a new session. To go to a named session, or to make one,
  press `Ctrl+Space w` (session manager).
- `Cmd+W` closes the window and detaches the session. The session continues
  to run. To end a session, press `Ctrl+Space q`.
- The theme follows the macOS appearance in 5 seconds or less. The
  Appearance poller, a launchd agent, applies it to each session (see
  [ADR 0005](docs/adr/0005-one-appearance-poller-for-each-machine.md)).
- The Ghostty Dotfile is Archived. chezmoi still places it, so Ghostty works
  as a fallback where it is installed. Setup does not install Ghostty.

### Setting up the Windows side of WSL

Do these steps on the Windows PC. The PC hosts the Machine but is not one
(see [ADR 0001](docs/adr/0001-windows-only-through-wsl.md)).

1. Install WSL 2 and Ubuntu 24.04:

    ```powershell
    wsl --install -d Ubuntu-24.04
    ```

1. Install the ComicShannsMono Nerd Font and the Fira Code Nerd Font from the
   [Nerd Fonts releases](https://github.com/ryanoasis/nerd-fonts/releases).
   These fonts have no winget ID, so `brew bundle` cannot install them.
1. In Windows Terminal, set the font of the Ubuntu profile to a Nerd Font.

`brew bundle` installs Docker Desktop through winget when you run
`install.sh` in the distro.

## Running Setup again

To get the latest changes from the repo, pull and run `install.sh` again:

```sh
cd ~/github.com/ginolatorilla/dotfiles
git pull
./install.sh
```

If you changed or deleted a Dotfile or an external file by hand, chezmoi asks
before it restores the file, and `install.sh` stops if there is no terminal.
Run `./install.sh --force` to restore the file without a question.

chezmoi runs `brew bundle --global` again only if `home/dot_Brewfile` or
`~/.Brewfile.local` changed. `install.sh` also installs each Package and fish
plugin that is missing, for example one that you removed by hand.

Software that has no Homebrew formula, such as the zjstatus plugin of Zellij,
comes from `home/.chezmoiexternal.toml`. chezmoi downloads it with a pinned
version and checks the SHA-256.

## Checking for Drift

To see what Setup would change on a Machine, without changing anything,
run:

```sh
./install.sh --check
```

The command also works before the first Setup, for example on a Machine with
no Homebrew or with a chezmoi from outside Homebrew. It prints one line for
each Setup step:

- `ok`: Setup would change nothing in this step.
- `drift`: Setup would change something. The details are below the line.
- `not checked`: an earlier step is missing, so `--check` cannot check this
  step. This counts as Drift.

The steps are the apt prerequisites (Linux only), Homebrew, the Checkout, the
chezmoi config, the Dotfiles, the Packages, Zellij.app (macOS only), the
Appearance poller (macOS and WSL only), the fish plugins and the login shell.
Outdated Packages are not Drift. A Zellij.app that is older than Homebrew's
zellij is Drift. An Appearance poller that is not loaded is Drift. If the Mac
has no GUI session or WSL has no systemd, the line is `ok`, because Setup
cannot load the poller.

The command exits with status 0 if there is no Drift, 1 if there is Drift,
and 2 if there is an error. With `--dotfiles-only`, it checks only what
`./install.sh --dotfiles-only` would change.

Some Packages replace their Dotfile instead of editing it. The symlink then
becomes a regular file, and the Dotfiles step shows it.

## Adding a Package

1. Add the entry to `home/dot_Brewfile`, in the group it belongs to.
    - Put casks and macOS-only formulae under `if OS.mac?`.
    - Put Linux-only entries under `if OS.linux?`.
    - Put `winget` entries under `if OS.wsl?`.
    - Put Private Packages in `~/.Brewfile.local` instead.
1. Run `chezmoi apply`. chezmoi sees the change and runs `brew bundle
   --global`.

Before you run `brew bundle cleanup --global --force`, run it without
`--force` and read the list. The command also removes Go, npm, uv, krew and
cargo packages that are not listed.

## Adding a Dotfile

1. Copy the file into the chezmoi source:

    ```sh
    chezmoi add ~/.config/example/config.toml
    ```

1. Replace the file with a symlink into the Checkout:

    ```sh
    chezmoi apply ~/.config/example/config.toml
    ```

1. Make the file work on macOS and Linux. Use the conditional syntax of the
   file format. Use a chezmoi template only if the format has no conditional
   syntax.

## Adding Machine-specific settings

Private settings, such as organisation names and internal hostnames, go only
in Local overrides (see
[ADR 0003](docs/adr/0003-private-items-in-local-overrides.md)). Each
Dotfile below includes its Local override if the file exists:

| Dotfile | Local override |
|---|---|
| `~/.config/fish/config.fish` | `~/.config/fish/config.fish.local` |
| `~/.bashrc` | `~/.bashrc.local` |
| `~/.gitconfig` | `~/.gitconfig.local` |
| `~/.ssh/config` | `~/.ssh/config.local` |
| `~/.Brewfile` | `~/.Brewfile.local` |

## Testing install.sh

The test runs `install.sh` with a scratch home directory and stubs for
`brew`, `fish`, `zellij`, `chsh` and `sudo`, so it changes nothing on the
Machine and installs no Package. It needs `git` and chezmoi.

1. Run the test:

    ```sh
    tests/install_test.sh
    ```

1. Make sure that the last line of the output is `All tests passed.`

## Known limitations

### The Zellij terminal does not read the macOS appearance

Zellij.app opens each window with the dark theme. In light mode, the
Appearance poller changes the session to the light theme in 5 seconds or
less.

### On Linux, Zellij can be dark in light mode

On WSL, the Appearance poller reads the Windows light or dark mode with
`reg.exe` and applies it to each session in 5 seconds or less. The poller is
a systemd user timer, so it needs systemd in WSL. Windows Terminal sends no
light or dark reports (CSI 2031), so Zellij cannot read the mode from it
([source](https://github.com/microsoft/terminal/pull/20335)).

On other Linux Machines, there is no Appearance poller. Zellij 0.46.0 follows
a Terminal that sends CSI 2031 reports. When the client switches to a new
session, it does not ask the Terminal again, so the new session uses the dark
default
([source](https://github.com/zellij-org/zellij/blob/v0.46.0/zellij-client/src/lib.rs#L1385)).

To give a session the light theme, do one of these steps:

- Press `Ctrl+Space :` and run the `SetLightTheme` action.
- Run `zellij action set-light-theme` in a pane.

### The backgrounds of nvim and Zellij are different

Zellij uses its bundled `default` and `default-light` themes until the theme
choice in [ADR 0004](docs/adr/0004-zellij-is-the-terminal-on-macos.md) is
made. nvim uses onedark and onelight, which have other background colors.

When you upgrade Zellij, check if these limitations are still there.

## Repo layout

```text
.
├── .chezmoiroot                  # Sets home/ as the chezmoi source
├── .github/workflows/check.yml   # CI check on macOS and Ubuntu
├── home/                         # chezmoi source: the Dotfiles
│   ├── .chezmoi.toml.tmpl        # chezmoi config: source dir, symlink mode
│   ├── .chezmoiignore            # Paths not placed on a Platform
│   ├── dot_Brewfile              # The Packages
│   └── run_onchange_after_*.sh.tmpl
├── docs/CONTEXT.md               # Glossary
├── docs/adr/                     # Decision records
├── install.sh                    # Setup and --check
└── tests/install_test.sh         # Sandbox test for install.sh
```

Inspired by [cowboy/dotfiles](https://github.com/cowboy/dotfiles).
