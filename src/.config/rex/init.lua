rex.action{
  name  = "default_shortcuts",
  title = "Open Default Shortcuts",
  run   = function()
    rex.client.queue("client.url.open", {
      url = "https://www.superlogical.com/rex/docs/reference/mac-actions",
    })
  end,
}
