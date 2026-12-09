rex.action{
  name  = "default_shortcuts",
  title = "Open Default Shortcuts",
  run   = function()
    rex.client.queue("client.url.open", {
      url = "https://www.superlogical.com/rex/docs/reference/mac-actions",
    })
  end,
}

-- The terminal reports its directory as a URL, such as file://host/Users/me/my%20code.
local function path_of(url)
  local path = url:match("^file://[^/]*(/.*)$")
  if path == nil then return nil end
  return (path:gsub("%%(%x%x)", function(hex)
    return string.char(tonumber(hex, 16))
  end))
end

local function reported_directory()
  local terminal, err = rex.block.call("com.superlogical.terminal", "pwd", {})
  if err ~= nil then error(err, 0) end
  return terminal.pwd
end

local function run_code_here(args)
  local reported = reported_directory()
  local dir = path_of(reported)
  if dir == nil then error("the pane reports no local directory: " .. reported, 0) end
  local editor, err = rex.exec({ "/usr/local/bin/code", unpack(args) }, { cwd = dir })
  if err ~= nil then error(err, 0) end
  if not editor.ok then error(editor.stderr, 0) end
end

rex.action{
  name  = "open_editor",
  title = "Open Editor Here",
  run   = function() run_code_here({ "." }) end,
}
rex.bind("cmd+e", "open_editor")

rex.action{
  name  = "open_editor_reuse_window",
  title = "Open Editor Here, Reusing Window",
  run   = function() run_code_here({ "--reuse-window", "." }) end,
}
rex.bind("cmd+shift+e", "open_editor_reuse_window")

-- The directory arrives as a URL or as a plain path, and / has no last component.
local function directory_name(reported)
  local path = path_of(reported) or reported
  return path:match("([^/]+)/*$") or "/"
end

local function tab_focused_on(block_id)
  local view, err = rex.session.view{}
  if err ~= nil then error(err, 0) end
  for _, tab in ipairs(view.windows or {}) do
    if tab.focused_block_id == block_id then return tab end
  end
  error("no tab holds the focused pane", 0)
end

local function rename_tab_to_directory(ctx)
  local reported = reported_directory()
  if reported == nil then error("the pane reports no directory", 0) end
  local _, err = rex.session.set_window_label{
    window_id = tab_focused_on(ctx.block_id).window_id,
    label     = directory_name(reported),
  }
  if err ~= nil then error(err, 0) end
end

rex.action{
  name  = "rename_tab_to_directory",
  title = "Rename Tab to Directory",
  run   = rename_tab_to_directory,
}
rex.bind("cmd+shift+r", "rename_tab_to_directory")
