# kitty-runner.nvim

This neovim plugin allows you to easily send lines from the current buffer to another kitty terminal. I use it mostly as a poor man's REPL, e.g. I start ipython in the kitty terminal and send buffer lines to it.

This plugin is inspired by and heavily borrows from [vim-kitty-runner](https://github.com/LkeMitchll/vim-kitty-runner).

If you run into trouble using the plugin or have suggestions for improvements, do open an issue! :)

# Functionality

The plugin implements the following commands:
- `:KittyOpenRunner`: Open a new kitty terminal (called a runner in the context of this plugin)
- `:KittySendLines`: Send the line at the current cursor position or the lines of current visual selection
- `:KittyRunCommand`: Prompt for a command and send it
- `:KittyReRunCommand`: Send the last command
- `:KittyClearRunner`: Clear the runner's screen
- `:KittyKillRunner`: Kill the runner

By default a number of keymaps are created (see below to turn this off):
- `<leader>to`: `:KittyOpenRunner`
- `<leader>tr`: `:KittyRunCommand`
- `<leader>ts`: `:KittySendLines`
- `<leader>tc`: `:KittyClearRunner`
- `<leader>tk`: `:KittyKillRunner`
- `<leader>tl`: `:KittyReRunCommand`

## Installation

With packer:

```lua
use {
  "rlav440/kitty-runner.nvim",
  config = function()
    require("kitty-runner").setup()
  end
}
```

## Requirements

The runner is a kitty window in the same tab as nvim, driven through kitty remote control. kitty.conf needs:

```conf
allow_remote_control yes
enabled_layouts splits
```

Each nvim owns its own runner, tracked by kitty window id, so several nvim instances can run side by side. The runner opens as a bar across the full width of the bottom of the tab.

## Configuration

```lua
require("kitty-runner").setup({
  -- use default keymaps:
  use_keymaps = true,
  -- fraction of the tab height taken by the runner bar:
  runner_height = 0.2,
})
```
