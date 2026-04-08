local M = {}

---@class contextfree.cursor
---@field line vim.api.linenr
---@field col number

---@class contextfree.snippet
---@field filename string
---@field ft string Filetype
---@field bufnr number
---@field start contextfree.cursor
---@field fin contextfree.cursor

---Turns a snippet into a string
---@param snippet contextfree.snippet
---@return string
function M.snippet_to_string(snippet)
  return string.format(
    "[%s:%d-%d]\n```%s\n%s\n```",
    snippet.filename,
    snippet.start.line,
    snippet.fin.line,
    snippet.ft,
    table.concat(vim.api.nvim_buf_get_lines(snippet.bufnr, snippet.start.line - 1, snippet.fin.line, false), "\n")
  )
end

return M
