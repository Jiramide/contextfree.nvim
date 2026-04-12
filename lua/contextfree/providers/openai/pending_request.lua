---@class contextfree.openai_provider.pending_request : contextfree.provider.pending_request
---@field received_chunks contextfree.provider.chunk
---@field on_chunk_callbacks fun(chunk: contextfree.provider.chunk)[]
---@field on_finish_callbacks fun()[]
---@field is_finished boolean
---@field sys_obj vim.SystemObj
local openai_pending_request = {}
openai_pending_request.__index = openai_pending_request

---comment
---@param data string
---@return contextfree.provider.chunk?
local function parse_as_chunk(data)
  -- todo(jiramide): parse chunks; requires more pre-processing since
  -- chunks aren't necessarily line aligned
  if data == "data: [DONE]" then
    return nil
  end

  local json = data:match("data: (.+)")
  if json == nil then
    return nil
  end

  return vim.json.decode(json)
  -- vim.print(data)
  -- if data == "data: [DONE]" then
  --   return nil
  -- end
  -- return vim.json.decode(data:match("data: (.+)"))
end

---comment
---@param cmd string[]
---@return contextfree.openai_provider.pending_request
function openai_pending_request.with_cmd(cmd)
  local self = setmetatable({
    received_chunks = {},
    on_chunk_callbacks = {},
    on_finish_callbacks = {},
    is_finished = false,
    sys_obj = nil,
  }, openai_pending_request)

  local buffer = ""
  local current_sse = ""

  self.sys_obj = vim.system(cmd, {
    stdout = function(err, data)
      if err ~= nil then
        return
      end

      if data == nil then
        return
      end

      local last_line_is_incomplete = data:sub(-1) ~= "\n"

      -- xxx(jiramide): check whether this is correct; this parsing is pretty brittle and I think it might skip some chunks
      buffer = buffer .. data
      local lines = vim.split(buffer, "\n")
      for i, line in ipairs(lines) do
        if last_line_is_incomplete and i == #lines then
          break
        end

        if line:match("^data: ") then
          current_sse = current_sse .. line
        elseif line == "" then
          for _, cb in ipairs(self.on_chunk_callbacks) do
            local chunk = parse_as_chunk(current_sse)
            if chunk ~= nil then
              cb(chunk)
            end
          end
          current_sse = ""
        end
      end

      buffer = lines[#lines]
    end,
    stderr = function(err, data)
      -- todo(jiramide): handle somehow
    end,
  }, function(sys_completed)
    local lines = vim.split(buffer, "\n")
    for _, line in ipairs(lines) do
      if line:match("^data: ") then
        current_sse = current_sse .. line
        for _, cb in ipairs(self.on_chunk_callbacks) do
          local chunk = parse_as_chunk(current_sse)
          if chunk ~= nil then
            cb(chunk)
          end
        end
      elseif line == "" then
        current_sse = ""
      end
    end

    self.is_finished = true

    for _, cb in ipairs(self.on_finish_callbacks) do
      cb()
    end

    self:destroy()
  end)

  return self
end

function openai_pending_request:on_chunk(callback)
  if not self.is_finished then
    table.insert(self.on_chunk_callbacks, callback)
  end

  for _, chunk in ipairs(self.received_chunks) do
    callback(chunk)
  end
end

function openai_pending_request:on_finish(callback)
  if self.is_finished then
    callback()
  else
    table.insert(self.on_finish_callbacks, callback)
  end
end

function openai_pending_request:destroy()
  self.on_chunk_callbacks = nil
  self.on_finish_callbacks = nil
end

return openai_pending_request
