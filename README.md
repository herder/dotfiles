# dotfiles

[chezmoi](https://www.chezmoi.io/)-managed dotfiles for two exercised targets:

- **Pop!_OS 24.04 with COSMIC** on x86_64, the main one. Linux-only scripts live in
  `.chezmoiscripts/linux/`, most of them gated on `osid == linux-pop`.
- **macOS on Apple Silicon**. Homebrew packages and casks come through mise, along with the
  `defaults` settings. AeroSpace and Karabiner mirror the COSMIC and keyd bindings.
  `.chezmoiignore` keeps the Linux desktop stack off it.

`bootstrap.sh` still has a pacman path, but nobody tests it.

## Fresh machine setup

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/herder/dotfiles/main/bootstrap.sh)
```

Process substitution, not `curl | bash`: the script and everything it runs (chezmoi's config
prompts, chsh, apt, rustup, ssh) must have the terminal on stdin. chezmoi treats a non-TTY
stdin as an ephemeral headless machine and `promptBoolOnce` remembers that answer. The script
re-attaches `/dev/tty` if you forget, but cannot do so from a non-interactive context.

What it does, in order:

1. Installs `git`, `curl`, `gpg` if missing, then 1Password and its CLI (the 1Password apt
   repo on Linux, Homebrew casks on macOS, installing Homebrew first if needed).
2. Opens the 1Password app and waits for sign-in. In the app, enable **both**
   Settings → Developer → *Integrate with 1Password CLI* and *Use the SSH agent*. The
   script tells you every 30 s which one it is still waiting on. On macOS the terminal also
   needs Full Disk Access, or `op` can't read the app's data. The script stops and says so.
3. Proves `op read` works on the first item chezmoi's config template needs, and waits until
   the SSH agent actually offers a key — `chezmoi apply` clones a private repo over SSH.
4. Installs zsh and makes it the login shell.
5. Installs mise to `~/.local/bin` and runs `chezmoi init --apply herder/dotfiles` through it
   (HTTPS clone; a `personal` machine flips origin to SSH during apply).

Expect an hour or more: mise installs ~50 tools, Ollama pulls a model, and the fonts download.
sudo re-prompts when its timestamp lapses. If a script fails, chezmoi stops at that script and
names it; fix and re-run `chezmoi apply` — `run_once` state is only recorded
on success, so re-running is safe. On macOS, grant the Karabiner (driver extension, Input
Monitoring) and AeroSpace (Accessibility) prompts the first apply raises.

## Machine flags

`.chezmoi.toml.tmpl` asks these once (`promptBoolOnce`, answers persist in
`~/.config/chezmoi/chezmoi.toml`) and everything else keys off them:

| Flag | Gates |
|---|---|
| `ephemeral` | containers/VMs/codespaces: skips chsh, keyd, fonts, desktop apps; auto-true when stdin is not a TTY |
| `headless` | no display: skips fonts, Mattermost, Slack, Ollama, piper, Obsidian, qbz, Plex, Dropbox, JetBrains Toolbox, playerctld, xkb-guard |
| `personal` | personal machine: dotfiles origin over SSH, task-refresh crontab, iFi audio udev rules |
| `work` | Stravito tooling: Claude Code, AWS CLI/VPN, eksctl, sops, stravinfra, gh-standup, work git identity; also prompts for GitHub project owner/number/username |
| `laptop` | Keybase autostart removal, Thunderbolt-dock udev rule |
| `keybase` | opt-in Keybase install; KBFS is a known suspend-wedger, so it is never installed by default |
| `tailscale` | opt-in Tailscale install (then `sudo tailscale up` to join the tailnet), and the Syncthing cluster that runs over it |

Init also asks for the 1Password sign-in address and resolves it to your user UUID through
`op account list`. That way `onepasswordRead` finds the account both with the desktop app and
without it, over SSH.

Static data shared across machines lives in `.chezmoidata/`: the Kanagawa COSMIC palette,
which hosts have OLED panels (those stay in dark mode), and Syncthing devices and folders.

To change an answer: edit `chezmoi.toml`, or delete it and re-run `chezmoi init` from a real
terminal. Never run it from a script or agent: without a TTY it records `headless=true`. Work
tooling that must never exist on a personal machine is additionally excluded via
`.chezmoiignore` under `{{ if not .work }}`.

## What's managed

**Shell** — zsh rehomed to `~/.config/zsh` (`ZDOTDIR`), [antidote](https://getantidote.github.io/)
plugins from `dot_zsh_plugins.txt` (zephyr, belak/zsh-utils, fast-syntax-highlighting,
zsh-vi-mode; no oh-my-zsh), [starship](https://starship.rs/), [atuin](https://atuin.sh/)
(self-hosted sync, credentials from 1Password), fzf, zoxide, direnv. `dot_zsh.before/` and
`dot_zsh.after/` hold per-topic snippets; expensive `… completion zsh` evals go through
`cached_eval` so startup stays fast.

**Terminal** — [wezterm](https://wezfurlong.org/wezterm/), styled to match COSMIC Terminal
(Kanagawa palette, same font). tmux comes from `dot_tmux.conf.tmpl`, with tpm and
tmux-resurrect installed on first apply. It forwards OSC 52 clipboard writes to `wl-copy` or
the macOS pasteboard, and its status bar shows keyboard layout and weather (`kbd-layout`,
`tmux-weather`). Claude Code integration: hooks track each pane's task and worktrees for the `prefix+s` fzf pane picker,
`prefix+G` jumps to the session that owns a PR, and resurrect save/restore resumes each Claude
session (`tmux-claude-*`, `claude-goto-pr`, `claude-pane-worktrees`, `tmux-resurrect-*`).
Vibe hooks are managed by native `private_dot_vibe/symlink_*` entries, so `chezmoi apply`
activates `~/.vibe/hooks.toml` and `~/.vibe/hooks` without running `vibe/setup.sh` manually.
The same apply generates `~/.vibe/AGENTS.md` from `~/.claude/CLAUDE.md` and always-loaded
`rules/`; `paths:`-scoped rules remain Claude-only.

**Editor** — Neovim from mise (`neovim = "latest"`), a LazyVim-based config in
`private_dot_config/nvim` (OSC 52 clipboard over SSH), `.ideavimrc` for JetBrains.

**Desktop (COSMIC)** — panel, background, compositor and custom shortcuts under
`private_dot_config/cosmic`. The theme is generated: `.chezmoidata/cosmic-theme.yaml`
renders the `CosmicTheme.*.Builder` files, then a run script calls cosmic-settings to derive
the rest. `xkb-guard` restores the se/us layouts and Super+Space after cosmic-settings resets
them. [pop-launcher](https://github.com/pop-os/launcher) scripts and a curated web-search
plugin are under `dot_local/share/pop-launcher`. Media keys go to qbz first, then playerctld.
`sudo-askpass` is the graphical sudo prompt.

**Desktop (macOS)** — [AeroSpace](https://nikitabobko.github.io/AeroSpace/guide) tiling with
COSMIC's Super bindings on ⌥ (right ⌥ still types `@ [ ] { }`), Karabiner doing what keyd does
on Linux, keyboard, trackpad and Dock `defaults` in `private_dot_config/mise/conf.d/macos.toml`, and OrbStack instead of
Docker Desktop.

**Audio (PipeWire/WirePlumber)** — bit-perfect route for the iFi USB DAC, SOFA-based
headphone spatializer, EQ and speaker auto-gain filter chains, dock/DAC device rules, and a
udev-triggered `reset-ifi-audio` plus `prime-ifi-audio`, which plays a little silence first
because the first stream after re-enumeration comes out as noise.

**Sync** — Syncthing, in Docker on Linux and as a mise-managed launchd agent on macOS,
reachable only over the tailnet (no discovery or relays). The
peers and folders come from `.chezmoidata/syncthing.yaml`. A new machine prints its device ID
on first apply: add it to that file, then apply on every peer.

**Dev tools** — [mise](https://mise.jdx.dev) owns every language (Java, Kotlin, Gradle,
Maven, Node, Go, Rust via rustup, Terraform) and CLI (gh, kubectl, helm, k9s, just, uv,
neovim, fzf, starship, atuin, beads `bd`, shellcheck, actionlint, …), declared once in
`private_dot_config/mise/config.toml.tmpl` and installed by
`run_onchange_after_00-mise-install`. Distro packages are mise
[bootstrap packages](https://mise.jdx.dev/bootstrap/packages/) in
`private_dot_config/mise/conf.d/packages.toml.tmpl` (apt on Linux, Homebrew
formulae and casks on macOS), applied by the same script before `mise install`. That file
holds only what needs root or system integration. `mise bootstrap packages status` shows
drift. A new tool goes into mise, never into an install script. chezmoi externals
(`.chezmoiexternal.toml.tmpl`) hold only non-binaries: antidote, tpm, fonts, Mattermost.

**Fonts** — IosevkaTerm, JetBrainsMono, CascadiaCode, Monaspace (Nerd Fonts); Maple Mono NF (upstream).

**Consoles (Pop!_OS)** — kmscon instead of the kernel console on Ctrl+Alt+F3 and up, for Nerd Fonts; tty2 stays a plain getty.

**Security** — 1Password SSH agent (`IdentityAgent` in `~/.ssh/config`), SSH commit signing.
Over SSH, commits sign through the forwarded agent and `op` asks for the password in the
terminal, because the remote app's prompt would go to a screen nobody is watching.
YubiKey behind the `yubikey` prompt: `yubikey-luks` for disk unlock (enrolled by hand), and a
`pam_u2f` profile that makes a password count only with a key touch (fingerprint alone still
works). Keys are
enrolled per machine into root-owned `/etc/u2f_mappings`: the first apply offers, `u2f-enroll`
adds more; [keyd](https://github.com/rvaiya/keyd) caps→esc on
every Linux machine. All secrets are `onepasswordRead` template calls; nothing secret is in
the repo.

**Personal scripts** in `~/.local/bin` (`dot_local/bin/`):

| Script | Purpose |
|---|---|
| `task`, `task-*` | task management against the Obsidian vault (`add/list/done/edit/sync/tickle/priority/tui`, GitHub status refresh) |
| `daily-note` | open/create today's Obsidian daily note |
| `gh-standup` | Mon–Fri systemd timer: summarises yesterday's GitHub activity and DMs it on Slack (work only) |
| `promote-memory` | Mon–Fri systemd timer: runs dev-workflow's promoting-memory per Stravito clone, commits the memory edits, DMs a summary on Slack (work only) |
| `claude-whose-pr` | which Claude Code session owns a PR or issue, via worktree lock files |
| `remind` | desktop notification at a future time via `at(1)` |
| `clone` | clone a repo into `~/src/git/<host>/<org>/<repo>` |
| `nas-raid-check` | weekly nas1 md-array health check on sobchak, alerts the phone via KDE Connect |
| `audio-switch`, `monitor-switch`, `kbd-layout` | fzf sink/source switcher, DDC/CI input switching, current xkb layout |
| `update-all` (`bin/`) | `chezmoi update`, then apt/brew (incl. App Store, pruning undeclared macOS packages), toolchains, plugin managers, cargo/npm/gh extensions, Ollama models; over SSH it signs in to 1Password in the terminal first |

## Layout and conventions

- `.chezmoiscripts/` — OS-agnostic and macOS run scripts; `.chezmoiscripts/linux/` — Linux-only.
  `run_once_*` run once per content hash; `run_onchange_*` re-run when their rendered content
  changes, which is how weekly refreshes work (`# weekly-tick: {{ div (now | unixEpoch) 604800 }}`).
  **A non-zero exit from any script aborts the whole apply**, so scripts are `set -euo pipefail`
  and idempotent.
- **Plain (non-`before`/`after`) scripts run before `~/.config` and `~/.local` exist.**
  chezmoi orders entries by target name and scripts sort as `.chezmoiscripts/…`, which comes
  before `.config/…`, `.local/…` and `.ssh/…`. A script that needs a managed file or an
  mise-installed tool (uv, gh, cargo, …) must therefore be `run_*_after_*`; plain scripts may only
  rely on distro packages and the network.
- Platform and machine exclusions belong in `.chezmoiignore` (`{{ if not .work }}`,
  `{{ if ne .chezmoi.os "linux" }}`, per-hostname). A target that goes away gets an entry in
  `.chezmoiremove`; deleting the source file alone leaves the old target behind.
- `~/.claude` is **not** managed here. It is a separate checkout of `herder/claude-private`,
  cloned once by `run_once_install_claude_private` and thereafter owned by its own hooks.
- `docs/superpowers/specs/` holds design notes for the larger pieces (the tmux/Claude session
  picker).
- Commits go straight to `main`; there is no PR flow for this repo.

## Day to day

```bash
chezmoi apply          # after editing the source tree
chezmoi diff           # what would change
update-all             # pull + apply, then update everything that has an updater
chezmoi cd             # into ~/.local/share/chezmoi
```
