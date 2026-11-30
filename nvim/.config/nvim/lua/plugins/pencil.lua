return {
  {
    "vim-scripts/vim-pencil",
    lazy = false,
    init = function()
      -- Soft wrap by default; a textwidth modeline still switches a buffer to hard mode.
      vim.g["pencil#wrapModeDefault"] = "soft"
    end,
    config = function()
      local group = vim.api.nvim_create_augroup("pencil", { clear = true })
      vim.api.nvim_create_autocmd("FileType", {
        group = group,
        pattern = { "text", "markdown", "textile" },
        callback = function()
          vim.cmd("call pencil#init()")
        end,
      })

      local keymap = vim.keymap.set
      keymap("n", "<leader>Ps", ":SoftPencil<CR>", { silent = true, desc = "Pencil: soft wrap" })
      keymap("n", "<leader>Ph", ":HardPencil<CR>", { silent = true, desc = "Pencil: hard line breaks" })
      keymap("n", "<leader>Pd", ":DropPencil<CR>", { silent = true, desc = "Pencil: disable" })
      keymap("n", "<leader>Pt", ":TogglePencil<CR>", { silent = true, desc = "Pencil: toggle" })
      keymap("n", "<leader>Pa", ":AutoPencil<CR>", { silent = true, desc = "Pencil: autoformat" })
      keymap("n", "<leader>Pm", ":ManualPencil<CR>", { silent = true, desc = "Pencil: manual format" })
      keymap("n", "<leader>Pp", ":ShiftPencil<CR>", { silent = true, desc = "Pencil: toggle autoformat" })
    end,
  },
}
