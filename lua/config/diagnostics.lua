local LEVELS = {
  { name = "ERROR", severity = vim.diagnostic.severity.ERROR },
  { name = "WARN", severity = vim.diagnostic.severity.WARN },
  { name = "INFO", severity = vim.diagnostic.severity.INFO },
  { name = "HINT", severity = vim.diagnostic.severity.HINT },
}

local current_threshold = #LEVELS

local set_threshold = function(new_threshold)
  vim.diagnostic.config({
    severity_sort = true,
    signs = { severity = { min = LEVELS[new_threshold].severity } },
    virtual_text = { severity = { min = LEVELS[new_threshold].severity } },
    underline = { severity = { min = LEVELS[new_threshold].severity } },
  })

  current_threshold = new_threshold
end

local M = {}

M.setup = function()
  set_threshold(#LEVELS)
end

---@brief Display more diagnostics by lowering the severity threshold
---@note By default, all diagnostics (ERROR, WARN, INFO and HINT) are displayed
M.display_more = function()
  if vim.bo.filetype == "oil" then
    return
  end

  if current_threshold == #LEVELS then
    vim.notify("All diagnostics already enabled", vim.log.levels.WARN)
    return
  end

  if vim.diagnostic.is_enabled() then
    set_threshold(current_threshold + 1)
  else
    vim.diagnostic.enable(true)
    set_threshold(1)
  end
  vim.notify(LEVELS[current_threshold].name .. " diagnostics enabled", vim.log.levels.INFO)
end

---@brief Display less diagnostics by increasing the severity threshold
---@note By default, all diagnostics (ERROR, WARN, INFO and HINT) are displayed
M.display_less = function()
  if vim.bo.filetype == "oil" then
    return
  end

  if not vim.diagnostic.is_enabled() then
    vim.notify("All diagnostics already disabled", vim.log.levels.WARN)
    return
  end

  if current_threshold == 1 then
    vim.diagnostic.enable(false)
    vim.notify("All diagnostics disabled", vim.log.levels.INFO)
  else
    set_threshold(current_threshold - 1)
    vim.notify(LEVELS[current_threshold + 1].name .. " diagnostics disabled", vim.log.levels.INFO)
  end
end

---@brief Show details of the diagnostic under the cursor
M.show_details = function()
  if vim.bo.filetype == "oil" then
    return
  end

  vim.diagnostic.open_float({
    scope = "line",
    source = "if_many",
    border = "rounded",
  })

  vim.lsp.buf.code_action()
end

---@brief Jump the cursor to the next diagnostic
M.jump_next = function()
  if vim.bo.filetype == "oil" then
    return
  end

  vim.diagnostic.jump({ count = 1, wrap = false })
end

---@brief Jump the cursor to the previous diagnostic
M.jump_prev = function()
  if vim.bo.filetype == "oil" then
    return
  end

  vim.diagnostic.jump({ count = -1, wrap = false })
end

return M
