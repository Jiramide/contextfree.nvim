local providers = {}

---@class vim.SystemCompleted
---@field code number
---@field signal number
---@field stdout string[]?
---@field stderr string[]?

---@class vim.SystemObj
---@field cmd string[]
---@field pid number
---@field kill fun(self: vim.SystemObj, signal: string | number)
---@field wait fun(self: vim.SystemObj, timeout?: number): vim.SystemCompleted
---@field write fun(self: vim.SystemObj, data: string[] |  string?)
---@field is_closing fun(self: vim.SystemObj): boolean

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
