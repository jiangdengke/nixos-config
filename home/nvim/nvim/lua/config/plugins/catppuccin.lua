-- Catppuccin Mocha 配色主题（与桌面其余组件保持一致）
return {
  "catppuccin/nvim",
  name = "catppuccin",
  priority = 1000,
  opts = {
    flavour = "mocha",
    integrations = {
      blink_cmp = true,
      flash = true,
      gitsigns = true,
      mini = { enabled = true },
      noice = true,
      notify = true,
      telescope = { enabled = true },
      treesitter = true,
      which_key = true,
    },
  },
}
