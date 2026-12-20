-- PDF page navigation using snacks.nvim's image viewer.
-- <leader>pn / <leader>pb change the page of the PDF in the current buffer
-- (or of the last-viewed PDF if you're in a normal buffer).

local M = {}

local counts = {}
local state = { path = nil, page = 1 }
local placements = {}


local function strip_page(path)
  return (path:gsub("#page=%d+$", ""))
end

local function is_pdf(path)
  return path ~= "" and path:lower():match("%.pdf$") ~= nil and vim.fn.filereadable(path) == 1
end

local function page_count(path)
  if counts[path] then
    return counts[path]
  end
  local out = vim.fn.systemlist({ "magick", "identify", "-format", "%n\n", path })
  local n = tonumber(out[1] or "")
  if not n or n < 1 then
    n = 1
  end
  counts[path] = n
  return n
end

local function context()
  local buf = vim.api.nvim_get_current_buf()
  local name = vim.api.nvim_buf_get_name(buf)
  local src = vim.b[buf].pdf_src or name
  local path = strip_page(src)

  if is_pdf(path) then
    return path, buf
  end

  if state.path and is_pdf(state.path) then
    return state.path, nil
  end

  local under_cursor = strip_page(vim.fn.expand("<cfile>"))
  if is_pdf(under_cursor) then
    return under_cursor, nil
  end

  return nil, nil
end

local function current_page(path, buf)
  if state.path ~= path then
    state.page = 1
  end
  if buf then
    local page = vim.b[buf].pdf_page
      or tonumber(vim.api.nvim_buf_get_name(buf):match("#page=(%d+)$"))
    if page then
      return page
    end
    -- A freshly opened .pdf buffer is showing page 1 (Snacks' default).
    if state.path == path then
      state.page = 1
    end
    return 1
  end
  return state.page or 1
end

function M.goto_page(target)
  local path, buf = context()
  if not path then
    vim.notify("No PDF found. Open a PDF first, or put the cursor on a .pdf path.", vim.log.levels.WARN)
    return
  end

  if not buf then
    -- Don't use :enew here: it fails on modified buffers. Hiding the current
    -- buffer in this window keeps it (and any unsaved changes) intact.
    buf = vim.api.nvim_create_buf(false, true)
    vim.bo[buf].bufhidden = "hide"
    vim.bo[buf].buflisted = true
    vim.api.nvim_win_set_buf(0, buf)
  end

  local total = page_count(path)
  local page = math.max(1, math.min(total, target or current_page(path, buf)))

  if placements[buf] then
    pcall(function()
      placements[buf]:close()
    end)
    placements[buf] = nil
  end
  Snacks.image.placement.clean(buf)
  local pl = Snacks.image.placement.new(buf, path .. "#page=" .. page, {
    auto_resize = true,
    conceal = true,
  })
  placements[buf] = pl

  vim.b[buf].pdf_src = path
  vim.b[buf].pdf_page = page
  vim.b[buf].pdf_total = total
  state.path, state.page = path, page
  vim.wo.winbar = string.format(" %s  [%d/%d] ", vim.fs.basename(path), page, total)
end

function M.next()
  local path, buf = context()
  if not path then
    return M.goto_page()
  end
  M.goto_page(current_page(path, buf) + 1)
end

function M.prev()
  local path, buf = context()
  if not path then
    return M.goto_page()
  end
  M.goto_page(current_page(path, buf) - 1)
end


local function refresh(buf)
  local pl = placements[buf]
  if not pl or pl.closed or not vim.api.nvim_buf_is_valid(buf) then
    placements[buf] = nil
    return false
  end
  -- Force a redraw: some terminals drop the Kitty image when focus moves to
  -- another window. placement:update() skips when state is unchanged, and the
  -- cached image object may still be marked as already sent.
  pl._state = nil
  pl.hidden = false
  if pl.img and pl.img.sent and pl.img:ready() then
    pl.img.sent = false
    pl.img:on_ready() -- re-upload image data and update placements
  else
    pl:update()
  end
  return true
end

-- Keep the window title in sync and restore the image when returning to a PDF.
local group = vim.api.nvim_create_augroup("config.pdf", { clear = true })
vim.api.nvim_create_autocmd({ "BufEnter", "WinEnter", "BufWinEnter", "FocusGained" }, {
  group = group,
  callback = function(ev)
    local buf = ev.buf
    local name = vim.api.nvim_buf_get_name(buf)
    local path = vim.b[buf].pdf_src or strip_page(name)
    if not is_pdf(path) then
      vim.wo.winbar = ""
      return
    end

    local page = vim.b[buf].pdf_page or tonumber(name:match("#page=(%d+)$")) or 1
    local total = vim.b[buf].pdf_total or counts[path] or page_count(path)
    vim.b[buf].pdf_src = path
    vim.b[buf].pdf_page = page
    vim.b[buf].pdf_total = total
    state.path, state.page = path, page
    vim.wo.winbar = string.format(" %s  [%d/%d] ", vim.fs.basename(path), page, total)

    vim.schedule(function()
      if not vim.api.nvim_buf_is_valid(buf) then
        return
      end
      -- Only act when this PDF buffer is actually displayed.
      local wins = vim.fn.win_findbuf(buf)
      if #wins == 0 then
        return
      end
      if not refresh(buf) then
        -- No tracked placement (e.g. PDF opened directly via :e file.pdf).
        -- Re-render so the image is restored after focus/window changes.
        M.goto_page(page)
      end
    end)
  end,
})

return M
