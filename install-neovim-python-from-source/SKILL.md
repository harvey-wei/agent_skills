---
name: install-neovim-python-from-source
description: Install Neovim from source on Ubuntu, deploy the bundled Neovim template to ~/.config/nvim, and set up a Python-first workflow with Mason, pyright, debugpy, and opencode.nvim. Use this whenever the user wants a source-built Neovim setup, asks to install or repair their Neovim config, wants Python LSP/debugging or OpenCode integration working in Neovim, or reports Neovim Python navigation issues like go-to-definition failing while another editor works.
---

# Install Neovim Python Setup

## Scope

Use this skill when the target state is:

- Neovim built from source on Ubuntu
- The bundled template deployed to `~/.config/nvim`
- Python-first LSP and debugging via Mason
- OpenCode CLI plus `nickjvandyke/opencode.nvim`
- No `avante.nvim`, `clangd`, or `codelldb`
- Reliable Python navigation, including projects that import with `from src...`

This skill ships a template copied from `/home/harveyai/.config/nvim` and corrected for the Python-first target state. Prefer `template/nvim/` over cloning an external config repo.

## Execution Rules

Follow the steps in order. All plugin installation, Mason package installation, and validation must run non-interactively with `nvim --headless`.

- Validate each major step before continuing.
- If a step fails, stop and fix it before continuing.
- Prefer Neovim `stable` unless the user asks for a specific tag.
- Back up any existing `~/.config/nvim` before replacing it.
- Keep Mason tools aligned with the final config.
- Require Node.js >= 20 before installing `pyright`; Ubuntu's old system Node versions can make pyright fail.
- Require `opencode` on `PATH` before validating `opencode.nvim`.
- Never overwrite an existing `~/.zshrc`; use `template/nvim/zshrc` only as a reference unless no `~/.zshrc` exists.

## Step 1: Install Host Dependencies

Install Neovim build prerequisites and runtime tools:

```bash
sudo apt update
sudo apt install -y \
  ninja-build gettext cmake curl build-essential git \
  pkg-config libtool libtool-bin autoconf automake ccache unzip \
  ripgrep fd-find fzf zsh xdg-utils \
  python3 python3-venv python3-pip \
  nodejs npm
```

Install current `fzf`, because Ubuntu 22.04's apt package is too old for `--zsh`:

```bash
FZF_VERSION=$(curl -s "https://api.github.com/repos/junegunn/fzf/releases/latest" | grep -Po '"tag_name": "\K[^"]*')
curl -Lo fzf.tar.gz "https://github.com/junegunn/fzf/releases/download/${FZF_VERSION}/fzf-${FZF_VERSION#v}-linux_amd64.tar.gz"
tar xf fzf.tar.gz fzf
sudo install fzf /usr/local/bin/fzf
rm -f fzf fzf.tar.gz
fzf --version
```

Install `lazygit` separately:

```bash
LAZYGIT_VERSION=$(curl -s "https://api.github.com/repos/jesseduffield/lazygit/releases/latest" | grep -Po '"tag_name": "v\K[^"]*')
curl -Lo lazygit.tar.gz "https://github.com/jesseduffield/lazygit/releases/latest/download/lazygit_${LAZYGIT_VERSION}_Linux_x86_64.tar.gz"
tar xf lazygit.tar.gz lazygit
sudo install lazygit /usr/local/bin
rm -f lazygit lazygit.tar.gz
lazygit --version
```

Install the OpenCode CLI using the official installer if `opencode` is not already available:

```bash
if ! command -v opencode >/dev/null 2>&1; then
  curl -fsSL https://opencode.ai/install | bash
fi
export PATH="$HOME/.opencode/bin:$PATH"
opencode --version
```

Ensure Node.js 20+ is active before Mason installs pyright:

```bash
export NVM_DIR="${NVM_DIR:-/usr/local/nvm}"
. "$NVM_DIR/nvm.sh"
nvm install 20
nvm alias default 20
node --version
```

## Step 2: Build And Install Neovim

```bash
mkdir -p ~/src
cd ~/src
git clone https://github.com/neovim/neovim.git
cd neovim
git checkout stable
make CMAKE_BUILD_TYPE=RelWithDebInfo
./build/bin/nvim --version
sudo make install
which nvim
nvim --version
```

Success criteria:

- `./build/bin/nvim --version` prints before install.
- `which nvim` resolves to `/usr/local/bin/nvim`.

If the build fails, verify host dependencies, inspect `build/CMakeFiles/CMakeError.log`, and retry with `make CMAKE_BUILD_TYPE=RelWithDebInfo -j1` on low-memory machines.

## Step 3: Deploy The Bundled Template

Use the skill directory containing this `SKILL.md`:

```bash
TEMPLATE_DIR="<skill-dir>/template/nvim"
STAGING_DIR=$(mktemp -d)
cp -r "$TEMPLATE_DIR"/. "$STAGING_DIR"
mv ~/.config/nvim ~/.config/nvim.bak.$(date +%Y%m%d-%H%M%S) 2>/dev/null || true
mkdir -p ~/.config
cp -r "$STAGING_DIR" ~/.config/nvim
rm -rf "$STAGING_DIR"
```

