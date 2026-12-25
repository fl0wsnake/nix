local function take_suffix(value, max_width)
  local suffix = ""
  for char_i = vim.fn.strchars(value) - 1, 0, -1 do
    local char = vim.fn.strcharpart(value, char_i, 1)
    local candidate = char .. suffix
    if vim.fn.strdisplaywidth(candidate) > max_width then break end
    suffix = candidate
  end
  return suffix
end

local function fit_tabname(tab_i, name, max_width)
  local tab_i_prefix = tab_i .. ":"
  local name_width = max_width - vim.fn.strdisplaywidth(tab_i_prefix)
  if name_width <= 0 then return tab_i_prefix end
  if vim.fn.strdisplaywidth(name) <= name_width then return tab_i_prefix .. name end

  -- Keep the tab number visible and remove characters from the start of its name.
  local dot_count = math.min(2, math.max(1, name_width - 1))
  local dots = string.rep(".", dot_count)
  return tab_i_prefix .. dots .. take_suffix(name, name_width - dot_count)
end

local function get_tab_name(tab_i, max_width)
  local bufname = vim.fn.bufname(vim.fn.tabpagebuflist(tab_i)[vim.fn.tabpagewinnr(tab_i)])
  local selected = tab_i == vim.fn.tabpagenr()
  local selected_group = selected and "%#TabLineSel#" or "%#TabLine#"
  if bufname == "" then
    return selected_group .. fit_tabname(tab_i, "[Empty]", max_width)
  end

  local filepath = vim.fn.fnamemodify(bufname, ":p")
  local dir_path = vim.fn.fnamemodify(filepath, ":h")
  local git_root = vim.fn.systemlist({ "git", "-C", dir_path, "rev-parse", "--show-toplevel" })[1] -- error?

  -- local folder_name = vim.fn.fnamemodify(file_path, ":h:t")
  local filename = vim.fn.fnamemodify(filepath, ":t")
  -- local tab_name = folder_name .. "/" .. file_name
  if git_root then
    -- local group = get_git_project_hl_group(git_root, selected)
    local tabname = vim.fn.pathshorten(vim.fs.relpath(git_root, filepath) or filename)
    -- return group .. fit_tabname(tab_i, tabname, max_width)
    return selected_group .. fit_tabname(tab_i, tabname, max_width)
  else
    return selected_group .. fit_tabname(tab_i, filename, max_width)
  end
end

function MyTabLine()
  local res = ""
  local tab_count = vim.fn.tabpagenr("$")
  local separator_total_width = math.max(0, tab_count - 1)
  local max_tab_width = math.floor(math.max(0, vim.o.columns - separator_total_width) / tab_count)
  for tab_i = 1, tab_count do
    if tab_i ~= 1 then
      res = res .. "%#Sep#|"
    end
    res = res .. get_tab_name(tab_i, max_tab_width)
  end
  res = res .. "%#TabLineFill#%T" -- Q: what dis?
  return res
end
