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
local function mac_actions_listed_on(mac_actions_page)
  local ROW_PATTERN = 'data%-entry="(.-)"[^\n]- | `(.-)`[^\n]- |([^\n]*)'
  local actions = {}
  for title, name, shortcut_cell in mac_actions_page:gmatch(ROW_PATTERN) do
    local keys = {}
    for key in shortcut_cell:gmatch("`(.-)`") do
      table.insert(keys, key)
    end
    table.insert(actions, { name = name, title = title, keys = keys })
  end
  return actions
end

local function built_in_shortcuts(mac_actions)
  local shortcuts = {}
  for _, action in ipairs(mac_actions) do
    for _, key in ipairs(action.keys) do
      table.insert(shortcuts, {
        key = key,
        action_title = action.title,
        action_name = action.name,
        source = "built-in",
      })
    end
  end
  return shortcuts
end

local function keymap_of_init_lua()
  local keymap, why_not = rex.call("client.keymap", {})
  if keymap == nil then
    error("The bindings of init.lua could not be listed: " .. why_not, 0)
  end
  return keymap
end

local function init_lua_shortcuts(keymap, mac_actions)
  local title_of = {}
  for _, action in ipairs(mac_actions) do
    title_of[action.name] = action.title
  end
  for _, action in ipairs(keymap.actions or {}) do
    title_of[action.name] = action.title
  end

  local shortcuts = {}
  for _, binding in ipairs(keymap.bindings or {}) do
    table.insert(shortcuts, {
      key = table.concat(binding.keys, ">"),
      action_title = title_of[binding.action] or binding.action,
      action_name = binding.action,
      arguments = binding.args,
      source = binding.source,
    })
  end
  return shortcuts
end

local function with_shortcuts_of_a_key_together(shortcuts)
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

local function action_with_arguments(shortcut)
  local argument_names = {}
  for name in pairs(shortcut.arguments or {}) do
    table.insert(argument_names, name)
  end
  table.sort(argument_names)

  local parts = { shortcut.action_name }
  for _, name in ipairs(argument_names) do
    local value = shortcut.arguments[name]
    local written = type(value) == "string" and value or rex.json.encode(value)
    table.insert(parts, name .. "=" .. written)
  end
  return table.concat(parts, "  ")
end

local function rows(shortcuts)
  local items = {}
  for position, shortcut in ipairs(shortcuts) do
    table.insert(items, {
      id = tostring(position),
      title = shortcut.key .. "  " .. shortcut.action_title,
      subtitle = action_with_arguments(shortcut),
      detail = shortcut.source,
    })
  end
  return items
end

local function show_keyboard_shortcuts()
  local mac_actions = mac_actions_listed_on(download_mac_actions_page())
  local built_in = built_in_shortcuts(mac_actions)
  if #built_in == 0 then
    error("The Mac Actions page lists no shortcuts: " .. MAC_ACTIONS_URL, 0)
  end

  local shortcuts = init_lua_shortcuts(keymap_of_init_lua(), mac_actions)
  for _, shortcut in ipairs(built_in) do
    table.insert(shortcuts, shortcut)
  end

  local picked, why_not, detail = rex.ui.pick{
    title       = "Keyboard Shortcuts",
    placeholder = "Filter by shortcut or action",
    items       = rows(with_shortcuts_of_a_key_together(shortcuts)),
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
