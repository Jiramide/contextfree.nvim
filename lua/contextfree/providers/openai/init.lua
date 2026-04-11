---@class contextfree.openai_provider : contextfree.provider
---@field api_key string
---@field model string
---@field base_url string

---@class contextfree.openai_provider.chunk : contextfree.provider.chunk
---@field id string
---@field current_stage "thinking" | "content"
---@field content string
---@field reasoning_content string

local openai_pending_request = require("contextfree.providers.openai.pending_request")

local openai_provider = {}
openai_provider.__index = openai_provider

---comment
---@param config contextfree.config
---@return contextfree.openai_provider
function openai_provider.new(config)
  local self = setmetatable({
    api_key = config.model.api_key,
    model = config.model.model,
    base_url = config.model.base_url,
  }, openai_provider)

  return self
end

local OPENAI_SYSTEM_PROMPT = [[
You are a coding assistant. Your job is to take in a snippet of code and complete it; the prompt and actions you should take should be inferred from the snippet. The request will follow this format:

<request_format>
[filename:line_start-line_end]
```lang
code snippet
```
</request_format>

You can only edit the code provided to you in the snippet, and you should provide your changes in the format of a unified diff. If your goal is to tell the user something, rather than edit the code, you should do so by editing the code to include comments.
You should strictly follow the given output format. Do not put extraneous content outside of the diff, and ensure the content in the diff should be valid.
<output_format>
```diff
+++ [filename]
--- [filename]
@@ -start,len +start,len @@
```
</output_format>

Always include the codeblock, the hunk header. Use '-' for deletions, '+' for additions, and ' ' for context. The diff should be minimal and correct.

You should follow the todo convention when you need to leave a note for the user. Ensure that notes you leave are syntactic comments (i.e. put notes in comments, and ensure the comments themselves do not change the semantics of the program). Do not include notes in strings.
<todo_convention>
1. The Standard Tags

  todo([name]): [Description]: Use this for any general task or feature that needs to be implemented.
  fixme([name]): [Description]: Use this when the current implementation is known to be broken, buggy, or incorrect, but you aren't fixing it right this second.
  hack([name]): [Description]: Used for "quick and dirty" solutions. This signals that the implementation works but is messy, non-idiomatic, or uses a workaround that should eventually be replaced with something cleaner.
  xxx([name]): [Description]: A high-priority warning. It often marks code that is technically functional but potentially dangerous, confusing, or heavily underspecified.

2. Tags for Design & Logic

  optimize([name]): [Description]: Use this when the code works and is specified correctly, but the implementation is inefficient
  review([name]): [Description]: Marks a section where the logic is complete, but you want another developer to double-check the implementation or the underlying assumptions.
  undone([name]): [Description]: Specifically for features or logic paths that were started but left incomplete due to a lack of specifications.
</todo_convention>

Include your name in the [name] area as contextfree. Feel free to make new tags if you think it appropriate.
]]

---Sends a request to the OpenAI API
---@param snippet contextfree.snippet
---@return vim.SystemObj
function openai_provider:send(snippet)
  local data = vim.json.encode({
    model = self.model,
    messages = {
      {
        role = "system",
        content = OPENAI_SYSTEM_PROMPT,
      },
      {
        role = "user",
        content = require("contextfree.snippet").snippet_to_string(snippet),
      },
    },
    stream = true,
  })

  local cmd = {
    "curl",
    "--silent",
    "-X",
    "POST",
    "-H",
    "Content-Type: application/json",
    "-H",
    "Authorization: Bearer " .. self.api_key,
    "-d",
    data,
    "--url",
    self.base_url .. "/v1/chat/completions",
  }

  local pending_request = openai_pending_request.with_cmd(cmd)
  return pending_request
end

return openai_provider
