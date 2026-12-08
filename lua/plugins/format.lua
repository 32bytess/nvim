return {
	"stevearc/conform.nvim",
	cmd = { "ConformInfo" },
	opts = {
		formatters_by_ft = {
			lua = { "stylua" },
			python = { "ruff_format" },
			-- Laravel Pint (vendor/bin/pint) — the style Laravel ships with
			php = { "pint" },
			blade = { "blade-formatter" },
			sh = { "shfmt" },
			bash = { "shfmt" },
			dart = { "dart_format" },
			go = { "goimports", "gofmt" },
			sql = { "sql_formatter" },
			javascript = { "oxfmt" },
			javascriptreact = { "oxfmt" },
			typescript = { "oxfmt" },
			typescriptreact = { "oxfmt" },
			json = { "oxfmt" },
			jsonc = { "oxfmt" },
			json5 = { "oxfmt" },
			css = { "oxfmt" },
			scss = { "oxfmt" },
			less = { "oxfmt" },
			html = { "oxfmt" },
			markdown = { "oxfmt" },
			["markdown.mdx"] = { "oxfmt" },
			mdx = { "oxfmt" },
			yaml = { "oxfmt" },
			toml = { "oxfmt" },
			graphql = { "oxfmt" },
			vue = { "oxfmt" },
			svelte = { "oxfmt" },
			astro = { "oxfmt" },
			handlebars = { "oxfmt" },
		},
		formatters = {
			-- postgresql dialect: the default "sql" one rejects $1-style placeholders (sqlc queries)
			sql_formatter = { prepend_args = { "-l", "postgresql" } },
		},
		-- C# has no conform formatter on purpose: Roslyn (easy_dotnet) formats it like Visual Studio
	},
}
