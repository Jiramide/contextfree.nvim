local M = {}

---Sends the snippet to the LLM
---@param snippet contextfree.snippet
---@returns vim.SystemObj
function M.send(snippet)
  local provider = require("contextfree.providers").get_from_config(require("contextfree.config").get_current_config())
  return provider:send(snippet)
end

---comment
---@param mark string
---@return contextfree.cursor
local function cursor_from_mark(mark)
  local line, col = unpack(vim.api.nvim_buf_get_mark(0, mark))

  return {
    line = line,
    col = col,
  }
end

---@param type "linewise" | "blockwise-visual" | "charwise"
function M.operatorfunc(type)
  local start_cursor = cursor_from_mark("[")
  local end_cursor = cursor_from_mark("]")

  local bufnr = vim.api.nvim_get_current_buf()
  local buffer_name = vim.api.nvim_buf_get_name(bufnr)

  M.send({
    start = start_cursor,
    fin = end_cursor,
    bufnr = bufnr,
    ft = vim.api.nvim_get_option_value("filetype", { buf = bufnr }),
    filename = buffer_name,
  })
end

function M.visual()
  -- note(jiramide): the '<, '> marks are only set upon leaving visual mode, so we need to exit visual mode first
  -- before querying the marks.
  vim.cmd("normal! \27")

  local start_cursor = cursor_from_mark("<")
  local end_cursor = cursor_from_mark(">")

  -- note(jiramide): re-enter old selection
  vim.cmd("normal! gv")

  local bufnr = vim.api.nvim_get_current_buf()
  local buffer_name = vim.api.nvim_buf_get_name(bufnr)

  M.send({
    start = start_cursor,
    fin = end_cursor,
    bufnr = bufnr,
    ft = vim.api.nvim_get_option_value("filetype", { buf = bufnr }),
    filename = buffer_name,
  })
end

return M
