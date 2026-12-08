-- Masks secret values in .env files (buffers and Telescope previews) so keys
-- stay visible while values stay hidden on stream until explicitly revealed.
local env_patterns = {
	".env*",
	"*.env",
	"wrangler.toml",
	".dev.vars",
}

return {
	"laytan/cloak.nvim",
	-- Load eagerly so `nvim .env` and Telescope previews are cloaked from the first frame
	lazy = false,
	keys = {
		{ "<leader>tc", "<cmd>CloakToggle<cr>", desc = "Toggle .env cloak" },
		{ "<leader>tp", "<cmd>CloakPreviewLine<cr>", desc = "Peek cloaked line" },
	},
	opts = {
		enabled = true,
		cloak_character = "*",
		highlight_group = "Comment",
		cloak_telescope = true,
		-- Re-cloak automatically when leaving a buffer after uncloaking
		cloak_on_leave = true,
		patterns = {
			{
				file_pattern = env_patterns,
				cloak_pattern = "=.+",
			},
		},
	},
	config = function(_, opts)
		require("cloak").setup(opts)

		-- cloak.nvim only disables nvim-cmp; disable blink.cmp in .env buffers too
		-- so secret values are never surfaced in completion popups.
		vim.api.nvim_create_autocmd({ "BufReadPre", "BufNewFile", "BufEnter" }, {
			group = vim.api.nvim_create_augroup("cloak_disable_completion", { clear = true }),
			pattern = env_patterns,
			callback = function(ev)
				vim.b[ev.buf].completion = false
			end,
		})
	end,
}
