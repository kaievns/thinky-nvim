-- The <leader> chrome layer: pickers, git, LSP actions, Claude.
-- nuclear-option deliberately defines no <leader> maps, so this layer is
-- conflict-free — and each of these is a candidate to migrate into
-- nuclear-option's mappings/ as the layout design matures.
local map = vim.keymap.set

-- pickers (snacks)
map("n", "<leader>f", function() Snacks.picker.smart() end, { desc = "Find files" })
map("n", "<leader>/", function() Snacks.picker.grep() end, { desc = "Grep" })
map("n", "<leader>b", function() Snacks.picker.buffers() end, { desc = "Buffers" })
map("n", "<leader>r", function() Snacks.picker.recent() end, { desc = "Recent files" })
map("n", "<leader>d", function() Snacks.picker.diagnostics() end, { desc = "Diagnostics" })
map("n", "<leader>s", function() Snacks.picker.lsp_symbols() end, { desc = "Symbols" })
map("n", "<leader>h", function() Snacks.picker.help() end, { desc = "Help" })
map("n", "<leader>e", function() Snacks.explorer() end, { desc = "Explorer" })
map("n", "<leader>u", function() Snacks.picker.undo() end, { desc = "Undo history" })

-- git
map("n", "<leader>gg", function() Snacks.lazygit() end, { desc = "LazyGit" })
map("n", "<leader>gl", function() Snacks.picker.git_log() end, { desc = "Git log" })
map("n", "<leader>gb", function() Snacks.picker.git_branches() end, { desc = "Git branches" })
-- git hunks (also on the Alt plane; here as discoverable leader mnemonics)
map("n", "<leader>gs", function() require("gitsigns").stage_hunk() end, { desc = "Stage hunk" })
map("n", "<leader>gr", function() require("gitsigns").reset_hunk() end, { desc = "Reset hunk" })
map("n", "<leader>gn", function() require("gitsigns").nav_hunk("next") end, { desc = "Next hunk" })
map("n", "<leader>gp", function() require("gitsigns").nav_hunk("prev") end, { desc = "Previous hunk" })

-- code (LSP)
map("n", "<leader>cr", vim.lsp.buf.rename, { desc = "Rename symbol" })
map({ "n", "v" }, "<leader>ca", vim.lsp.buf.code_action, { desc = "Code action" })
map({ "n", "v" }, "<leader>cf", function() vim.lsp.buf.format({ async = true }) end, { desc = "Format" })
map("n", "<leader>cd", vim.diagnostic.open_float, { desc = "Line diagnostics" })
map("n", "<leader>cD", function() Snacks.picker.lsp_definitions() end, { desc = "Definitions" })
map("n", "<leader>cR", function() Snacks.picker.lsp_references() end, { desc = "References" })

-- claude code
map("n", "<leader>aa", "<cmd>ClaudeCode<cr>", { desc = "Toggle Claude" })
map("n", "<leader>af", "<cmd>ClaudeCodeFocus<cr>", { desc = "Focus Claude" })
map("n", "<leader>ar", "<cmd>ClaudeCode --resume<cr>", { desc = "Resume Claude session" })
map("n", "<leader>am", "<cmd>ClaudeCodeSelectModel<cr>", { desc = "Select Claude model" })
map("v", "<leader>as", "<cmd>ClaudeCodeSend<cr>", { desc = "Send selection to Claude" })
map("n", "<leader>as", "<cmd>ClaudeCodeAdd %<cr>", { desc = "Add buffer to Claude" })
map("n", "<leader>ay", "<cmd>ClaudeCodeDiffAccept<cr>", { desc = "Accept Claude diff (also :w / <C-s>)" })
map("n", "<leader>an", "<cmd>ClaudeCodeDiffDeny<cr>", { desc = "Deny Claude diff (also :q)" })

-- add files to Claude from explorer/picker buffers
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("thinky-claude-tree", { clear = true }),
  pattern = { "snacks_picker_list", "netrw" },
  callback = function(ev)
    map("n", "<leader>as", "<cmd>ClaudeCodeTreeAdd<cr>", { buffer = ev.buf, desc = "Add file to Claude" })
  end,
})
