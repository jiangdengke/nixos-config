return {
	"HakonHarnes/img-clip.nvim",
	event = "VeryLazy",
	keys = {
		-- 避开与 yanky.nvim 冲突的 <C-p>
		{ "<leader>ip", "<cmd>PasteImage<cr>", desc = "粘贴剪贴板图片" },
	},
	opts = {
		default = {
			-- 按当前缓冲区动态计算图片保存目录：./<文件名>.assets
			dir_path = function()
				local name = vim.fn.expand("%:t:r")
				return name ~= "" and (name .. ".assets") or "assets"
			end,
			insert_mode_after_paste = false, -- 粘贴图片后不进入插入模式
		},
		filetypes = {
			markdown = {
				url_encode_path = true, ---@type boolean
				template = "![$FILE_NAME_NO_EXT]($FILE_PATH)", -- 图片模板，中括号提示包含文件名
				download_images = false, ---@type boolean
			},
		},
	},
}
