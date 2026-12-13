vim.lsp.config("lua_ls", {
	cmd = { "lua-language-server" },
	filetypes = { "lua" },
	root_markers = { ".luarc.json", ".luarc.jsonc", ".git" },
	settings = {
		Lua = {
			runtime = { version = "LuaJIT" },
			workspace = { checkThirdParty = false },
			diagnostics = { globals = { "vim", "require", "Laravel" } },
		},
	},
})

vim.lsp.config("bashls", {
	cmd = { "bash-language-server", "start" },
	filetypes = { "bash", "sh" },
	root_markers = { ".git" },
})

vim.lsp.config("pylsp", {
	cmd = { "pylsp" },
	filetypes = { "python" },
	root_markers = { ".git" },
})

-- Intelephense: PHP/Laravel. It understands Composer autoloading, so vendor/
-- classes (Eloquent, facades, framework helpers) resolve out of the box.
vim.lsp.config("intelephense", {
	cmd = { "intelephense", "--stdio" },
	filetypes = { "php" },
	root_markers = { "composer.json", "composer.lock", ".git" },
	settings = {
		intelephense = {
			telemetry = { enabled = false },
			-- laravel.nvim writes a generated doc-block file into vendor/; the
			-- default 1 MB cap is too small to index it.
			files = { maxSize = 2000000 },
			completion = { insertUseDeclaration = true },
		},
	},
})

vim.lsp.config("gopls", {
	cmd = { "gopls" },
	filetypes = { "go", "gomod", "gowork", "gotmpl" },
	root_markers = { "go.work", "go.mod", ".git" },
	-- Neovim does not advertise file watching on Linux, so gopls never sees files
	-- written outside the editor (sqlc generate, go generate) until a restart.
	capabilities = {
		workspace = {
			didChangeWatchedFiles = { dynamicRegistration = true },
		},
	},
	settings = {
		gopls = {
			completeUnimported = true,
			staticcheck = true,
			analyses = { unusedparams = true, shadow = true },
			hints = { parameterNames = true, assignVariableTypes = true },
		},
	},
})

vim.lsp.config("vtsls", {
	cmd = { "vtsls", "--stdio" },
	filetypes = {
		"javascript",
		"javascriptreact",
		"javascript.jsx",
		"typescript",
		"typescriptreact",
		"typescript.tsx",
	},
	root_markers = { "tsconfig.json", "jsconfig.json", "package.json", ".git" },
	settings = {
		complete_function_calls = true,
		vtsls = {
			enableMoveToFileCodeAction = true,
			autoUseWorkspaceTsdk = true,
			experimental = {
				maxInlayHintLength = 30,
				completion = {
					enableServerSideFuzzyMatch = true,
				},
			},
		},
		typescript = {
			updateImportsOnFileMove = { enabled = "always" },
			suggest = { completeFunctionCalls = true },
			inlayHints = {
				enumMemberValues = { enabled = true },
				functionLikeReturnTypes = { enabled = true },
				parameterNames = { enabled = "literals" },
				parameterTypes = { enabled = true },
				propertyDeclarationTypes = { enabled = true },
				variableTypes = { enabled = false },
			},
		},
		javascript = {
			updateImportsOnFileMove = { enabled = "always" },
			suggest = { completeFunctionCalls = true },
			inlayHints = {
				enumMemberValues = { enabled = true },
				functionLikeReturnTypes = { enabled = true },
				parameterNames = { enabled = "literals" },
				parameterTypes = { enabled = true },
				propertyDeclarationTypes = { enabled = true },
				variableTypes = { enabled = false },
			},
		},
	},
})