Do not replace an existing `~/.zshrc`. If `~/.zshrc` does not exist and oh-my-zsh is installed, copying `~/.config/nvim/zshrc` to `~/.zshrc` is acceptable. Otherwise only suggest specific additions from the template.

## Step 4: Verify Template Expectations

Before launching Neovim, inspect the deployed config:

- `init.lua` appends `stdpath("data") .. "/mason/bin"` to `PATH`.
- `lua/plugins/lspconfig.lua` ensures `lua_ls` and `pyright`, configures pyright, and does not configure `pylsp` or `clangd`.
- Pyright settings include `python.analysis.extraPaths` with at least `"."`.
- `lua/plugins/debug.lua` has `ensure_installed = { 'python', 'bash' }` and keeps interpreter selection order: project `venv` / `.venv`, then `CONDA_PREFIX`, then `VIRTUAL_ENV`, then Mason `debugpy`.
- `lua/plugins/treesitter.lua` does not force-install `c`, `cpp`, or `cuda`.
- `lua/plugins/opencode.lua` installs `nickjvandyke/opencode.nvim` with `version = "*"`, enables `snacks.input` and `snacks.picker` integration, and keeps OpenCode mappings under `<leader>O` to avoid conflicting with Claude Code mappings under `<leader>a` and native `<C-a>` / `<C-x>`.
- Do not add `avante.nvim`, `clangd`, `codelldb`, or Treesitter parsers for `c`, `cpp`, or `cuda`.

Expected pyright core:

```lua
ensure_installed = {
  "lua_ls",
  "pyright",
}

python = {
  analysis = {
    autoSearchPaths = true,
    useLibraryCodeForTypes = true,
    diagnosticMode = "workspace",
    typeCheckingMode = "basic",
    extraPaths = {
      ".",
      "src",
      "infotok",
    },
  },
}
```

Only `"."` is universally useful. Keep or adjust `"src"` and `"infotok"` based on the target repositories.

## Step 5: Install Plugins And Mason Packages

Restore Lazy plugins:

```bash
nvim --headless "+Lazy! restore" +qa
```

If the lockfile is stale or missing:

```bash
nvim --headless "+Lazy! sync" +qa
```

Install Mason packages with a Lua script, because `:MasonInstall` does not exit cleanly in headless mode:

```bash
cat > /tmp/mason_install.lua << 'MASON_EOF'
local packages = { "lua-language-server", "pyright", "debugpy", "bash-debug-adapter" }
local registry = require("mason-registry")

registry.refresh(function()
  local remaining = #packages
  for _, name in ipairs(packages) do
    local ok, pkg = pcall(registry.get_package, name)
    if not ok then
      print("ERROR: package not found: " .. name)
      remaining = remaining - 1
    elseif pkg:is_installed() then
      print("SKIP: " .. name .. " already installed")
      remaining = remaining - 1
    else
      print("INSTALLING: " .. name)
      pkg:install()
      pkg:on("install:success", function()
        print("OK: " .. name)
        remaining = remaining - 1
        if remaining == 0 then print("ALL DONE"); vim.cmd("qa!") end
      end)
      pkg:on("install:failed", function()
        print("FAIL: " .. name)
        remaining = remaining - 1
        if remaining == 0 then print("ALL DONE (with errors)"); vim.cmd("qa!") end
      end)
    end
  end
  if remaining == 0 then print("ALL ALREADY INSTALLED"); vim.cmd("qa!") end
end)
MASON_EOF

nvim --headless -c "luafile /tmp/mason_install.lua"
rm -f /tmp/mason_install.lua
```

If Mason reports a stale lockfile:

```bash
rm -f ~/.local/share/nvim/mason/.lockfile
```

Update Treesitter parsers:

```bash
nvim --headless -c "TSUpdateSync" -c "qa!"
```

## Step 6: Validate The Setup

Run system checks:

```bash
nvim --version | head -2
which nvim
rg --version | head -1
fdfind --version || fd --version
lazygit --version 2>&1 | grep -oP 'version=\K[^,]*'
fzf --version
fzf --zsh | head -1
zsh --version
python3 --version
node --version
npm --version
opencode --version
```

Validate Neovim shell:

```bash
nvim --headless -c "echo 'shell=' .. &shell" -c "qa!"
```

Expected: `shell=zsh`.

Validate Mason packages:

```bash
nvim --headless -c "lua vim.defer_fn(function()
  local r = require('mason-registry')
  r.refresh(function()
    print('Mason packages:')
    for _, p in ipairs(r.get_installed_packages()) do print('  ' .. p.name) end
    vim.cmd('qa!')
  end)
end, 1000)"
```

Validate OpenCode integration:

```bash
nvim --headless "+checkhealth opencode" "+write! /tmp/opencode-health.txt" +qa
sed -n '1,120p' /tmp/opencode-health.txt
rm -f /tmp/opencode-health.txt
```

