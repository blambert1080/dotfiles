local status_hl = {
  passed = 'NeotestPassed',
  failed = 'NeotestFailed',
  skipped = 'NeotestSkipped',
  running = 'NeotestRunning',
}

local function read_raw_output(result)
  local f = result.output and io.open(result.output, 'r')
  if not f then return result.short or 'No output' end
  local text = f:read('*a')
  f:close()
  return text
end

local function read_output(result)
  if not result then return 'Not run yet' end
  -- Strip ANSI color codes so the preview shows plain text
  return (read_raw_output(result):gsub('\27%[[%d;?]*%a', ''))
end

local function test_name(pos)
  return ((pos.id:match('::(.*)$') or pos.name):gsub('::', ' › '))
end

local function test_status(pos, adapter_id, result)
  if require('neotest').picker.is_running(pos.id, adapter_id) then return 'running' end
  return result and result.status or 'unknown'
end

-- Snacks picker of every test in the current file, previewing each test's output
local function pick_file_tests()
  local neotest = require('neotest')
  local icons = require('neotest.config').icons
  local buf = vim.api.nvim_get_current_buf()
  local items = {}

  for _, adapter_id in ipairs(neotest.state.adapter_ids()) do
    local tree = neotest.state.positions(adapter_id, { buffer = buf })
    if tree then
      local results = neotest.picker.results(adapter_id)
      for _, pos in tree:iter() do
        if pos.type == 'test' then
          local result = results[pos.id]
          table.insert(items, {
            text = test_name(pos),
            status = test_status(pos, adapter_id, result),
            file = pos.path,
            pos = { pos.range[1] + 1, pos.range[2] },
            preview = { text = read_output(result), loc = false },
          })
        end
      end
    end
  end

  if #items == 0 then
    vim.notify('No tests found in this file', vim.log.levels.WARN)
    return
  end

  Snacks.picker({
    title = 'Tests',
    items = items,
    preview = 'preview',
    format = function(item)
      return {
        { (icons[item.status] or icons.unknown) .. ' ', status_hl[item.status] or 'NeotestTest' },
        { item.text },
      }
    end,
  })
end

-- Innermost test whose range contains the cursor
local function nearest_test()
  local neotest = require('neotest')
  local buf = vim.api.nvim_get_current_buf()
  local row = vim.api.nvim_win_get_cursor(0)[1] - 1
  local found, found_adapter

  for _, adapter_id in ipairs(neotest.state.adapter_ids()) do
    local tree = neotest.state.positions(adapter_id, { buffer = buf })
    if tree then
      for _, pos in tree:iter() do
        if pos.type == 'test' and pos.range[1] <= row and row <= pos.range[3] then
          found, found_adapter = pos, adapter_id
        end
      end
    end
  end

  return found, found_adapter
end

-- Bordered float with the colored output of the test under the cursor
local function show_nearest_output()
  local neotest = require('neotest')
  local pos, adapter_id = nearest_test()
  if not pos then
    vim.notify('No test under cursor', vim.log.levels.WARN)
    return
  end

  local result = neotest.picker.results(adapter_id)[pos.id]
  if not result then
    vim.notify(test_name(pos) .. ' has not run yet (<leader>tt to run it)', vim.log.levels.INFO)
    return
  end

  -- A terminal buffer renders gotestsum's ANSI colors
  local buf = vim.api.nvim_create_buf(false, true)
  local chan = vim.api.nvim_open_term(buf, {})
  vim.api.nvim_chan_send(chan, (read_raw_output(result):gsub('\r?\n', '\r\n')))

  local icons = require('neotest.config').icons
  local status = test_status(pos, adapter_id, result)
  Snacks.win({
    buf = buf,
    width = 0.8,
    height = 0.8,
    border = 'rounded',
    title = (' %s %s '):format(icons[status] or icons.unknown, test_name(pos)),
    title_pos = 'center',
    footer = ' q to close ',
    footer_pos = 'center',
    keys = { q = 'close' },
    wo = { number = false, relativenumber = false, signcolumn = 'no', wrap = false },
  })
end

return {
  {
    'nvim-neotest/neotest',
    dependencies = {
      'nvim-neotest/nvim-nio',
      'nvim-lua/plenary.nvim',
      'nvim-treesitter/nvim-treesitter',
      {
        'fredrikaverpil/neotest-golang',
        version = '*',
        build = function()
          vim.system({ 'go', 'install', 'gotest.tools/gotestsum@latest' }):wait()
        end,
      },
    },
    keys = {
      { '<leader>tt', function() require('neotest').run.run() end,                     desc = 'Test: Run nearest' },
      { '<leader>tf', function() require('neotest').run.run(vim.fn.expand('%')) end,   desc = 'Test: Run file' },
      { '<leader>tl', function() require('neotest').run.run_last() end,                desc = 'Test: Run last' },
      { '<leader>td', function() require('neotest').run.run({ strategy = 'dap' }) end, desc = 'Test: Debug nearest' },
      { '<leader>to', show_nearest_output,                                             desc = 'Test: Show output under cursor' },
      { '<leader>tO', pick_file_tests,                                                 desc = 'Test: Pick test output in file' },
      { '<leader>ts', function() require('neotest').summary.toggle() end,              desc = 'Test: Toggle summary' },
      { '<leader>tx', function() require('neotest').run.stop() end,                    desc = 'Test: Stop' },
    },
    config = function()
      require('neotest').setup({
        adapters = {
          require('neotest-golang')({ runner = 'gotestsum' }),
        },
        consumers = {
          -- Exposes test results to pick_file_tests as require('neotest').picker
          picker = function(client)
            return {
              results = function(adapter_id) return client:get_results(adapter_id) end,
              is_running = function(id, adapter_id) return client:is_running(id, { adapter = adapter_id }) end,
            }
          end,
        },
      })
    end,
  },
}
