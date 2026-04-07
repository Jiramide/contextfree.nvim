vim.keymap.set("n", "<Plug>(Contextfree)", function()
  vim.opt.operatorfunc = "v:lua.require'contextfree'.operatorfunc"
  return "g@"
end, {
  desc = "Contextfree",
  expr = true,
})

vim.keymap.set("v", "<Plug>(Contextfree)", function()
  require("contextfree").visual()
end, {
  desc = "Contextfree",
})
