---
name: setup-zsh-terminal
description: Set up a modern terminal with zsh, oh-my-zsh, powerlevel10k theme, fzf, ripgrep, Node.js via nvm, and Gogh color schemes. Use when the user wants to install zsh, configure oh-my-zsh, set up powerlevel10k, install fzf/ripgrep, install terminal themes, customize their shell, fix tmux stripping prompt or terminal colors, enable truecolor, or mentions terminal beautification, shell setup, or zsh configuration.
---

# Setup Zsh Terminal

Set up or repair a modern Ubuntu/Debian terminal environment with zsh, oh-my-zsh, powerlevel10k, fzf, ripgrep, nvm-managed Node.js, terminal fonts, and optional Gogh themes.

For plugin descriptions, p10k tips, Gogh recommendations, and reference links, read [references.md](references.md).

## Assumptions

- Target Debian/Ubuntu-based systems that use `apt`.
- Require `curl` and `git`.
- Require Node.js >= 20 for tools such as Mason-installed `pyright`; Ubuntu system Node is often too old.
- Require a terminal that can use custom fonts for powerlevel10k glyphs.
- Prefer non-interactive commands when automating setup.

## Workflow

1. Install zsh and set it as the default shell.
2. Install oh-my-zsh and configure the core `.zshrc`.
3. Install external plugins and their binary dependencies.
4. Install ripgrep and git-installed fzf for shell keybindings.
5. Install nvm and Node.js 20, then source nvm from zsh.
6. Install powerlevel10k and MesloLGS NF fonts.
7. Optionally install Gogh terminal themes.
8. Apply tmux truecolor fixes when prompt colors are flat or monochrome inside tmux.
9. Verify with zsh login/interactivity checks.

## Install Zsh

Install zsh and recover from half-configured package states:

```bash
sudo DEBIAN_FRONTEND=noninteractive apt install -y -o Dpkg::Options::="--force-confnew" zsh
sudo DEBIAN_FRONTEND=noninteractive dpkg --configure --force-confnew zsh-common zsh 2>/dev/null || true
grep -qxF "$(command -v zsh)" /etc/shells || command -v zsh | sudo tee -a /etc/shells
chsh -s "$(command -v zsh)"
```

After `chsh`, tell the user to log out and back in. Verify after re-login with:

```bash
echo "$SHELL"
```

If `chsh` has no effect, add this fallback to `~/.bashrc`:

```bash
if [ -t 1 ] && [ -x "$(command -v zsh)" ]; then
  exec zsh
fi
```

## Install Oh-My-Zsh

Install unattended:

```bash
sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
```

Ensure `.zshrc` contains the standard PATH line:

```zsh
export PATH=$HOME/bin:$HOME/.local/bin:/usr/local/bin:$PATH
```

Use this plugin set:

```zsh
plugins=(
    git
    zsh-autosuggestions
    zsh-syntax-highlighting
    k
    zsh-eza
    zsh-peco-history
    z
)
```

Install `eza` and `peco`:

```bash
sudo apt install -y eza 2>/dev/null || cargo install eza 2>/dev/null || {
  curl -fL https://github.com/eza-community/eza/releases/latest/download/eza_x86_64-unknown-linux-gnu.tar.gz | tar xz -C /usr/local/bin/
}
sudo apt install -y peco 2>/dev/null || {
  curl -fL https://github.com/peco/peco/releases/latest/download/peco_linux_amd64.tar.gz | tar xz --strip-components=1 -C /usr/local/bin/ '*/peco'
}
```

Install external oh-my-zsh plugins:

```bash
[ -d "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-autosuggestions" ] || git clone https://github.com/zsh-users/zsh-autosuggestions "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-autosuggestions"
[ -d "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-syntax-highlighting" ] || git clone https://github.com/zsh-users/zsh-syntax-highlighting "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-syntax-highlighting"
[ -d "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/k" ] || git clone https://github.com/supercrabtree/k "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/k"
[ -d "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-eza" ] || git clone https://github.com/z-shell/zsh-eza "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-eza"
[ -d "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-peco-history" ] || git clone https://github.com/jimeh/zsh-peco-history "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-peco-history"
```

