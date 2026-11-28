# Birds of Paradise: herdr

[herdr](https://herdr.dev) is a terminal workspace manager. It draws its own chrome in
truecolor: tab bar, sidebar, pane borders, status line and popups. This folder is the herdr
setup Thomas runs on workhorse and neo, not only the colours.

It colours nothing the shell prints. That is the terminal's palette: pair this with
[`ghostty/`](../ghostty), or with [`terminal-app/`](../terminal-app) or
[`terminal/`](../terminal).

## Files

| File | What it is |
|---|---|
| `config.toml` | The whole herdr config: theme, keys, sidebar rows, status-symbol rules |
| `status-sprites.sh` | Sets the sidebar's agent status symbols. herdr runs it every second |
| `patches/` | Source patches for herdr 0.9.5. No config key does what these do |
| `rebuild-patched` | Builds herdr with `patches/` applied and installs it (macOS, Apple silicon) |

## Where the live copy is

These are copies. The live files are in Thomas's vault at
`~/vault/claude-brain/terminal/herdr/`, symlinked from `~/.config/herdr/config.toml` on each
machine. This snapshot was taken on 2026-11-28. Change the vault copy first, then copy it here.

## Install

1. Back up your config, because this replaces it whole:
   `cp ~/.config/herdr/config.toml ~/.config/herdr/config.toml.bak.$(date +%Y%m%d-%H%M%S)`
2. Copy `config.toml` to `~/.config/herdr/config.toml`.
3. Put `status-sprites.sh` somewhere, and change the `tab_bar_right` command in the config
   to that path. The config points at the vault path.
4. Run `herdr server reload-config`.

`status-sprites.sh` needs `jq`. The symbols are Nerd Font glyphs; Ghostty bundles a Nerd
Font, so they work there with no extra font.

## Theme slots

`name = "catppuccin"` selects the base theme, and `[theme.custom]` overrides its slots. Slot
names are catppuccin's, because that is the vocabulary herdr's config uses. Each value has
its reason in a comment beside it. The main ones:

| Slot | Value | Use |
|---|---|---|
| `panel_bg`, `sidebar_bg` | `#372725` | the brown ground, one surface for both |
| `active_row_bg` | `#d4522d` | coral fill on the active space and agent |
| `accent` | `#ef5d32` | coral |
| `text` | `#e8dcb5` | cream |
| `surface_dim` | `#b3a48f` | tan pane borders and dividers |
| `yellow` | `#4a9eff` | agent working, machine connecting |
| `green`, `teal` | `#8cc47a` | agent idle and done, machine online |
| `red` | `#ef5d32` | agent blocked |

`text` is `#e8dcb5`, one step off the Ghostty foreground `#e8dcb4`, on purpose. herdr sends a
colour equal to the terminal's foreground as "default", and Ghostty paints bold default text
in its gold `bold-color`. The offset keeps the sidebar cream.

## Agent status symbols

`status-sprites.sh` replaces herdr's fixed status icons. Working is a blue circle that fills
in three steps. Blocked is a coral `×`, done a green `✓`, idle a green empty circle, and
unknown a muted question mark. herdr runs the script as a `tab_bar_right` command, so it
runs every second even when no client is attached. It prints nothing, so the tab bar stays
empty.

## Patches

The herdr client draws the tab bar, so only the machine that runs the client needs the
patched build. Here, that is neo.

| Patch | Effect |
|---|---|
| `active-tab-cream-label` | the active tab's number is cream on the coral fill, not brown |
| `menu-cream-highlight` | every other coral highlight has cream text too |
| `menu-muted-rows` | menu rows that are not highlighted are muted |
| `machine-status-glyphs` | the machine status dots are Nerd Font circles, to match the agent symbols |
| `local-status-glyph` | the local machine row gets a status icon too |
| `machine-icons` | each machine row shows its own icon; "Local" becomes "local" |
| `small-sprite-icons` | the agent symbols draw one cell wide in Ghostty, the size of the machine dot |

`herdr update` installs the stock binary over the patched one. Run `./rebuild-patched`
after each update, then detach and reattach herdr. It keeps the stock binary as
`~/.local/bin/herdr.stock-<version>`. It needs rustup, `gh` and `jq`, and fetches the Zig
version herdr pins.

The machine icons use Thomas's machine names (workhorse, neo). Change
`endpoint_badge_glyph` in `machine-icons.patch` for yours.
