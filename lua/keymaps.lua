-- =========================
-- Keymaps (run immediately)
-- =========================

-- On blank lines, Tab aligns to the suggested indent or advances another tab stop.
-- Elsewhere, use native Tab insertion so manual indentation is never reset.
vim.keymap.set("i", "<Tab>", function()
  local line = vim.api.nvim_get_current_line()
  if vim.bo.buftype ~= "" or not line:match "^%s*$" or vim.api.nvim_win_get_cursor(0)[2] < #line then return "\t" end

  local indentkeys
  if vim.bo.indentexpr ~= "" then
    indentkeys = vim.opt_local.indentkeys:get()
  elseif vim.bo.cindent then
    indentkeys = vim.opt_local.cinkeys:get()
  end
  if not indentkeys or not vim.tbl_contains(indentkeys, "!^F") then return "\t" end

  -- Let Neovim evaluate the indenter in its proper context and restore the cursor.
  -- If it moves left or stays put, restore the old width before inserting a Tab.
  local indent = vim.fn.indent "."
  local keys = ("<C-f><C-r>=indent('.') > %d ? '' : repeat(' ', %d - indent('.')) . nr2char(9)<CR>"):format(
    indent,
    indent
  )
  -- Commit the indent as an explicit edit so Escape does not discard it.
  -- Insert then delete one space, preserving both the cursor and the undo block.
  return keys .. "<Space><C-g>U<Left><Del>"
end, { expr = true, silent = true, desc = "Indent or insert Tab" })

-- Unlike CTRL-D, this does not consume a preceding 0 or ^ as an indent command.
vim.keymap.set("i", "<S-Tab>", "<C-o><<", { silent = true, desc = "Unindent line" })

-- Restart neovim
vim.keymap.set({ "v", "n" }, "<localleader>R", "<cmd>restart<CR>", { desc = "Restart Neovim" })

-- source current file
vim.keymap.set("n", "<Leader><Leader>s", "<cmd>source %<cr>", { desc = "source current file" })

-- easy arrow keymap
vim.keymap.set("i", "<C-l>", "<space>=><space>")