Add syntax-highlighting settings after `plugins=(...)`. Do not include `root`; it uses standout and can add unwanted background colors:

```zsh
ZSH_HIGHLIGHT_HIGHLIGHTERS=(main brackets pattern regexp)
(( ${+ZSH_HIGHLIGHT_STYLES} )) || typeset -A ZSH_HIGHLIGHT_STYLES
ZSH_HIGHLIGHT_STYLES[path]=none
ZSH_HIGHLIGHT_STYLES[path_prefix]=none
```

Add eza aliases after `source $ZSH/oh-my-zsh.sh`:

```zsh
alias ls='eza $eza_params'
alias ll='eza --all --header --long $eza_params'
alias llm='eza --all --header --long --sort=modified $eza_params'
alias la='eza -lbhHigUmuSa'
alias lx='eza -lbhHigUmuSa@'
alias lt='eza --tree $eza_params'
alias tree='eza --tree $eza_params'
```

## Install fzf And ripgrep

Install ripgrep:

```bash
sudo apt-get -y install ripgrep
```

Install fzf from git rather than apt so the install script sets zsh keybindings:

```bash
git clone --depth 1 https://github.com/junegunn/fzf.git ~/.fzf
~/.fzf/install --all --no-bash --no-fish
```

Add after `source $ZSH/oh-my-zsh.sh`:

```zsh
[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh
export FZF_DEFAULT_COMMAND="rg --files --hidden --follow --glob '!.git'"
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_ALT_C_COMMAND="find . -type d -not -path '*/.git/*'"
export FZF_DEFAULT_OPTS="--height 40% --layout=reverse --border"
```

Expected keybindings:

- `Ctrl+R`: fuzzy search command history.
- `Ctrl+T`: fuzzy search files and paste path.
- `Alt+C`: fuzzy search directories and cd.

## Install Node With nvm

Install nvm into `/usr/local/nvm` unless the environment already defines `NVM_DIR`:

```bash
export NVM_DIR="${NVM_DIR:-/usr/local/nvm}"
if [ ! -s "$NVM_DIR/nvm.sh" ]; then
  curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.3/install.sh | NVM_DIR="$NVM_DIR" bash
fi
```

Install Node 20 and set it as default:

```bash
export NVM_DIR="${NVM_DIR:-/usr/local/nvm}"
. "$NVM_DIR/nvm.sh"
nvm install 20
nvm alias default 20
node --version
```

Add at the end of `.zshrc` after oh-my-zsh loads:

```zsh
export NVM_DIR="${NVM_DIR:-/usr/local/nvm}"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
```

Verify:

```bash
zsh -l -c "node --version"
```

## Install Powerlevel10k

Install MesloLGS NF fonts:

```bash
mkdir -p ~/.local/share/fonts
cd ~/.local/share/fonts
curl -fLO https://github.com/romkatv/powerlevel10k-media/raw/master/MesloLGS%20NF%20Regular.ttf
curl -fLO https://github.com/romkatv/powerlevel10k-media/raw/master/MesloLGS%20NF%20Bold.ttf
curl -fLO https://github.com/romkatv/powerlevel10k-media/raw/master/MesloLGS%20NF%20Italic.ttf
curl -fLO https://github.com/romkatv/powerlevel10k-media/raw/master/MesloLGS%20NF%20Bold%20Italic.ttf
fc-cache -f -v
```

Tell the user to configure the terminal emulator font to `MesloLGS NF`.

Install the theme:

```bash
git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes/powerlevel10k"
```

Set the theme:

```zsh
ZSH_THEME="powerlevel10k/powerlevel10k"
```

Add the p10k config loader near the end of `.zshrc`:

```zsh
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh
```

Run the interactive wizard after setup:

