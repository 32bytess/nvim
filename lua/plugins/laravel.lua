-- Laravel-aware tooling on top of intelephense: artisan/routes/make pickers,
-- blade + route + config + env completions for blink, smart `gf`, and Eloquent
-- model/column info. No-ops outside a Laravel project.
return {
	"adalessa/laravel.nvim",
	dependencies = {
		"MunifTanjim/nui.nvim",
		"nvim-lua/plenary.nvim",
		"nvim-neotest/nvim-nio",
		"nvim-telescope/telescope.nvim",
	},
	ft = { "php", "blade" },
	event = { "BufEnter composer.json" },
	-- Uses <leader>L* instead of <leader>l* to avoid clashing with Harpoon's <leader>l
	keys = {
		{
			"<leader>Ll",
			function()
				Laravel.pickers.laravel()
			end,
			desc = "Laravel: picker",
		},
		{
			"<leader>La",
			function()
				Laravel.pickers.artisan()
			end,
			desc = "Laravel: artisan",
		},
		{
			"<leader>Lr",
			function()
				Laravel.pickers.routes()
			end,
			desc = "Laravel: routes",
		},
		{
			"<leader>Lm",
			function()
				Laravel.pickers.make()
			end,
			desc = "Laravel: make",
		},
		{
			"<leader>Lc",
			function()
				Laravel.pickers.commands()
			end,
			desc = "Laravel: custom commands",
		},
		{
			"<leader>Lo",
			function()
				Laravel.pickers.resources()
			end,
			desc = "Laravel: resources",
		},
		{
			"<leader>Lt",
			function()
				Laravel.commands.run("actions")
			end,
			desc = "Laravel: code actions",
		},
		{
			"<leader>Lu",
			function()
				Laravel.commands.run("hub")
			end,
			desc = "Laravel: artisan hub",
		},
		{
			"<leader>Lp",
			function()
				Laravel.commands.run("command_center")
			end,
			desc = "Laravel: command center",
		},
		{
			"<leader>Lh",
			function()
				Laravel.run("artisan docs")
			end,
			desc = "Laravel: documentation",
		},
		{
			"<C-g>",
			function()
				Laravel.commands.run("view:finder")
			end,
			ft = { "php", "blade" },
			desc = "Laravel: view finder",
		},
		{
			"gf",
			function()
				if Laravel.app("gf").cursorOnResource() then
					return "<cmd>lua Laravel.commands.run('gf')<cr>"
				end
				return "gf"
			end,
			ft = { "php", "blade" },
			expr = true,
			noremap = true,
			desc = "Laravel: go to resource",
		},
	},
	opts = {
		features = {
			pickers = { provider = "telescope" },
		},
	},
}
