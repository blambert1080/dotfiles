return {
  {
    'mfussenegger/nvim-dap',
    dependencies = {
      'rcarriga/nvim-dap-ui',
      'nvim-neotest/nvim-nio',
      'leoluz/nvim-dap-go',
    },
    keys = {
      { '<leader>db', function() require('dap').toggle_breakpoint() end,                                    desc = 'DAP: Toggle breakpoint' },
      { '<leader>dB', function() require('dap').set_breakpoint(vim.fn.input('Breakpoint condition: ')) end, desc = 'DAP: Conditional breakpoint' },
      { '<leader>dc', function() require('dap').continue() end,                                             desc = 'DAP: Continue / start' },
      { '<leader>di', function() require('dap').step_into() end,                                            desc = 'DAP: Step into' },
      { '<leader>do', function() require('dap').step_over() end,                                            desc = 'DAP: Step over' },
      { '<leader>dO', function() require('dap').step_out() end,                                             desc = 'DAP: Step out' },
      { '<leader>dr', function() require('dap').repl.toggle() end,                                          desc = 'DAP: Toggle REPL' },
      { '<leader>dl', function() require('dap').run_last() end,                                             desc = 'DAP: Run last' },
      { '<leader>dt', function() require('dap').terminate() end,                                            desc = 'DAP: Terminate' },
      { '<leader>du', function() require('dapui').toggle() end,                                             desc = 'DAP: Toggle UI' },
      { '<leader>dG', function() require('dap-go').debug_test() end,                                        desc = 'DAP: Debug Go test' },
    },
    config = function()
      local dap = require('dap')
      local dapui = require('dap-ui')

      dapui.setup()
      require('dap-go').setup()

      dap.listeners.after.event_initialized['dapui_config'] = function() dapui.open() end

      vim.fn.sign_define('DapBreakpoint', { text = '', texthl = 'DiagnosticError' })

      vim.api.nvim_set_hl(0, 'DapStoppedLine', { bg = '#7a4000', bold = true })
      vim.fn.sign_define('DapStopped', {
        text = '',
        texthl = 'DiagnosticWarn',
        linehl = 'DapStoppedLine',
        numhl = 'DiagnosticWarn',
      })
    end,
  },
}
