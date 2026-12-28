-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")

-- Keep Neovim backgrounds transparent so the terminal's glassy blur shows through
local transparent_groups = {
  "Normal",
  "NormalNC",
  "NormalSB",
  "NormalFloat",
  "FloatBorder",
  "FloatTitle",
  "FloatFooter",
  "SignColumn",
  "SignColumnSB",
  "FoldColumn",
  "LineNr",
  "CursorLineNr",
  "EndOfBuffer",
  "StatusLine",
  "StatusLineNC",
  "WinBar",
  "WinBarNC",
  "TabLine",
  "TabLineFill",
  "Pmenu",
  "PmenuSbar",
  "WinSeparator",
  "VertSplit",
  "WhichKeyFloat",
  "WhichKeyNormal",
  "NoiceCmdlinePopup",
  "NoiceCmdlinePopupBorder",
  "NoicePopup",
  "SnacksNormal",
  "SnacksNormalNC",
  "SnacksWinBar",
  "SnacksWinBarNC",
  "SnacksPicker",
  "SnacksPickerBorder",
  "SnacksPickerTitle",
  "SnacksPickerPreview",
  "SnacksPickerList",
  "SnacksPickerInput",
  "TroubleNormal",
  "TroubleNormalNC",
}

local function apply_transparency()
  for _, group in ipairs(transparent_groups) do
    local hl = vim.api.nvim_get_hl(0, { name = group, link = false })
    if not vim.tbl_isempty(hl) then
      hl.bg = nil
      hl.ctermbg = nil
      vim.api.nvim_set_hl(0, group, hl)
    end
  end
end

vim.api.nvim_create_autocmd({ "ColorScheme", "VimEnter" }, {
  group = vim.api.nvim_create_augroup("glassy_transparent_bg", { clear = true }),
  callback = apply_transparency,
})

apply_transparency()

