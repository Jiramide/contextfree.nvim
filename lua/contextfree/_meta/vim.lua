---@meta vim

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

---@type fun(behaviour: "error" | "keep" | "force" | fun(key:any, prev_value?:any, value:any): any, ...: table): table
vim.tbl_deep_extend = vim.tbl_deep_extend

---@class vim.system.opts
---@field cwd? string
---@field env? table<string, string | number>
---@field clear_env? boolean
---@field stdin? string | string[] | boolean
---@field stdout? fun(err?: string, data?: string) | boolean
---@field stderr? fun(err?: string, data?: string) | boolean
---@field text? boolean
---@field detach? boolean

---@type fun(cmd: string[], on_exit: fun(obj: vim.SystemCompleted)): vim.SystemObj
---@overload fun(cmd: string[], opts: vim.system.opts, on_exit: fun(obj: vim.SystemCompleted)): vim.SystemObj
vim.system = vim.system

---@alias vim.api.bufnr number
---@alias vim.api.linenr number

---@type fun(bufnr: vim.api.bufnr, mark: string): [vim.api.linenr, integer]
vim.api.nvim_buf_get_mark = vim.api.nvim_buf_get_mark

---@type fun(bufnr: vim.api.bufnr): string
vim.api.nvim_buf_get_name = vim.api.nvim_buf_get_name

---@class vim.api.keyset.option
---@field scope? "global" | "local"
---@field win? number
---@field buf? vim.api.bufnr
---@field filetype? string

---@type fun(option: string, opts: vim.api.keyset.option): any
vim.api.nvim_get_option_value = vim.api.nvim_get_option_value

---@type fun(command: string)
vim.cmd = vim.cmd

---@type fun(bufnr: vim.api.bufnr, start: vim.api.linenr, end: vim.api.linenr, strict_indexing: boolean): string[]
vim.api.nvim_buf_get_lines = vim.api.nvim_buf_get_lines

---@type fun(): vim.api.bufnr
vim.api.nvim_get_current_buf = vim.api.nvim_get_current_buf
