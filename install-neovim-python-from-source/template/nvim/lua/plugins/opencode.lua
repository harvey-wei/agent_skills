return {
	{
		"nickjvandyke/opencode.nvim",
		version = "*",
		dependencies = {
			{
				"folke/snacks.nvim",
				optional = true,
				opts = {
					input = {},
					picker = {
						actions = {
							opencode_send = function(...)
								return require("opencode").snacks_picker_send(...)
							end,
						},
						win = {
							input = {
								keys = {
									["<a-a>"] = { "opencode_send", mode = { "n", "i" } },
								},
							},
						},
					},
				},
			},
		},
		config = function()
			vim.g.opencode_opts = {}
			vim.o.autoread = true

			vim.keymap.set({ "n", "x" }, "<leader>Oa", function()
				require("opencode").ask("@this: ", { submit = true })
			end, { desc = "Ask opencode" })

			vim.keymap.set({ "n", "x" }, "<leader>Ox", function()
				require("opencode").select()
			end, { desc = "Execute opencode action" })

			vim.keymap.set({ "n", "t" }, "<leader>Ot", function()
				require("opencode").toggle()
			end, { desc = "Toggle opencode" })

			vim.keymap.set({ "n", "x" }, "<leader>Os", function()
				return require("opencode").operator("@this ")
			end, { desc = "Add range to opencode", expr = true })

			vim.keymap.set("n", "<leader>Ol", function()
				return require("opencode").operator("@this ") .. "_"
			end, { desc = "Add line to opencode", expr = true })

			vim.keymap.set("n", "<leader>Ou", function()
				require("opencode").command("session.half.page.up")
			end, { desc = "Scroll opencode up" })

			vim.keymap.set("n", "<leader>Od", function()
				require("opencode").command("session.half.page.down")
			end, { desc = "Scroll opencode down" })
		end,
	},
}
