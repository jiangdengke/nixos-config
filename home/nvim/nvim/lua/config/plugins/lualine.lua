-- ===
-- === 底部状态栏（Catppuccin Mocha Teal Bubbles 样式）
-- ===

return {
	'nvim-lualine/lualine.nvim',
	dependencies = {
		'kyazdani42/nvim-web-devicons', -- 图标
	},
    config = function()
	    -- Bubbles config for lualine (Catppuccin Mocha Teal)
-- Author: lokesh-krishna
-- MIT license, see LICENSE for more details.

-- stylua: ignore
local colors = {
  teal   = '#94e2d5',
  blue   = '#89b4fa',
  mauve  = '#cba6f7',
  red    = '#f38ba8',
  crust  = '#11111b',
  base   = '#1e1e2e',
  surface = '#313244',
  text   = '#cdd6f4',
}

local bubbles_theme = {
  normal = {
    a = { fg = colors.crust, bg = colors.teal },
    b = { fg = colors.text, bg = colors.surface },
    c = { fg = colors.text },
  },

  insert = { a = { fg = colors.crust, bg = colors.blue } },
  visual = { a = { fg = colors.crust, bg = colors.mauve } },
  replace = { a = { fg = colors.crust, bg = colors.red } },

  inactive = {
    a = { fg = colors.text, bg = colors.base },
    b = { fg = colors.text, bg = colors.base },
    c = { fg = colors.text },
  },
}

require('lualine').setup {
  options = {
    theme = bubbles_theme,
    component_separators = '',
    section_separators = { left = '', right = '' },
  },
  sections = {
    lualine_a = { { 'mode', separator = { left = '' }, right_padding = 2 } },
    lualine_b = { 'filename', 'branch' },
    lualine_c = {
      '%=', --[[ add your center compoentnts here in place of this comment ]]
    },
    lualine_x = {},
    lualine_y = { 'filetype', 'progress' },
    lualine_z = {
      { 'location', separator = { right = '' }, left_padding = 2 },
    },
  },
  inactive_sections = {
    lualine_a = { 'filename' },
    lualine_b = {},
    lualine_c = {},
    lualine_x = {},
    lualine_y = {},
    lualine_z = { 'location' },
  },
  tabline = {},
  extensions = {},
}
end
}
