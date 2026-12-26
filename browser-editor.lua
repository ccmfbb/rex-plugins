-- Open editable text and code files from Rex's File browser in Neovim on Enter.

local editable_application_types = {
  ["application/ecmascript"] = true,
  ["application/javascript"] = true,
  ["application/json"] = true,
  ["application/ld+json"] = true,
  ["application/sql"] = true,
  ["application/toml"] = true,
  ["application/x-bat"] = true,
  ["application/x-fishscript"] = true,
  ["application/x-javascript"] = true,
  ["application/x-perl"] = true,
  ["application/x-php"] = true,
  ["application/x-python"] = true,
  ["application/x-ruby"] = true,
  ["application/x-sh"] = true,
  ["application/x-shellscript"] = true,
  ["application/x-sql"] = true,
  ["application/x-yaml"] = true,
  ["application/xml"] = true,
  ["application/yaml"] = true,
}

rex.bind("enter", function(context)
  if not context.block_id then return false end
  local description = rex.session.describe_block{ block_id = context.block_id }
  if not description or description.block.flavor ~= "com.superlogical.fs.browser" then return false end

  local browser = rex.block(context.block_id)
  local screen = browser:format{ area = { from = { tag = "active", x = 0, y = 0 } }, trim = true }
  local last_line = screen and screen.content:match("([^\n]+)%s*$") or ""
  if last_line:match("^Rename:") then return false end

  local selection = browser:selected()
  local entry = selection and selection.items and selection.items[1]
  if not entry or (entry.kind ~= "file" and entry.kind ~= "link") then return false end

  local media_type = entry.mime or ""
  local is_editable = media_type == "" or media_type:sub(1, 5) == "text/" or editable_application_types[media_type]
  if not is_editable then return false end

  local size = browser:size()
  local width = size.columns * (size.cell_width_px or 10)
  local height = size.rows * (size.cell_height_px or 20)
  local direction = width >= height and "horizontal" or "vertical"

  rex.session.new_split{
    anchor_id = context.block_id,
    direction = direction,
    side = "after",
    ratio = 0.5,
    focus = true,
    layout = rex.layout.block{
      flavor = "com.superlogical.terminal.shell",
      label = entry.name,
      options = {
        command = { "nvim", entry.path },
        cwd = entry.path:match("^(.+)/[^/]+$") or "/",
      },
    },
  }
  return true
end)
