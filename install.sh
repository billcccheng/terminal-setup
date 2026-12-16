#!/usr/bin/env bash
# Install this terminal setup (vim, tmux, starship, ghostty, zsh) on macOS.
# Safe to re-run: existing config files are backed up to <file>.bak.<timestamp>
# and plugin repos that are already cloned are skipped.
set -euo pipefail

REPO="$(cd "$(dirname "$0")" && pwd)"
STAMP="$(date +%Y%m%d%H%M%S)"

log() { printf '\033[1;32m==>\033[0m %s\n' "$*"; }

# Copy a file into place, backing up anything different that's already there.
install_file() {
  local src="$1" dest="$2"
  mkdir -p "$(dirname "$dest")"
  if [ -e "$dest" ] && ! cmp -s "$src" "$dest"; then
    mv "$dest" "$dest.bak.$STAMP"
    log "Backed up $dest -> $dest.bak.$STAMP"
  fi
  cp "$src" "$dest"
}

clone() {
  local url="$1" dest="$2"
  [ -d "$dest" ] || git clone --depth 1 "$url" "$dest"
}

# Append a line to ~/.zshrc only if it isn't there yet.
zshrc_add() {
  touch ~/.zshrc
  grep -qxF "$1" ~/.zshrc || echo "$1" >> ~/.zshrc
}

# --- Packages -----------------------------------------------------------------
if command -v brew >/dev/null 2>&1; then
  log "Installing packages with Homebrew"
  brew install tmux starship fzf zsh-autosuggestions reattach-to-user-namespace
  brew install --cask ghostty font-jetbrains-mono-nerd-font || true
else
  log "Homebrew not found; install tmux, starship, fzf, zsh-autosuggestions and a Nerd Font manually"
fi

# --- Configs ------------------------------------------------------------------
log "Installing config files"
install_file "$REPO/tmux/.tmux.conf"           ~/.tmux.conf
install_file "$REPO/ghostty/config"            ~/.config/ghostty/config
install_file "$REPO/ghostty/themes/Warm Matrix" ~/.config/ghostty/themes/"Warm Matrix"
install_file "$REPO/vim/.vimrc"                ~/.vimrc
install_file "$REPO/vim/colors/monokai.vim"    ~/.vim/colors/monokai.vim
install_file "$REPO/vim/colors/molokai.vim"    ~/.vim/colors/molokai.vim

# --- Starship: tokyo-night preset + my tweaks -------------------------------------
log "Generating starship.toml from the tokyo-night preset"
if command -v starship >/dev/null 2>&1; then
  tmpdir="$(mktemp -d)"
  starship preset tokyo-night -o "$tmpdir/starship.toml"
  "$REPO/starship/customize.sh" "$tmpdir/starship.toml"
  install_file "$tmpdir/starship.toml" ~/.config/starship.toml
  rm -rf "$tmpdir"
else
  log "starship not found; skipping prompt config"
fi

# --- tmux plugins (TPM installs the rest from .tmux.conf) ----------------------
log "Installing TPM and tmux plugins"
clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
~/.tmux/plugins/tpm/bin/install_plugins || log "Run 'prefix + I' inside tmux to install plugins"

# --- vim plugins --------------------------------------------------------------
log "Installing vim plugins"
mkdir -p ~/.vim/autoload ~/.vim/bundle ~/.vim/session
[ -f ~/.vim/autoload/pathogen.vim ] || curl -LSso ~/.vim/autoload/pathogen.vim https://tpo.pe/pathogen.vim
for repo in \
  VundleVim/Vundle.vim \
  scrooloose/nerdtree jistr/vim-nerdtree-tabs scrooloose/nerdcommenter \
  itchyny/lightline.vim tpope/vim-fugitive mattn/emmet-vim jiangmiao/auto-pairs tpope/vim-surround \
  ryanoasis/vim-devicons \
  othree/yajs.vim kh3phr3n/python-syntax leafgarland/typescript-vim mxw/vim-jsx \
  dense-analysis/ale jparise/vim-graphql ekalinin/Dockerfile.vim \
  garbas/vim-snipmate honza/vim-snippets MarcWeber/vim-addon-mw-utils tomtom/tlib_vim
do
  clone "https://github.com/$repo.git" ~/.vim/bundle/"${repo#*/}"
done

# --- zsh ----------------------------------------------------------------------
log "Updating ~/.zshrc"
zshrc_add '[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh'
zshrc_add 'source $(brew --prefix)/share/zsh-autosuggestions/zsh-autosuggestions.zsh'
zshrc_add 'eval "$(starship init zsh)"'
if command -v brew >/dev/null 2>&1 && [ ! -f ~/.fzf.zsh ]; then
  "$(brew --prefix)/opt/fzf/install" --key-bindings --completion --no-update-rc --no-bash --no-fish
fi

log "Done. Restart Ghostty (or run 'exec zsh') to see the new prompt."
