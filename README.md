# contextfree.nvim

A Neovim plugin that introduces LLM code generation as a verb.

## Requirements
- curl

## Installation

```lua
vim.pack.add({ "jiramide/contextfree.nvim" })
```

## Usage
```lua
-- Bind your choice of keybindings (both in Normal and Visual mode) to
-- "<Plug>(Contextfree)"
vim.keymap.set({"n", "x"}, "<leader>cf", "<Plug>(Contextfree)")
```
You can now use that keybinding as a verb (i.e. follow it with a motion, or
perform the verb in Visual mode) to edit the textobject using an LLM.

## Configuration

```lua
vim.g.contextfree_config = { 
    model = {
        -- one of: "openai"
        type = "openai",

        -- your api key
        api_key = nil,

        -- base_url
        base_url = "http://localhost:8012",

        -- model name
        model = "model",
    }
}
```

# Alternatives

-  [makefunstuff/cogcog](https://github.com/makefunstuff/cogcog)
  - supports OpenAI-compatible APIs, and Anthropic
  - includes a few predefined prompts for more targeted edits
