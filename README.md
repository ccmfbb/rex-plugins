# rex-plugins

Lua plugins for [Rex](https://www.superlogical.com/rex).

| Plugin | What it does |
|---|---|
| `browser-editor.lua` | Pressing `Enter` on text or code files in Rex's File browser opens them in `nvim` in a fresh split beside the browser (horizontally when wider than tall, vertically otherwise). Directories, `Rename:` prompts, and non-text files (images, PDFs, archives) pass through to Rex's defaults. |
| `browser-markdown.lua` | Pressing `Shift+Enter` on Markdown files (`.md`, `.markdown`, `.mdx`, `.mkd`, `.mdown`) in Rex's File browser previews them in [`leaf`](https://github.com/DeepanshuMishraa/leaf) in a fresh split beside the browser, with live reload on save, GFM tables, Mermaid diagrams, and math. Non-Markdown files and `Rename:` prompts pass through to Rex's defaults. |

## Install

Clone this repo and load the plugins you want from `~/.config/rex/init.lua`:

```lua
dofile(os.getenv("HOME") .. "/rex-plugins/browser-editor.lua")
dofile(os.getenv("HOME") .. "/rex-plugins/browser-markdown.lua")
```

Then reload Rex:

```sh
rex config reload
```

## Requirements

- Rex `1.1.0-preview.2` or newer (API revision 62+ for `com.superlogical.fs.selected`).
- `nvim` available on your shell's `PATH` (for `browser-editor.lua`).
- `leaf` ([`DeepanshuMishraa/leaf`](https://github.com/DeepanshuMishraa/leaf)) available on your shell's `PATH` (for `browser-markdown.lua`). Optionally run `leaf rex install` to also register Leaf's Rex command-palette actions and session-resume rules.
