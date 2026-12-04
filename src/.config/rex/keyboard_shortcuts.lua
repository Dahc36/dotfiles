local MAC_ACTIONS_URL = "https://www.superlogical.com/rex/docs/reference/mac-actions.md"

local function download_mac_actions_page()
  local TIMEOUT_SECONDS = 10
  local download, never_ran = rex.exec({
    "curl", "--fail", "--silent", "--show-error",
    "--max-time", tostring(TIMEOUT_SECONDS),
    MAC_ACTIONS_URL,
  })
  if download == nil then error(never_ran, 0) end
  if not download.ok then
    error("The Mac Actions page could not be downloaded: " .. download.stderr, 0)
  end
  return download.stdout
end

-- A row of the page's tables reads:
-- | <span id="action-client-close" data-entry="Close"></span>Close … | `client.close` … | … Default shortcut:</span>`cmd+w`, `q` |
local function built_in_shortcuts(mac_actions_page)
  local shortcuts = {}
  for line in mac_actions_page:gmatch("[^\n]+") do
    local action_title = line:match('data%-entry="(.-)"')
    local action_name = line:match(" | `(.-)`")
    local shortcut_cell = line:match("Default shortcut:</span>(.*)") or ""
    for key in shortcut_cell:gmatch("`(.-)`") do
      table.insert(shortcuts, {
        key = key,
        action_title = action_title,
        action_name = action_name,
      })
    end
  end
  return shortcuts
end

local function with_rows_of_a_key_together(shortcuts)
  local keys = {}
  local shortcuts_of = {}
  for _, shortcut in ipairs(shortcuts) do
    if shortcuts_of[shortcut.key] == nil then
      shortcuts_of[shortcut.key] = {}
      table.insert(keys, shortcut.key)
    end
    table.insert(shortcuts_of[shortcut.key], shortcut)
  end

  local together = {}
  for _, key in ipairs(keys) do
    for _, shortcut in ipairs(shortcuts_of[key]) do
      table.insert(together, shortcut)
    end
  end
  return together
end

local function rows(shortcuts)
  local items = {}
  for position, shortcut in ipairs(shortcuts) do
    table.insert(items, {
      id = tostring(position),
      title = shortcut.key .. "  " .. shortcut.action_title,
      subtitle = shortcut.action_name,
      detail = "built-in",
    })
  end
  return items
end

local function show_keyboard_shortcuts()
  local shortcuts = built_in_shortcuts(download_mac_actions_page())
  if #shortcuts == 0 then
    error("The Mac Actions page lists no shortcuts: " .. MAC_ACTIONS_URL, 0)
  end

  local picked, why_not, detail = rex.ui.pick{
    title       = "Keyboard Shortcuts",
    placeholder = "Filter by shortcut or action",
    items       = rows(with_rows_of_a_key_together(shortcuts)),
  }
  local list_was_shown = picked ~= nil or why_not == "cancelled" or why_not == "timeout"
  if not list_was_shown then
    error("The list of shortcuts could not be shown: " .. (detail or why_not), 0)
  end
end

rex.action{
  name  = "keyboard_shortcuts",
  title = "Keyboard Shortcuts…",
  run   = show_keyboard_shortcuts,
}
