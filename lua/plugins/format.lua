local function too_large(bufnr)
	local size = vim.fn.getfsize(vim.api.nvim_buf_get_name(bufnr))
	return size > 100 * 1024 or size == -2
end

return {
	"stevearc/conform.nvim",
	event = "BufWritePre",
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
		format_on_save = function(bufnr)
			if too_large(bufnr) then
				return nil
			end
			-- Pint (PHP-CS-Fixer) and blade-formatter (Node) can exceed 1s on cold runs
			local ft = vim.bo[bufnr].filetype
			local timeout_ms = (ft == "php" or ft == "blade") and 3000 or 1000
			-- C# has no conform formatter on purpose: Roslyn (easy_dotnet) formats it like Visual Studio
			return { timeout_ms = timeout_ms, lsp_format = "fallback" }
		end,
	},
}