```bash
p10k configure
```

## Install Gogh Themes

Interactive:

```bash
bash -c "$(wget -qO- https://git.io/vQgMr)"
```

For Terminator users:

```bash
pip install requests
mkdir -p ~/.config/terminator/plugins
curl -fL https://git.io/v5Zww -o ~/.config/terminator/plugins/terminator-themes.py
```

Then enable `TerminatorThemes` in Terminator preferences and use the right-click `Themes` menu.

Non-interactive specific theme:

```bash
export TERMINAL=terminator
bash -c "$(curl -sLo- https://git.io/vQgMr)" "" <theme-number>
```

## Fix tmux Truecolor

Use this when the prompt is colorful in a normal terminal but flat or one color inside tmux.

Add to `~/.tmux.conf`:

```tmux
set -as terminal-features ",xterm-256color:RGB"
set -as terminal-features ",xterm-kitty:RGB"
set -as terminal-features ",wezterm:RGB"
set -as terminal-features ",alacritty:RGB"
set -ga terminal-overrides ",*256col*:Tc"
set -g default-terminal "screen-256color"
```

Reload with:

```bash
tmux source-file ~/.tmux.conf
```

Restart tmux if existing sessions ignore the change.

Add early in `.zshrc`, before theme config:

```zsh
if [[ -n ${TMUX:-} ]]; then
  export COLORTERM="${COLORTERM:-truecolor}"
fi
```

Verify inside a tmux pane:

```bash
echo "$TERM" "$COLORTERM"
```

Expect a 256-color-style `TERM`, such as `screen-256color`, and `COLORTERM=truecolor`. Optionally run `p10k configure` from inside tmux once.

## Quick Setup Script

Use this as the non-interactive baseline, then ask the user to log out and back in and run `p10k configure`:

