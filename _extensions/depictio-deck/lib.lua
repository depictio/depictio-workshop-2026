-- Shared helpers: icons are the CSS-mask glyphs of _icons.scss, logos are images.
local M = {}

function M.esc(s)
  return (tostring(s):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"):gsub('"', "&quot;"))
end

function M.icon(name)
  return '<span class="i i-' .. M.esc(name) .. '"></span>'
end

function M.logo(path, alt)
  return string.format('<img src="%s" alt="%s">', M.esc(path), M.esc(alt or ""))
end

return M