-- ESLint LSP: only attaches in projects that have an ESLint config file.
vim.lsp.config("eslint", {
	cmd = { "vscode-eslint-language-server", "--stdio" },
	filetypes = {
		"javascript",
		"javascriptreact",
		"javascript.jsx",
		"typescript",
		"typescriptreact",
		"typescript.tsx",
	},
	workspace_required = true,
	root_markers = {
		"eslint.config.js",
		"eslint.config.mjs",
		"eslint.config.cjs",
		"eslint.config.ts",
		"eslint.config.mts",
		"eslint.config.cts",
		".eslintrc",
		".eslintrc.js",
		".eslintrc.cjs",
		".eslintrc.yaml",
		".eslintrc.yml",
		".eslintrc.json",
	},
	before_init = function(_, config)
		local root_dir = config.root_dir
		if root_dir then
			config.settings = config.settings or {}
			config.settings.workspaceFolder = {
				uri = root_dir,
				name = vim.fn.fnamemodify(root_dir, ":t"),
			}
			local flat_configs = {
				"eslint.config.js",
				"eslint.config.mjs",
				"eslint.config.cjs",
				"eslint.config.ts",
				"eslint.config.mts",
				"eslint.config.cts",
			}
			for _, fname in ipairs(flat_configs) do
				if vim.uv.fs_stat(root_dir .. "/" .. fname) then
					config.settings.experimental = config.settings.experimental or {}
					config.settings.experimental.useFlatConfig = true
					break
				end
			end
		end
	end,
	settings = {
		validate = "on",
		packageManager = vim.NIL,
		useESLintClass = false,
		experimental = { useFlatConfig = false },
		codeActionOnSave = { enable = false, mode = "all" },
		format = false, -- oxfmt handles formatting via conform.nvim
		quiet = false,
		onIgnoredFiles = "off",
		rulesCustomizations = {},
		run = "onType",
		problems = { shortenToSingleLine = false },
		nodePath = "",
		workingDirectory = { mode = "location" },
		codeAction = {
			disableRuleComment = { enable = true, location = "separateLine" },
			showDocumentation = { enable = true },
		},
	},
	handlers = {
		["eslint/openDoc"] = function(_, result)
			if result then
				vim.ui.open(result.url)
			end
			return {}
		end,
		["eslint/confirmESLintExecution"] = function()
			return 4 -- approved
		end,
		["eslint/probeFailed"] = function()
			vim.notify("[lsp] ESLint probe failed.", vim.log.levels.WARN)
			return {}
		end,
		["eslint/noLibrary"] = function()
			vim.notify("[lsp] Unable to find ESLint library.", vim.log.levels.WARN)
			return {}
		end,
	},
})

-- Tailwind CSS LSP: attaches for v3 (tailwind.config.*) and v4 ("tailwindcss" in package.json).
vim.lsp.config("tailwindcss", {
	cmd = { "tailwindcss-language-server", "--stdio" },
	filetypes = {
		"html",
		"css",
		"scss",
		"less",
		"javascript",
		"javascriptreact",
		"typescript",
		"typescriptreact",
		"blade",
	},
	root_dir = function(bufnr, on_dir)
		local fname = vim.api.nvim_buf_get_name(bufnr)
		local tw_config = vim.fs.root(fname, {
			"tailwind.config.js",
			"tailwind.config.cjs",
			"tailwind.config.mjs",
			"tailwind.config.ts",
		})
		if tw_config then
			on_dir(tw_config)
			return
		end
		local pkg_root = vim.fs.root(fname, { "package.json" })
		if pkg_root then
			local ok, lines = pcall(vim.fn.readfile, pkg_root .. "/package.json")
			if ok and table.concat(lines, "\n"):find('"tailwindcss"', 1, true) then
				on_dir(pkg_root)
			end
		end
	end,
	settings = {
		tailwindCSS = {
			validate = true,
			classAttributes = { "class", "className", "class:list", "classList", "ngClass" },
			lint = {
				cssConflict = "warning",
				invalidApply = "error",
				invalidScreen = "error",
				invalidVariant = "error",
				invalidConfigPath = "error",
				invalidTailwindDirective = "error",
				recommendedVariantOrder = "warning",
			},
			experimental = {
				classRegex = {
					{ "cva\\(([^)]*)\\)", "[\"'`]([^\"'`]*).*?[\"'`]" },
					{ "cn\\(([^)]*)\\)", "[\"'`]([^\"'`]*).*?[\"'`]" },
					{ "clsx\\(([^)]*)\\)", "[\"'`]([^\"'`]*).*?[\"'`]" },
				},
			},
		},
	},
})

