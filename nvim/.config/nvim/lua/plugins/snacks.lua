local filetypes = {
  { text = "css" },
  { text = "go" },
  { text = "html" },
  { text = "javascript" },
  { text = "javascriptreact" },
  { text = "lua" },
  { text = "markdown" },
  { text = "python" },
  { text = "typescript" },
  { text = "typescriptreact" },
}

return {
  "folke/snacks.nvim",
  lazy = false,
  opts = {
    dashboard = {
      preset = {
        keys = {
          { icon = " ", key = "f", desc = "Find File", action = ":lua Snacks.dashboard.pick('files')" },
          { icon = " ", key = "n", desc = "New File", action = ":ene | startinsert" },
          { icon = " ", key = "r", desc = "Recent Files", action = ":lua Snacks.dashboard.pick('oldfiles')" },
          { icon = " ", key = "p", desc = "Find Project", action = ":lua Snacks.picker.projects()" },
          { icon = " ", key = "t", desc = "Find Text", action = ":lua require('telescope').extensions.live_grep_args.live_grep_args()" },
          { icon = " ", key = "c", desc = "Config", action = ":lua Snacks.dashboard.pick('files', {cwd = vim.fn.stdpath('config')})" },
          { icon = " ", key = "s", desc = "Restore Session", section = "session" },
          { icon = "󰒲 ", key = "L", desc = "Lazy", action = ":Lazy", enabled = package.loaded.lazy ~= nil },
          { icon = " ", key = "q", desc = "Quit", action = ":qa" },
        },
--         header = [[
-- .#####-..               .+##########.                     .+######+-..         .+####.....          .+##+... -####-    .#####+                -#+-----..
--    -######+.      +####. ..-####+++++++++++++#-      .-+#+--.....--+####+.        -####+.         .#####-.     -##-       -#####+.         .-#######.   
--    -#########+.   +####-   .####....              ..-#-.              .####.        -####+.     .#####-.       -##-       -#######+..    .-#########    
--    -#####-######+.+####-   .#########-            .+#-      -#####-    .+####--         +--.  .#####.          -###-      -####++#####. +#####-#####    
--    -#####  .-##########-   .####-                                     .####.             ____#####.            -###-      -####+ .+########+. .#####    
--    -#####       .+#####- ..-####+++++++++++++++##       .++-------++####+.               .-####+.              -###+.     -####+   .+###+.    .#####.   
-- .+######+..        -#+..     +#################.              +##++-.                       .+.              ....+##+-....####-.             .-+##-.... 
--         ]],
--
        header = [[
.#####-..               .+##########.                     .+######+-..         
   -######+.      +####. ..-####+++++++++++++#-      .-+#+--.....--+####+.     
   -#########+.   +####-   .####....              ..-#-.              .####.   
   -#####-######+.+####-   .#########-            .+#-      -#####-    .+####--
   -#####  .-##########-   .####-                                     .####.   
   -#####       .+#####- ..-####+++++++++++++++##       .++-------++####+.     
.+######+..        -#+..     +#################.              +##++-.          
                                                                               
VIM
        ]],
      },
      sections = {
        {
          section = "terminal",
          cmd =
          "chafa ~/.config/nvim/lua/assets/images/guilty_spark.png --format symbols --symbols vhalf --size 35x16 --stretch --align center; sleep .1",
          height = 16,
          padding = 1,
        },
        {
          section = "header",
          padding = 1,
        },
        { section = "keys",    gap = 1,    padding = 1 },
        { section = "startup", padding = 5 },
      },
    },
    explorer = {},
    image = {},
    scratch = {},
    zen = {
      -- Distraction-free window; defaults center it and dim out-of-scope code.
    },
    picker = {
      hidden = true,
      sources = {
        explorer = {
          hidden = true,
        },
      }
    },
  },
  keys = {
    {
      "<leader>.",
      function()
        require('config.utils').new_scratch(filetypes)
      end,
      desc = "Toggle Scratch Buffer"
    },
    {
      "<leader>S",
      function()
        require('config.utils').select_scratch()
      end,
      desc = "Select Scratch Buffer"
    },
    {
      "<leader>rg",
      function()
        if vim.bo.filetype ~= "go" then
          vim.notify("Open a Go scratch buffer first", vim.log.levels.WARN)
          return
        end
        vim.cmd.write()
        Snacks.terminal.open({ "go", "run", vim.api.nvim_buf_get_name(0) }, {
          cwd = vim.fn.getcwd(),
          interactive = false,
          win = { position = "float" },
        })
      end,
      desc = "Run Go in floating terminal",
    },

    -- Top Pickers & Explorer
    { "<leader><space>", function() Snacks.picker.smart() end, desc = "Smart Find Files" },
    { "<leader>,", function() Snacks.picker.buffers() end, desc = "Buffers" },
    { "<leader>/", function() Snacks.picker.grep() end, desc = "Grep" },
    { "<leader>:", function() Snacks.picker.command_history() end, desc = "Command History" },
    { "<leader>n", function() Snacks.picker.notifications() end, desc = "Notification History" },
    { "<leader>e", function() Snacks.explorer() end, desc = "File Explorer" },
    { "<leader>E",  function() Snacks.explorer.reveal() end,   desc = "Reveal Current File Explorer" },
    -- find
    { "<leader>fb", function() Snacks.picker.buffers() end, desc = "Buffers" },
    { "<leader>fc", function() Snacks.picker.files({ cwd = vim.fn.stdpath("config") }) end, desc = "Find Config File" },
    { "<leader>ff", function() Snacks.picker.files() end, desc = "Find Files" },
    { "<leader>fg", function() Snacks.picker.git_files() end, desc = "Find Git Files" },
    { "<leader>fp", function() Snacks.picker.projects() end, desc = "Projects" },
    { "<leader>fr", function() Snacks.picker.recent() end, desc = "Recent" },
    -- git
    { "<leader>gb", function() Snacks.picker.git_branches() end, desc = "Git Branches" },
    { "<leader>gl", function() Snacks.picker.git_log() end, desc = "Git Log" },
    { "<leader>gL", function() Snacks.picker.git_log_line() end, desc = "Git Log Line" },
    { "<leader>gs", function() Snacks.picker.git_status() end, desc = "Git Status" },
    { "<leader>gS", function() Snacks.picker.git_stash() end, desc = "Git Stash" },
    { "<leader>gd", function() Snacks.picker.git_diff() end, desc = "Git Diff (Hunks)" },
    { "<leader>gf", function() Snacks.picker.git_log_file() end, desc = "Git Log File" },
    -- gh
    { "<leader>gi", function() Snacks.picker.gh_issue() end, desc = "GitHub Issues (open)" },
    { "<leader>gI", function() Snacks.picker.gh_issue({ state = "all" }) end, desc = "GitHub Issues (all)" },
    { "<leader>gp", function() Snacks.picker.gh_pr() end, desc = "GitHub Pull Requests (open)" },
    { "<leader>gP", function() Snacks.picker.gh_pr({ state = "all" }) end, desc = "GitHub Pull Requests (all)" },
    -- Grep
    { "<leader>sb", function() Snacks.picker.lines() end, desc = "Buffer Lines" },
    { "<leader>sB", function() Snacks.picker.grep_buffers() end, desc = "Grep Open Buffers" },
    { "<leader>sg", function() Snacks.picker.grep() end, desc = "Grep" },
    { "<leader>sw", function() Snacks.picker.grep_word() end, desc = "Visual selection or word", mode = { "n", "x" } },
    -- search
    { '<leader>s"', function() Snacks.picker.registers() end, desc = "Registers" },
    { '<leader>s/', function() Snacks.picker.search_history() end, desc = "Search History" },
    { "<leader>sa", function() Snacks.picker.autocmds() end, desc = "Autocmds" },
    { "<leader>sb", function() Snacks.picker.lines() end, desc = "Buffer Lines" },
    { "<leader>sc", function() Snacks.picker.command_history() end, desc = "Command History" },
    { "<leader>sC", function() Snacks.picker.commands() end, desc = "Commands" },
    { "<leader>sd", function() Snacks.picker.diagnostics() end, desc = "Diagnostics" },
    { "<leader>sD", function() Snacks.picker.diagnostics_buffer() end, desc = "Buffer Diagnostics" },
    { "<leader>sh", function() Snacks.picker.help() end, desc = "Help Pages" },
    { "<leader>sH", function() Snacks.picker.highlights() end, desc = "Highlights" },
    { "<leader>si", function() Snacks.picker.icons() end, desc = "Icons" },
    { "<leader>sj", function() Snacks.picker.jumps() end, desc = "Jumps" },
    { "<leader>k", function() Snacks.picker.keymaps() end, desc = "Keymaps" },
    { "<leader>sl", function() Snacks.picker.loclist() end, desc = "Location List" },
    { "<leader>sm", function() Snacks.picker.marks() end, desc = "Marks" },
    { "<leader>sM", function() Snacks.picker.man() end, desc = "Man Pages" },
    { "<leader>sp", function() Snacks.picker.lazy() end, desc = "Search for Plugin Spec" },
    { "<leader>sq", function() Snacks.picker.qflist() end, desc = "Quickfix List" },
    { "<leader>sR", function() Snacks.picker.resume() end, desc = "Resume" },
    { "<leader>su", function() Snacks.picker.undo() end, desc = "Undo History" },
    { "<leader>uC", function() Snacks.picker.colorschemes() end, desc = "Colorschemes" },
    -- LSP
    { "gd", function() Snacks.picker.lsp_definitions() end, desc = "Goto Definition" },
    { "gD", function() Snacks.picker.lsp_declarations() end, desc = "Goto Declaration" },
    { "grr", function() Snacks.picker.lsp_references() end, nowait = true, desc = "References" },
    { "gI", function() Snacks.picker.lsp_implementations() end, desc = "Goto Implementation" },
    { "gy", function() Snacks.picker.lsp_type_definitions() end, desc = "Goto T[y]pe Definition" },
    { "gai", function() Snacks.picker.lsp_incoming_calls() end, desc = "C[a]lls Incoming" },
    { "gao", function() Snacks.picker.lsp_outgoing_calls() end, desc = "C[a]lls Outgoing" },
    { "<leader>ss", function() Snacks.picker.lsp_symbols() end, desc = "LSP Symbols" },
    { "<leader>sS", function() Snacks.picker.lsp_workspace_symbols() end, desc = "LSP Workspace Symbols" },
    -- Zen
    { "<leader>z", function() Snacks.zen.zen() end, desc = "Zen Mode" },
    { "<leader>Z", function() Snacks.zen.zoom() end, desc = "Zoom Mode" },
  }
}
