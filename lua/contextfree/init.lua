local requests = require("contextfree.providers.requests")
local M = {}

local contextfree_ns = vim.api.nvim_create_namespace("contextfree")

local function virtual_text_thinking(snippet, pending)
  local start_extmark =
    vim.api.nvim_buf_set_extmark(snippet.bufnr, contextfree_ns, snippet.start.line - 1, snippet.start.col - 1, {})

  -- local fin_extmark =
  --   vim.api.nvim_buf_set_extmark(snippet.bufnr, contextfree_ns, snippet.fin.line - 1, snippet.fin.col - 1, {})

  local reasoning_extmark_opts = {
    id = start_extmark,
    virt_lines = {},
    virt_lines_above = true,
  }

  requests.coro_over(pending, function()
    local intro = requests.next_chunk() -- ignore first chunk that just says role
    local start = intro.created
    local reasoning_content = ""

    for chunk in requests.next_chunk do
      local content_delta = chunk.choices[1].delta.reasoning_content
      if content_delta ~= nil then
        reasoning_content = reasoning_content .. content_delta:gsub("\n", " ")
      else
        break
      end

      local timing = string.format("[%ds]: ", chunk.created - start)
      local display = reasoning_content

      if #display > 120 - #timing then
        display = "..." .. display:sub(-120 + #timing)
      end

      display = timing .. display
      local lines = { { {
        display,
        "Comment",
      } } }

      reasoning_extmark_opts.virt_lines = lines

      vim.schedule(function()
        vim.api.nvim_buf_set_extmark(
          snippet.bufnr,
          contextfree_ns,
          snippet.start.line - 1,
          snippet.start.col - 1,
          reasoning_extmark_opts
        )
      end)
    end
    return nil
  end)

  return start_extmark
end

local function display_stats(pending, snippet, start_extmark)
  return requests.coro_over(pending, function()
    for chunk in requests.next_chunk do
      if chunk.choices[1].finish_reason ~= vim.NIL then
        local lines = {
          {
            {
              string.format(
                "predicted_ms: %.3fms; predicted_n: %d; prompt_ms: %.3fms; prompt_n: %d",
                chunk.timings.predicted_ms,
                chunk.timings.predicted_n,
                chunk.timings.prompt_ms,
                chunk.timings.prompt_n
              ),
              "Comment",
            },
          },
        }
        vim.schedule(function()
          vim.api.nvim_buf_set_extmark(snippet.bufnr, contextfree_ns, snippet.start.line - 1, snippet.start.col - 1, {
            id = start_extmark,
            virt_lines = lines,
            virt_lines_above = true,
          })
        end)
      end
    end
  end)
end

---Sends the snippet to the LLM
---@param snippet contextfree.snippet
---@returns vim.SystemObj
function M.send(snippet)
  local provider = require("contextfree.providers").get_from_config(require("contextfree.config").get_current_config())

  local pending = provider:send(snippet)

  local start_extmark = virtual_text_thinking(snippet, pending)
  display_stats(pending, snippet, start_extmark)

  -- return requests.coro_over(pending, function()
  --   for chunk in requests.next_chunk do
  --     vim.print(chunk)
  --   end
  -- end)

  -- return coroutine.wrap(function()
  --   for chunk in requests.to_gen(pending) do
  --     vim.print(chunk)
  --   end
  -- end)()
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
