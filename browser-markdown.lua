-- Preview Markdown files from Rex's File browser in tkmp on Shift+Enter.

local markdown_media_types = {
  ["text/markdown"] = true,
  ["text/x-markdown"] = true,
}

local function is_markdown(entry)
  local media_type = entry.mime or ""
  if media_type == "inode/directory" then return false end
  if markdown_media_types[media_type] then return true end
  local name = (entry.name or ""):lower()
  return name:match("%.md$") ~= nil
    or name:match("%.markdown$") ~= nil
    or name:match("%.mdx$") ~= nil
    or name:match("%.mkd$") ~= nil
    or name:match("%.mdown$") ~= nil
end

rex.bind("shift+enter", function(context)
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
  if not is_markdown(entry) then return false end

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
        command = { "tkmp", entry.path },
        cwd = entry.path:match("^(.+)/[^/]+$") or "/",
      },
    },
  }
  return true
end)
