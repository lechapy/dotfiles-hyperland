-- Colores del fondo de pantalla (matugen -> ~/.local/share/nvim/matugen-palette.lua).
-- Si la paleta no existe, usa tokyonight. Se recarga sola al cambiar el fondo (SIGUSR1).
local function apply()
  local ok, palette = pcall(dofile, vim.fn.stdpath("data") .. "/matugen-palette.lua")
  if not ok then
    vim.cmd.colorscheme("tokyonight")
    return
  end
  require("mini.base16").setup({ palette = palette })
  vim.g.colors_name = "matugen"
  -- Fondo transparente para que se vea el blur de kitty
  for _, g in ipairs({ "Normal", "NormalNC", "SignColumn", "LineNr", "EndOfBuffer" }) do
    vim.api.nvim_set_hl(0, g, vim.tbl_extend("force", vim.api.nvim_get_hl(0, { name = g }), { bg = "NONE" }))
  end
end

vim.api.nvim_create_autocmd("Signal", {
  pattern = "SIGUSR1",
  callback = function()
    apply()
    vim.cmd("redraw!")
  end,
})

return {
  { "nvim-mini/mini.base16", lazy = false, priority = 1000 },
  { "LazyVim/LazyVim", opts = { colorscheme = apply } },
}
