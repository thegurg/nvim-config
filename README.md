# nvim-config

My Neovim configuration, shared between NixOS and Arch.

- `init.lua` - core config (LSP, completion, UI, keymaps)
- `lua/plugins.lua` - plugin list (managed with lazy.nvim)
- `cheatsheet.md` - keybinding cheatsheet (`<leader>?`)
- `lazy-lock.json` - pinned plugin versions

## Install

```bash
git clone https://github.com/thegurg/nvim-config ~/.config/nvim
nvim  # lazy.nvim bootstraps and installs everything
```
