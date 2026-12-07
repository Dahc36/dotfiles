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

local function run_code_here(args)
  local terminal, err = rex.block.call("com.superlogical.terminal", "pwd", {})
  if err ~= nil then error(err, 0) end
  local dir = path_of(terminal.pwd)
  if dir == nil then error("the pane reports no local directory: " .. terminal.pwd, 0) end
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
