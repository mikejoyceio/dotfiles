# dotfiles

Public, non-sensitive dotfiles for a repeatable macOS development environment.

This repository uses [chezmoi](https://www.chezmoi.io/) for dotfiles and
[Homebrew Bundle](https://docs.brew.sh/Brew-Bundle-and-Brewfile) for software.
It has a shared private layer plus separate work and personal machine profiles.
The public `Brewfile` intentionally contains only common baseline tools.

## Layout

```text
~/Development/
├── dotfiles/           # public baseline
├── dotfiles-private/   # shared private configuration and apps
├── dotfiles-work/      # work-only configuration and apps
└── dotfiles-personal/  # personal-only configuration and apps
```

All four repositories use the conventional filename `Brewfile`. Their paths
make the layers unambiguous.

## Bootstrap

### New machine

The public bootstrap is the unauthenticated entry point. It installs Homebrew
when needed, installs Git, `gh`, and chezmoi, authenticates GitHub, and clones
the shared private repository plus the selected profile. It then hands control
to `bootstrap.sh` in the public clone, making the repositories the source of
truth for the rest of the setup.

```sh
# Work computer
curl -fsSL https://raw.githubusercontent.com/mikejoyceio/dotfiles/main/bootstrap.sh \
  | sh -s -- --work

# Personal computer
curl -fsSL https://raw.githubusercontent.com/mikejoyceio/dotfiles/main/bootstrap.sh \
  | sh -s -- --personal
```

Add `--macos` after the profile to apply the macOS preferences too.

### Existing machine

Run the repository copy directly. Before installing anything, it updates all
three repositories used by the selected profile with fast-forward-only merges:

```sh
~/Development/dotfiles/bootstrap.sh --work
# or
~/Development/dotfiles/bootstrap.sh --personal
```

The bootstrap stops if a repository has uncommitted changes, is ahead of or
has diverged from its upstream branch, or is not currently on a branch. It
never discards local work to match the remote.

The work profile installs `public + private + work`. The personal profile
installs `public + private + personal`. The selected profile is saved locally
so `.zshrc` sources only its matching shell configuration.

Review changes before applying them manually with:

```sh
chezmoi -S "$HOME/Development/dotfiles" diff
```

## Raycast display navigation

The public Brewfile includes `cliclick`. On an existing Mac, install it if
needed and apply just the two Script Commands:

```sh
brew list --versions cliclick >/dev/null || brew install cliclick
scripts="$HOME/.config/raycast/scripts"
mkdir -p "$scripts"
chezmoi -S "$HOME/Development/dotfiles" apply \
  "$scripts/move-cursor-next-display.sh" \
  "$scripts/move-cursor-previous-display.sh"
```

1. Install **Move Cursor Displays** by **johnwick** in Raycast.
2. In **Raycast Settings → Script Commands**, click **+** beside **Script
   Folders**. Press **⇧⌘G**, enter `~/.config/raycast/scripts`, press Return
   and choose **Add**.
3. Open the two move-only deeplinks below, one at a time. Choose **Always Run
   Command** for each to allow future launches without a confirmation prompt.
   These commands move the pointer without clicking.

   ```sh
   open 'raycast://extensions/johnwick/move-cursor-next-display/move-cursor-next-display'
   open 'raycast://extensions/johnwick/move-cursor-next-display/move-cursor-previous-display'
   ```

4. In **Script Commands**, use **Add Hotkey** for **Move Cursor to Next Display
   and Click** and **Move Cursor to Previous Display and Click**. Clear any
   conflicting hotkeys first. If prompted, enable Raycast in **System Settings
   → Privacy & Security → Accessibility**.

Keep the mouse still while switching. Each script waits up to three seconds
for the pointer to reach the expected relative position on the destination
display (within two points per axis). With one display, a failed position
read or a timeout, it exits without clicking. **This is a real left click**
and can activate a control under the pointer. Test over a blank area first.

Keep the script sources in `dot_config/raycast/scripts/` and their shared
template in `.chezmoitemplates/raycast-move-cursor.sh` in Git. Chezmoi renders
two standalone executables. [Raycast Pro Cloud Sync](https://manual.raycast.com/cloud-sync)
syncs settings and hotkeys but excludes the script files. For a local backup
of settings and hotkeys, run [Export Settings & Data](https://manual.raycast.com/import-export)
or schedule exports with Pro. Keep all `.rayconfig` backups in a private
location outside this public repository.

## Worktree tmux sessions

`wtmux` and `agents` manage persistent tmux sessions for Git worktrees, so
long-running tools keep working after a disconnect and can be reattached
locally or over SSH.

```sh
# Enter or create a tmux session for the current worktree
wtmux

# Create the session and start Claude Code
wtmux claude

# Create the session and start Cursor CLI
wtmux agent

# Pass arguments to Claude Code
wtmux claude --resume

# Pass arguments to Cursor CLI
wtmux agent resume

# List and attach to running worktree sessions
agents

# Attach directly to a named session
agents repository--branch-name
```

The command runs only when the session is first created. Running `wtmux`
again for the same worktree, with or without a command, reattaches to the
existing session and never starts a second agent on top of the running one.
To switch agents, exit the running agent and start the other one from the
shell inside the same session (`exit`, then `agent` or `claude`).

Recent Cursor CLI installations expose the command as `agent`; older
installations may use the backward-compatible alias `cursor-agent`.

Detaching (`Ctrl+b`, then `d`) leaves the session and anything running in it,
such as Claude Code, alive.

## Removing a worktree

`wtrm` removes a worktree's checkout and branch, and closes its Herdr space
when the Herdr app is installed.

```sh
# Remove the worktree you are in
wtrm

# Remove another branch's worktree
wtrm branch-name

# Also delete the branch if it is not merged
wtrm -D branch-name
```

Run from inside the worktree's Herdr space, the command ends that terminal
as its last step. It stops before changing anything if the worktree has
uncommitted changes, even with `-D`. Without `-D`, it keeps the branch unless
its commits are in the main checkout's current branch or, through `gh`, a
merged pull request ends at the branch's current commit.

## Security boundary

Herdr setup, SSH troubleshooting, and backup policy are documented in
`~/Development/dotfiles-private/HERDR.md`. Keep machine-specific details and
configuration in the private layers; the public Brewfile only installs the app.

Do not commit credentials, tokens, employer/client details, private hostnames,
or a revealing software inventory here. Put shared sensitive configuration in
`dotfiles-private`, employer/client tooling in `dotfiles-work`, and
personal-only apps in `dotfiles-personal`. Secrets themselves should come from
a password manager or another dedicated secret store, not Git.

The split reduces future exposure; it does not erase information from an older
repository's Git history.