```bash
sudo DEBIAN_FRONTEND=noninteractive apt install -y -o Dpkg::Options::="--force-confnew" zsh
sudo DEBIAN_FRONTEND=noninteractive dpkg --configure --force-confnew zsh-common zsh 2>/dev/null || true
grep -qxF "$(command -v zsh)" /etc/shells || command -v zsh | sudo tee -a /etc/shells
chsh -s "$(command -v zsh)"

sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended

sudo apt install -y eza 2>/dev/null || cargo install eza 2>/dev/null || {
  curl -fL https://github.com/eza-community/eza/releases/latest/download/eza_x86_64-unknown-linux-gnu.tar.gz | tar xz -C /usr/local/bin/
}
sudo apt install -y peco 2>/dev/null || {
  curl -fL https://github.com/peco/peco/releases/latest/download/peco_linux_amd64.tar.gz | tar xz --strip-components=1 -C /usr/local/bin/ '*/peco'
}

[ -d "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-autosuggestions" ] || git clone https://github.com/zsh-users/zsh-autosuggestions "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-autosuggestions"
[ -d "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-syntax-highlighting" ] || git clone https://github.com/zsh-users/zsh-syntax-highlighting "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-syntax-highlighting"
[ -d "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/k" ] || git clone https://github.com/supercrabtree/k "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/k"
[ -d "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-eza" ] || git clone https://github.com/z-shell/zsh-eza "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-eza"
[ -d "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-peco-history" ] || git clone https://github.com/jimeh/zsh-peco-history "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-peco-history"

sudo apt-get -y install ripgrep
git clone --depth 1 https://github.com/junegunn/fzf.git ~/.fzf
~/.fzf/install --all --no-bash --no-fish

git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes/powerlevel10k"

mkdir -p ~/.local/share/fonts && cd ~/.local/share/fonts
curl -fLO https://github.com/romkatv/powerlevel10k-media/raw/master/MesloLGS%20NF%20Regular.ttf
curl -fLO https://github.com/romkatv/powerlevel10k-media/raw/master/MesloLGS%20NF%20Bold.ttf
curl -fLO https://github.com/romkatv/powerlevel10k-media/raw/master/MesloLGS%20NF%20Italic.ttf
curl -fLO https://github.com/romkatv/powerlevel10k-media/raw/master/MesloLGS%20NF%20Bold%20Italic.ttf
fc-cache -f -v

export NVM_DIR="${NVM_DIR:-/usr/local/nvm}"
if [ ! -s "$NVM_DIR/nvm.sh" ]; then
  curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.3/install.sh | NVM_DIR="$NVM_DIR" bash
fi
. "$NVM_DIR/nvm.sh"
nvm install 20
nvm alias default 20

sed -i 's|^# export PATH=$HOME/bin:$HOME/.local/bin:/usr/local/bin:$PATH|export PATH=$HOME/bin:$HOME/.local/bin:/usr/local/bin:$PATH|' ~/.zshrc
sed -i 's/^ZSH_THEME=.*/ZSH_THEME="powerlevel10k\/powerlevel10k"/' ~/.zshrc
sed -i '/^plugins=.*/,/)$/c\plugins=(\n    git\n    zsh-autosuggestions\n    zsh-syntax-highlighting\n    k\n    zsh-eza\n    zsh-peco-history\n    z\n)' ~/.zshrc

sed -i '1i\# Enable Powerlevel10k instant prompt.\nif [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then\n  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"\nfi\n' ~/.zshrc

cat >> ~/.zshrc << 'ZSHRC_APPEND'

ZSH_HIGHLIGHT_HIGHLIGHTERS=(main brackets pattern regexp)
(( ${+ZSH_HIGHLIGHT_STYLES} )) || typeset -A ZSH_HIGHLIGHT_STYLES
ZSH_HIGHLIGHT_STYLES[path]=none
ZSH_HIGHLIGHT_STYLES[path_prefix]=none

alias ls='eza $eza_params'
alias ll='eza --all --header --long $eza_params'
alias llm='eza --all --header --long --sort=modified $eza_params'
alias la='eza -lbhHigUmuSa'
alias lx='eza -lbhHigUmuSa@'
alias lt='eza --tree $eza_params'
alias tree='eza --tree $eza_params'

[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh
export FZF_DEFAULT_COMMAND="rg --files --hidden --follow --glob '!.git'"
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_ALT_C_COMMAND="find . -type d -not -path '*/.git/*'"
export FZF_DEFAULT_OPTS="--height 40% --layout=reverse --border"

export NVM_DIR="${NVM_DIR:-/usr/local/nvm}"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"

[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh
ZSHRC_APPEND
```

## Verify

Run:

```bash
zsh -ic 'echo "SHELL=$SHELL"; echo "ZSH_THEME=$ZSH_THEME"'
zsh -l -c "node --version"
```

Success criteria:

- `ZSH_THEME` prints `powerlevel10k/powerlevel10k`.
- `node --version` prints `v20.x.x` or newer.
- Prompt displays p10k segments and icons after terminal font selection.
- fzf keybindings work in zsh.

## Troubleshooting

| Issue | Fix |
|-------|-----|
| `apt install zsh` hangs on config file prompt | Run `sudo DEBIAN_FRONTEND=noninteractive dpkg --configure --force-confnew zsh-common zsh` |
| `chsh` has no effect | Add the `exec zsh` fallback to `~/.bashrc` |
| Icons/glyphs broken | Set the terminal font to `MesloLGS NF` |
| `p10k configure` not found | Run `source ~/.zshrc` or start a new zsh session |
| Gogh script fails | Install `dconf-cli` with `sudo apt install -y dconf-cli` |
| Commands have background color as root | Remove `root` from `ZSH_HIGHLIGHT_HIGHLIGHTERS` |
| `pyright` exits with code 0 immediately | Ensure nvm is sourced in `.zshrc` and `nvm alias default 20` has run |
| Prompt colorful outside tmux but flat inside tmux | Configure tmux RGB passthrough and export `COLORTERM=truecolor` under `TMUX` |
