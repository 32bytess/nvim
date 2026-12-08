return {
	"zbirenbaum/copilot.lua",
	cmd = "Copilot",
	event = "InsertEnter",
	opts = {
		suggestion = {
			enabled = true,
			auto_trigger = true,
			trigger_on_accept = false,
			keymap = {
				accept = "<Tab>",
				accept_line = "<S-Tab>",
				accept_word = "<C-l>",
				dismiss = "<C-]>",
				next = "<C-n>",
				prev = "<C-p>",
			},
		},
		panel = { enabled = false },
		filetypes = { markdown = true, gitcommit = true, yaml = true },
	},
}
