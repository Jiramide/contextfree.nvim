local providers = {}

---Gets the provider from the config
---@param config contextfree.config
---@return contextfree.provider
function providers.get_from_config(config)
  if config.model.type == "openai" then
    return require("contextfree.providers.openai").new(config)
  else
    error("Unknown provider: " .. config.model.type)
  end
end

---@class contextfree.provider
---@field send fun(self: contextfree.provider, snippet: contextfree.snippet): contextfree.provider.pending_request

---@class contextfree.provider.pending_request
---@field snippet contextfree.snippet
---@field on_chunk fun(self: contextfree.provider.pending_request, callback: fun(chunk: contextfree.provider.chunk))
---@field on_finish fun(self: contextfree.provider.pending_request, callback: fun())

---@class contextfree.provider.chunk
---@field content string

---@class contextfree.provider.content_chunk : contextfree.provider.chunk
---@field chunk_type "content"

---@class contextfree.provider.reasoning_chunk : contextfree.provider.chunk
---@field chunk_type "reasoning"

return providers
