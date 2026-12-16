# terminal-setup

My terminal setup: Ghostty + Starship + tmux (tokyo-night) + vim.

## Install (macOS)

```sh
git clone https://github.com/billcccheng/terminal-setup.git
cd terminal-setup
./install.sh
```

The script:
- installs `tmux`, `starship`, `fzf`, `zsh-autosuggestions`, Ghostty and a Nerd Font with Homebrew
- copies the configs below into place (anything different that's already there is saved as `*.bak.<timestamp>`)
- installs TPM and the tmux plugins, plus the vim plugins
- adds the Starship, fzf and autosuggestions lines to `~/.zshrc`

You can run it again safely.

## Layout

| Repo path | Installed to |
| --- | --- |
| `ghostty/config` | `~/.config/ghostty/config` |
| `ghostty/themes/Warm Matrix` | `~/.config/ghostty/themes/Warm Matrix` (to use it, add `theme = Warm Matrix` to the config) |
| `starship/customize.sh`, `starship/custom.toml` | `~/.config/starship.toml`, built from `starship preset tokyo-night`, then customized |
| `tmux/.tmux.conf` | `~/.tmux.conf` (prefix is `C-f`) |
| `vim/.vimrc`, `vim/colors/*` | `~/.vimrc`, `~/.vim/colors/` |

## Starship prompt

`install.sh` builds the prompt from the official [Tokyo Night preset](https://starship.rs/presets/tokyo-night), then `starship/customize.sh` changes it:
- adds the Python virtualenv segment (settings in `starship/custom.toml`)
- keeps the `❯` prompt character on the same line instead of a new one

If a future preset update breaks one of these edits, the script prints a warning.

## Notes

- The Starship prompt uses Nerd Font icons. If you see boxes, set Ghostty's `font-family` to a Nerd Font.
- To install tmux plugins by hand, open tmux and press `prefix + I`.
- On CentOS: `sudo yum install -y tmux`, and add `alias tmux='tmux -2'` to `.bashrc` for 256 colors.
