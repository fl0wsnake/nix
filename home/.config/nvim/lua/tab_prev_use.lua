--- Chromium-like tab close:
--- Idempotent tab sequence of opening and closing

local tab_prev = nil
local tab_prev_use = false
vim.api.nvim_create_autocmd("TabLeave", {
  callback = function()
    tab_prev = vim.api.nvim_get_current_tabpage()
    tab_prev_use = false
  end,
})
vim.api.nvim_create_autocmd("TabNewEntered", {
  callback = function()
    tab_prev_use = true
  end
})

return function()
  local tab_prev_local = tab_prev
  local tab_prev_should_use_local = tab_prev_use
  vim.cmd("q")
  if tab_prev_should_use_local and tab_prev_local and vim.api.nvim_tabpage_is_valid(tab_prev_local) then
    vim.api.nvim_set_current_tabpage(tab_prev_local)
  end
  tab_prev = nil
end
