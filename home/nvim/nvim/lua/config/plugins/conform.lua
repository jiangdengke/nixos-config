-- 格式化工具
return {
	"stevearc/conform.nvim",
	-- 我们将使用系统安装的工具
	lazy = true,
	event = { "BufWritePre" },
	cmd = { "ConformInfo" },
	keys = {
		{
			"<leader>f",
			function()
				require("conform").format({ async = true, lsp_format = "fallback" })
			end,
			mode = "",
			desc = "格式化文件",
		},
	},
	opts = {
		-- 配置格式化器
		formatters_by_ft = {
			lua = { "stylua" },
			toml = { "taplo" },
			css = { "prettier" },
			html = { "prettier" },
			json = { "prettier" },
			yaml = { "prettier" },
			markdown = { "prettier" },
			python = { "ruff_format" },
			sh = { "shfmt" },
			bash = { "shfmt" },
			nix = { "nixfmt" },
		},

		-- 保存时自动格式化
		format_on_save = {
			timeout_ms = 2000, -- 增加超时时间
			lsp_format = "fallback",
			async = false,
		},

		-- 明确指定格式化器命令路径
		formatters = {
			-- 使用系统安装的二进制文件
			stylua = {
				command = "stylua",
			},
			shfmt = {
				command = "shfmt",
			},
			nixfmt = {
				command = "nixfmt",
			},
			prettier = {
				command = "prettier",
				prepend_args = { "--config-precedence", "prefer-file" },
			},
			taplo = {
				command = "taplo",
			},
		},

		-- 默认格式化配置
		default_format_opts = {
			timeout_ms = 2000,
			quiet = false,
			lsp_format = "fallback",
		},

		-- 日志等级
		log_level = vim.log.levels.ERROR,

		-- 通知设置
		notify_on_error = true,
		notify_no_formatters = false,
	},
	init = function()
		vim.o.formatexpr = "v:lua.require'conform'.formatexpr()"
	end,
}
