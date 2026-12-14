-- Load from init.lua on Neovim 0.11 or later. Both integrations are optional.
vim.filetype.add({ extension = { blyx = "blyx" } })
if vim.fn.executable("blyx") == 1 then
  vim.lsp.config("blyx", {
    cmd = { "blyx", "lsp" },
    filetypes = { "blyx" },
    root_markers = { "Blyx.toml", ".git" },
  })
  vim.lsp.enable("blyx")
end
local group = vim.api.nvim_create_augroup("BlyxHighlight", { clear = true })
vim.api.nvim_create_autocmd("FileType", {
  group = group,
  pattern = "blyx",
  callback = function(args)
    local ok, loaded = pcall(vim.treesitter.language.add, "blyx")
    if ok and loaded then
      vim.treesitter.start(args.buf, "blyx")
    end
  end,
})
