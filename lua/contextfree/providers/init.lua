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
---@field send fun(self: contextfree.provider, snippet: contextfree.snippet): vim.SystemObj
---@field on fun(self: contextfree.provider, callback: fun(data: string): nil)

return providers
