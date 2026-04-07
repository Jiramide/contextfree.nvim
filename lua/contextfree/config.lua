---@class contextfree.config
---@field model contextfree.model

---@class contextfree.model
---@field type "openai"
---@field api_key string
---@field base_url string
---@field model string

---@type contextfree.config | fun(): contextfree.config
vim.g.contextfree_config = vim.g.contextfree_config

local config = {}

---@return contextfree.config
function config.get_default_config()
  -- The default config assumes a llama.cpp server running on port
  -- 8033 (or any inference engine with an OpenAI compatible completions
  -- interface).
  return {
    model = {
      type = "openai",
      api_key = "",
      base_url = "localhost:8012",
      model = "model",
    },
  }
end

---Merge multiple configs
---@param cfg1 contextfree.config
---@param cfg2 contextfree.config
---@return contextfree.config
function config.merge_configs(cfg1, cfg2)
  return vim.tbl_deep_extend("force", cfg1, cfg2)
end

---Validates the given config
---@param cfg contextfree.config
---@returns true if the config is valid
function config.validate(cfg)
  -- todo(jiramide): write validator
  return false
end

function config.get_current_config()
  ---@type contextfree.config
  local user_cfg

  if type(vim.g.contextfree_config) == "function" then
    user_cfg = vim.g.contextfree_config()
  else
    -- Soundness argument: vim.g.contextfree_config is either a
    -- a function returns a contextfree.config, or a contextfree.config.
    -- The branch above is the function branch, so this must be
    -- the contextfree.config branch.
    -- For some reason, luals is unable to infer this automatically! So
    -- a type coerce is necessary here.

    user_cfg = vim.g.contextfree_config or {} --[[@as contextfree.config]]
  end

  return config.merge_configs(config.get_default_config(), user_cfg)
end

return config
