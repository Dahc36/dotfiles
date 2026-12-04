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

rex.action{
  name  = "open_editor",
  title = "Open Editor Here",
  run   = function()
    local terminal, err = rex.block.call("com.superlogical.terminal", "pwd", {})
    if err ~= nil then error(err, 0) end
    local dir = path_of(terminal.pwd)
    if dir == nil then error("the pane reports no local directory: " .. terminal.pwd, 0) end
    local editor, err = rex.exec({ "/usr/local/bin/code", "." }, { cwd = dir })
    if err ~= nil then error(err, 0) end
    if not editor.ok then error(editor.stderr, 0) end
  end,
}
rex.bind("cmd+e", "open_editor")
