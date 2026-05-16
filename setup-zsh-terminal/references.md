# References: Zsh Terminal Setup

Load this reference when the user needs plugin details, example `.zshrc` structure, powerlevel10k segment choices, Gogh theme suggestions, or source links.

## Oh-My-Zsh Plugin Details

### Built-in Plugins

| Plugin | Description |
|--------|-------------|
| `git` | Git aliases and functions such as `gst`, `gco`, and `gp` |
| `z` | Frecency-based directory jumping |
| `sudo` | Press `Esc` twice to prepend `sudo` to the current command |
| `history` | History search aliases |
| `docker` | Docker autocompletions |
| `kubectl` | Kubernetes autocompletions and aliases |
| `npm` | npm autocompletions |
| `python` | Python aliases and virtualenv helpers |

### External Plugins

| Plugin | Repo | Description | Dependency |
|--------|------|-------------|------------|
| `zsh-autosuggestions` | https://github.com/zsh-users/zsh-autosuggestions | Fish-like inline suggestions from history | None |
| `zsh-syntax-highlighting` | https://github.com/zsh-users/zsh-syntax-highlighting | Real-time command syntax highlighting | None |
| `k` | https://github.com/supercrabtree/k | Directory listing with git status indicators per file | None |
| `zsh-eza` | https://github.com/z-shell/zsh-eza | Eza integration and completions for zsh | `eza` |
| `zsh-peco-history` | https://github.com/jimeh/zsh-peco-history | Browse shell history interactively with peco | `peco` |
| `zsh-completions` | https://github.com/zsh-users/zsh-completions | Additional completion definitions | None |

## Sample .zshrc

```zsh
# Enable Powerlevel10k instant prompt. Must stay close to top of ~/.zshrc.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

export PATH=$HOME/bin:$HOME/.local/bin:/usr/local/bin:$PATH
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="powerlevel10k/powerlevel10k"

if [[ -n ${TMUX:-} ]]; then
  export COLORTERM="${COLORTERM:-truecolor}"
fi

plugins=(
    git
    zsh-autosuggestions
    zsh-syntax-highlighting
    k
    zsh-eza
    zsh-peco-history
    z
)

ZSH_HIGHLIGHT_HIGHLIGHTERS=(main brackets pattern regexp)
(( ${+ZSH_HIGHLIGHT_STYLES} )) || typeset -A ZSH_HIGHLIGHT_STYLES
ZSH_HIGHLIGHT_STYLES[path]=none
ZSH_HIGHLIGHT_STYLES[path_prefix]=none

source $ZSH/oh-my-zsh.sh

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
```

## Powerlevel10k Configuration Tips

| Style | Notes |
|-------|-------|
| Lean | Minimal, no background colors on segments |
| Classic | Powerline-style background colors |
| Rainbow | High-contrast colored segments |

Useful p10k segments:

| Segment | Shows |
|---------|-------|
| `dir` | Current directory |
| `vcs` | Git branch, status, stashes |
| `node_version` | Node.js version |
| `python_env` | Python virtualenv |
| `kubecontext` | Kubernetes context |
| `aws` | AWS profile |
| `time` | Current time |
| `battery` | Battery level |
| `ram` | RAM usage |
| `load` | System load |

## Popular Gogh Themes

| Theme | Style |
|-------|-------|
| Dracula | Dark, purple accents |
| Gruvbox Dark | Warm retro dark |
| Nord | Cool blue-grey palette |
| Solarized Dark | Classic dark palette |
| One Dark | Atom editor-inspired |
| Catppuccin Mocha | Pastel dark |
| Tokyo Night | VS Code Tokyo Night port |
| Everforest Dark | Dark green palette |

## Key Links

- Oh-my-zsh: https://github.com/ohmyzsh/ohmyzsh
- Oh-my-zsh plugins list: https://github.com/ohmyzsh/ohmyzsh/wiki/Plugins
- Powerlevel10k: https://github.com/romkatv/powerlevel10k
- Powerlevel10k configuration: https://github.com/romkatv/powerlevel10k#configuration
- Gogh themes: https://github.com/Gogh-Co/Gogh
- Gogh theme previews: https://gogh-co.github.io/Gogh/
- MesloLGS NF font: https://github.com/romkatv/powerlevel10k#meslo-nerd-font-patched-for-powerlevel10k
- Nerd Fonts: https://www.nerdfonts.com/
- Terminator Themes plugin: https://github.com/EliverLara/terminator-themes
- fzf and ripgrep workflow reference: https://dev.to/hayden/optimizing-your-workflow-with-fzf-ripgrep-2eai
- eza: https://github.com/eza-community/eza
- peco: https://github.com/peco/peco
- k: https://github.com/supercrabtree/k
- zsh-eza plugin: https://github.com/z-shell/zsh-eza
- zsh-peco-history plugin: https://github.com/jimeh/zsh-peco-history
- zsh-syntax-highlighting cursor issue: https://github.com/zsh-users/zsh-syntax-highlighting/issues/171