Success criteria: `opencode`, `curl`, `pgrep`, `lsof`, `snacks.input`, and `snacks.picker` all report OK.

Validate pyright attachment:

```bash
echo 'import os' > /tmp/test_lsp.py
nvim --headless /tmp/test_lsp.py -c "lua vim.defer_fn(function()
  local clients = vim.lsp.get_clients({bufnr=0})
  if #clients == 0 then
    print('FAIL: No LSP attached')
  else
    for _, c in ipairs(clients) do
      print('LSP attached: ' .. c.name)
      local s = c.config.settings
      if s and s.python and s.python.analysis then
        print('  extraPaths: ' .. vim.inspect(s.python.analysis.extraPaths))
      end
    end
  end
  vim.cmd('qa!')
end, 5000)"
rm -f /tmp/test_lsp.py
```

Validate Python DAP:

```bash
echo 'x = 1' > /tmp/test_dap.py
nvim --headless /tmp/test_dap.py -c "lua vim.defer_fn(function()
  local dap = require('dap')
  local adapter = dap.adapters.python
  print('DAP adapter [python]: ' .. (adapter and 'configured' or 'NOT configured'))
  local configs = dap.configurations.python
  if configs and #configs > 0 then
    print('DAP configurations: ' .. #configs .. ' found')
    for i, c in ipairs(configs) do print('  [' .. i .. '] ' .. c.name) end
  else
    print('FAIL: no DAP configurations')
  end
  local debugpy = vim.fn.expand('~/.local/share/nvim/mason/packages/debugpy/venv/bin/python')
  print('debugpy exists: ' .. tostring(vim.fn.executable(debugpy) == 1))
  vim.cmd('qa!')
end, 3000)"
rm -f /tmp/test_dap.py
```

Check forbidden tools:

```bash
for pkg in clangd codelldb; do
  test -d ~/.local/share/nvim/mason/packages/$pkg && echo "FAIL: $pkg found" || echo "OK: no $pkg"
done
test -d ~/.local/share/nvim/lazy/avante.nvim && echo "FAIL: avante.nvim found" || echo "OK: no avante.nvim"
for parser in c.so cpp.so cuda.so; do
  test -f ~/.local/share/nvim/lazy/nvim-treesitter/parser/$parser && echo "FAIL: $parser found" || echo "OK: no $parser"
done
```

## Python Navigation Fixes

If another editor can jump to a symbol but Neovim cannot:

1. Open Neovim from the repo root.
2. Confirm pyright is attached with `:LspInfo`.
3. Confirm `python.analysis.extraPaths` contains `"."`.
4. Restart LSP with `:LspRestart`.
5. If imports like `from src...` still fail, add repo-root `pyrightconfig.json`:

```json
{
  "include": ["src"],
  "executionEnvironments": [
    {
      "root": ".",
      "extraPaths": ["."]
    }
  ]
}
```

If the repo uses `src` as a package, adding `src/__init__.py` can make resolution more reliable.

## Troubleshooting

- `pyright` exits immediately: activate Node.js 20+ through nvm and reinstall pyright through Mason.
- Python LSP uses the wrong interpreter: create a project `venv` or `.venv`, then restart Neovim.
- `Telescope live_grep` fails: install `ripgrep`.
- `fzf --zsh` fails: install current fzf from GitHub, not Ubuntu 22.04 apt.
- `fd` is missing on Ubuntu: install `fd-find` and symlink `fdfind` to `~/.local/bin/fd`.
- Root shell command text has a background color: remove `root` from `ZSH_HIGHLIGHT_HIGHLIGHTERS` in `~/.zshrc`; place style overrides after `source $ZSH/oh-my-zsh.sh`.

## Minimal Checklist

```text
Progress:
- [ ] Host dependencies installed, including node >= 20, lazygit, and fzf v0.48+
- [ ] opencode CLI installed and available on PATH
- [ ] Neovim built from source and ./build/bin/nvim --version works
- [ ] Neovim installed to /usr/local/bin/nvim
- [ ] Bundled template copied to ~/.config/nvim
- [ ] lspconfig.lua uses pyright with extraPaths containing "."
- [ ] debug.lua keeps python/bash DAP setup with no delve/codelldb
- [ ] No avante.nvim, clangd, or codelldb remains configured
- [ ] No c/cpp/cuda Treesitter parsers installed
- [ ] opencode.nvim is present in the bundled template and uses <leader>O mappings
- [ ] Lazy restore completed headlessly
- [ ] Mason installed pyright, debugpy, lua-language-server, bash-debug-adapter headlessly
- [ ] TSUpdateSync completed headlessly
- [ ] nvim --headless shell check returns zsh
- [ ] :checkhealth opencode passes
- [ ] nvim --headless pyright attaches to .py file with correct extraPaths
- [ ] nvim --headless DAP adapter configured with debugpy
- [ ] fzf --zsh works without "unknown option" error
```