vim.lsp.config("rust_analyzer", {
	cmd = { "rust-analyzer" },
	filetypes = { "rust" },
	root_dir = function(bufnr, on_dir)
		local fname = vim.api.nvim_buf_get_name(bufnr)
		local rust_project = vim.fs.root(fname, { "rust-project.json" })
		if rust_project then
			on_dir(rust_project)
			return
		end
		local cargo_root = vim.fs.root(fname, { "Cargo.toml" })
		if cargo_root then
			-- Prefer an enclosing Cargo workspace root if present
			local workspace_root = cargo_root
			local parent = vim.fs.dirname(cargo_root)
			while parent and parent ~= vim.fs.dirname(parent) do
				local ok, lines = pcall(vim.fn.readfile, parent .. "/Cargo.toml")
				if ok and table.concat(lines, "\n"):find("%[workspace%]") then
					workspace_root = parent
				end
				parent = vim.fs.dirname(parent)
			end
			on_dir(workspace_root)
			return
		end
		local git_root = vim.fs.root(fname, { ".git" })
		if git_root then
			on_dir(git_root)
		end
	end,
	-- Neovim does not advertise file watching on Linux, so rust-analyzer misses
	-- Cargo.toml / build.rs / generated file changes made outside the editor.
	capabilities = {
		workspace = {
			didChangeWatchedFiles = { dynamicRegistration = true },
		},
	},
	settings = {
		["rust-analyzer"] = {
			cargo = {
				allFeatures = true,
				loadOutDirsFromCheck = true,
				buildScripts = { enable = true },
			},
			checkOnSave = true,
			check = {
				command = "clippy",
				extraArgs = { "--no-deps" },
			},
			diagnostics = { enable = true },
			procMacro = { enable = true },
			files = {
				excludeDirs = {
					".direnv",
					".git",
					".github",
					".gitlab",
					"bin",
					"node_modules",
					"target",
					"venv",
					".venv",
				},
			},
			inlayHints = {
				bindingModeHints = { enable = false },
				chainingHints = { enable = true },
				closingBraceHints = { enable = true, minLines = 25 },
				parameterHints = { enable = true },
				typeHints = { enable = true },
			},
		},
	},
})

vim.lsp.config("*", {
	on_attach = require("custom.lsp_attach").on_attach,
})

vim.lsp.enable("lua_ls")
vim.lsp.enable("bashls")
vim.lsp.enable("pylsp")
vim.lsp.enable("gopls")
vim.lsp.enable("intelephense")
vim.lsp.enable("vtsls")
vim.lsp.enable("eslint")
vim.lsp.enable("tailwindcss")
vim.lsp.enable("rust_analyzer")

return {
	{
		"williamboman/mason.nvim",
		build = ":MasonUpdate",
		config = function()
			require("mason").setup()
		end,
	},
	{
		"williamboman/mason-lspconfig.nvim",
		event = "VeryLazy",
		config = function()
			require("mason-lspconfig").setup({
				ensure_installed = {
					"lua_ls",
					"stylua",
					"bashls",
					"pylsp",
					"gopls",
					"intelephense",
					"vtsls",
					"eslint",
					"tailwindcss",
					"rust_analyzer",
				},
			})
		end,
	},
	-- none lsp (formatters,linters)
	{
		"WhoIsSethDaniel/mason-tool-installer.nvim",
		-- event = "VeryLazy",
		dependencies = { "williamboman/mason.nvim" },
		opts = {
			ensure_installed = {
				"shfmt",
				"ruff",
				"flake8",
				"shellcheck",
				"netcoredbg",
				"goimports",
				"sql-formatter",
				"oxfmt",
				"blade-formatter",
			},
		},
	},
	{
		"saghen/blink.cmp",
		dependencies = {
			"saghen/blink.lib",
			"rafamadriz/friendly-snippets",
		},
		build = function()
			require("blink.cmp").build():wait(60000)
		end,
		opts = {
			keymap = {
				preset = "none",
				["<C-j>"] = { "select_next", "fallback" },
				["<C-k>"] = { "select_prev", "fallback" },
				["<CR>"] = { "accept", "fallback" },
				["<C-Space>"] = { "show", "show_documentation", "hide_documentation" },
			},
			completion = { documentation = { auto_show = false } },
			sources = {
				default = { "lsp", "path", "snippets", "buffer" },
				providers = {
					buffer = {
						opts = {
							-- Skip cloaked/.env buffers (where vim.b.completion == false) so
							-- open .env splits never leak secrets into other buffers' popups
							get_bufnrs = function()
								return vim.iter(vim.api.nvim_list_wins())
									:map(function(win)
										return vim.api.nvim_win_get_buf(win)
									end)
									:filter(function(buf)
										return vim.bo[buf].buftype ~= "nofile" and vim.b[buf].completion ~= false
									end)
									:totable()
							end,
						},
					},
				},
			},
			fuzzy = { implementation = "prefer_rust" },
		},
	},
}