-- Search and replace word under the cursor
vim.keymap.set("n", "gre", [[:%s/\<<C-r><C-w>\>//g<Left><Left>]], { desc = "native search and replace" })

-- open current file with alt + b
vim.keymap.set("n", "<A-b>", function()
  local path = vim.api.nvim_buf_get_name(0)
  if path == "" then return vim.notify("This buffer has no file to open", vim.log.levels.WARN) end
  local _, err = vim.ui.open(path)
  if err then vim.notify(err, vim.log.levels.ERROR) end
end, { desc = "Open current file externally" })

vim.keymap.set("n", "-", function()
  if vim.wo.winfixbuf or (vim.bo.buftype ~= "" and vim.bo.filetype ~= "directory") then return "-" end
  return "<Plug>(nvim-dir-up)"
end, { expr = true, desc = "Open parent directory" })

-- Select all with Leader + A
vim.keymap.set("n", "<Leader>a", "ggVG", {
  silent = true,
})

-- Copy buffer content
vim.keymap.set("n", "<Leader>y", ":%y<CR>", {
  silent = true,
})

-- =========================================================
-- <localleader> deletes into black hole register
-- =========================================================
-- Delete c without yank
vim.keymap.set({ "v", "n" }, "<localleader>c", '"_c', {
  silent = true,
})
vim.keymap.set({ "v", "n" }, "<localleader>C", '"_C', {
  silent = true,
})

-- Delete x without yank in normal Mode
vim.keymap.set("n", "<localleader>x", '"_x', {
  silent = true,
})
-- Delete x without yank in Visual Mode
vim.keymap.set("v", "<localleader>x", '"_d', {
  silent = true,
})
-- Delete X without yank in normal Mode
vim.keymap.set("n", "<localleader>X", '"_X', {
  silent = true,
})

-- Alternative delete
vim.keymap.set({ "v", "n" }, "<localleader>d", '"_d', {
  silent = true,
})

vim.keymap.set({ "v", "n" }, "<localleader>D", '"_D', {
  silent = true,
})

-- =========================================================
-- Regular copy/paste keymaps with C-v and C-c
-- =========================================================
-- -- Make Ctrl+q Visual Visual Block Mode
vim.keymap.set({ "v", "n" }, "<C-q>", "<C-v>", {
  silent = true,
  desc = "Visual Block Mode",
})

-- Use Yanky's put handling so pasted text can be cycled through history.
vim.keymap.set("i", "<C-v>", "<C-o><Plug>(YankyPutAfter)", { silent = true, desc = "Paste" })
vim.keymap.set("n", "<C-v>", "<Plug>(YankyPutAfter)", { silent = true, desc = "Paste" })
vim.keymap.set("x", "<C-v>", "<Plug>(YankyPutBefore)", { silent = true, desc = "Paste over selection" })

vim.keymap.set("x", "<C-c>", "<Plug>(YankyYank)", { silent = true, desc = "Copy selection to clipboard" })
vim.keymap.set("n", "<C-c>", "<Plug>(YankyYank)y", { silent = true, desc = "Copy line to clipboard" })

-- =========================================================
-- Universal <Esc> (dismiss everything, then send real <Esc>)
-- =========================================================
vim.keymap.set("n", "<Esc>", function()
  -- Clear native multicursors in the current buffer
  local mc_ns = vim.api.nvim_create_namespace "nvim.multicursor"
  vim.api.nvim_buf_clear_namespace(0, mc_ns, 0, -1)

  -- Dismiss Noice if present
  pcall(vim.cmd, "NoiceDismiss")

  -- Clear substitute.nvim range highlights if present
  vim.cmd "silent! lua require('substitute.range').clear_match()"

  -- You can stack more later:
  -- pcall(vim.cmd, "noh")
  -- pcall(require("flash").dismiss)

  return "<Esc>"
end, { expr = true, silent = true, desc = "Universal dismiss" })

-- New line with enter/ shift enter in normal mode
vim.api.nvim_create_autocmd("FileType", {
  pattern = "*",
  callback = function()
    if vim.bo.buftype == "" then
      vim.keymap.set("n", "<CR>", "o<Esc>", { buffer = true, silent = true })
      vim.keymap.set("n", "<S-CR>", "O<Esc>j", { buffer = true, silent = true })
    end
  end,
})

-- ctrl + z for insert mode undo
vim.keymap.set("i", "<C-z>", "<C-o>u")
vim.keymap.set("i", "<C-s-z>", "<C-o><C-r>")

-- =========================================================
-- Primeagen keymaps
-- =========================================================
vim.keymap.set("n", "<C-d>", "<C-d>zz", {
  silent = true,
  desc = "Center on down",
})

vim.keymap.set("n", "<C-u>", "<C-u>zz", {
  silent = true,
  desc = "Center on up",
})

-- tmux sessionizer keymaps --
-- ------------------------ --
vim.keymap.set("n", "<M-f>", function()
  if vim.env.TMUX then
    vim.cmd "silent !tmux neww tmux-sessionizer"
  else
    vim.fn.jobstart({ "xdg-terminal-exec", "--", "tmux-sessionizer" }, { detach = true })
  end
end, { desc = "Open tmux sessionizer" })

--long running sessions
-- vim.keymap.set("n", "<M-l>", "<cmd>silent !tmux neww tmux-sessionizer -s 0<CR>")
-- vim.keymap.set("n", "<M-o>", "<cmd>silent !tmux neww tmux-sessionizer -s 1<CR>")
-- vim.keymap.set("n", "<M-p>", "<cmd>silent !tmux neww tmux-sessionizer -s 2<CR>")
-- vim.keymap.set("n", "<M-r>", "<cmd>silent !tmux neww tmux-sessionizer -s 3<CR>")

-- =========================================================
-- Undo Keymaps
-- =========================================================
-- main
-- vim.keymap.set("i", ",", ",<C-g>u")
-- vim.keymap.set("i", ".", ".<C-g>u")
-- vim.keymap.set("i", "!", "!<C-g>u")
-- vim.keymap.set("i", "?", "?<C-g>u")
-- vim.keymap.set("i", ";", ";<C-g>u")
-- vim.keymap.set("i", ":", ":<C-g>u")
-- vim.keymap.set("i", " ", " <C-g>u")
-- vim.keymap.set("i", "<cr>", "<cr><C-g>u")
-- vim.keymap.set("i", "<C-u>", "<C-u><C-g>u")
-- vim.keymap.set("i", "<C-w>", "<C-w><C-g>u")
-- vim.keymap.
--
-- -- optional
-- vim.keymap.set("i", "[", "[<C-g>u")
-- vim.keymap.set("i", "{", "{<C-g>u")
-- vim.keymap.set("i", "=", "=<C-g>u")
-- vim.keymap.set("i", "/", "/<C-g>u")
-- vim.keymap.set("i", "\\", "\\<C-g>u")

-- Delete s without yank in normal Mode
-- vim.keymap.set("n", "<localleader>s", '"_s', {
--   silent = true,
-- })
-- -- Delete s without yank in Visual Mode
-- vim.keymap.set("v", "<localleader>s", '"_c', {
--   silent = true,
-- })
-- -- Delete S without yank
-- vim.keymap.set({ "v", "n" }, "<localleader>S", '"_S', {
--   silent = true,
-- })
