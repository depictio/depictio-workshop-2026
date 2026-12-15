-- Turns the Markdown components into the structure styled by theme.scss.
-- theme.scss is the Summit 26 stylesheet; only its last section is specific to this deck.
local lib = dofile(quarto.utils.resolve_path("lib.lua"))
local raw = function(s) return pandoc.RawBlock("html", s) end

local function take(el, key)
  local value = el.attributes[key]
  el.attributes[key] = nil
  return value
end

local function colour(el)
  local c = take(el, "color")
  if c then el.classes:insert("c-" .. c) end
end

-- icon="mdi-x" or logo="path" -> a tile
local function tile(el, kind)
  local icon, logo, photo = take(el, "icon"), take(el, "logo"), take(el, "photo")
  if photo then return string.format('<span class="%s photo">%s</span>', kind, lib.logo(photo, "")) end
  if icon then return string.format('<span class="%s">%s</span>', kind, lib.icon(icon)) end
  if logo then return string.format('<span class="%s logo">%s</span>', kind, lib.logo(logo, "")) end
  return nil
end

local function steps(el)
  if not el.classes:includes("steps") then return end
  for _, block in ipairs(el.content) do
    if block.t == "Div" then block.classes:insert("fragment") end
  end
end

local function stack(el)
  el.classes:insert("col")
  steps(el)
end

local function cols(el)
  local n, widths = take(el, "n"), take(el, "widths")
  local tpl = widths or string.format("repeat(%s, minmax(0, 1fr))", n or 2)
  el.classes:insert("grid")
  el.attributes.style = "grid-template-columns:" .. tpl .. ";" .. (el.attributes.style or "")
  steps(el)
end

local function card(el)
  if el.classes:includes("stat") then return end
  colour(el)
  local title, t, num = take(el, "title"), tile(el, "ct md"), take(el, "num")
  local head = ""
  if t or num then
    head = '<div class="row between">' .. (t or "<span></span>")
      .. (num and '<span class="cnum">' .. lib.esc(num) .. "</span>" or "") .. "</div>"
  end
  if title then head = head .. '<div class="t-h3">' .. lib.esc(title) .. "</div>" end
  local body = pandoc.Div(el.content, pandoc.Attr("", { "cbody" }))
  el.content = pandoc.Blocks({ raw(head), body })
end

local function stat(el)
  colour(el)
  local value, title = take(el, "value"), take(el, "title")
  local head = (tile(el, "ct md") or "") .. '<div class="t-num">' .. lib.esc(value) .. "</div>"
  if title then head = head .. '<div class="t-h3">' .. lib.esc(title) .. "</div>" end
  local body = pandoc.Div(el.content, pandoc.Attr("", { "cbody" }))
  el.classes:insert("card")
  el.content = pandoc.Blocks({ raw(head), body })
end

-- "- [Title]{icon=mdi-x color=y} text": the first span is the title of the row.
local function split_item(item)
  local plain = item[1]
  local title, inlines = nil, pandoc.Inlines({})
  for _, inl in ipairs(plain.content) do
    if not title and inl.t == "Span" and (inl.attributes.icon or inl.attributes.logo) then
      title = inl
    elseif title and #inlines == 0 and inl.t == "Space" then
      -- drop the space after the title
    else
      inlines:insert(inl)
    end
  end
  return title, inlines
end

local function html(inlines)
  return (pandoc.write(pandoc.Pandoc({ pandoc.Plain(inlines) }), "html"):gsub("%s+$", ""))
end

local function row_html(title, inlines, kind)
  local c = title.attributes.color
  local cls = c and (" c-" .. c) or ""
  local t
  if title.attributes.logo then
    t = string.format('<span class="%s%s logo">%s</span>', kind, cls, lib.logo(title.attributes.logo, ""))
  else
    t = string.format('<span class="%s%s">%s</span>', kind, cls, lib.icon(title.attributes.icon))
  end
  local sub = #inlines > 0 and '<span class="sub">' .. html(inlines) .. "</span>" or ""
  return t, '<span class="ttl">' .. html(title.content) .. "</span>" .. sub, cls
end

local function list(el)
  local out = pandoc.Blocks({})
  for _, block in ipairs(el.content) do
    if block.t == "BulletList" then
      for i, item in ipairs(block.content) do
        local title, inlines = split_item(item)
        local t, txt = row_html(title, inlines, "thumb sm")
        local d = pandoc.Div({ raw(t .. '<span class="txt">' .. txt .. "</span>") }, pandoc.Attr("", { "li" }))
        if el.classes:includes("steps") then
          d.classes:insert("fragment")
          -- item i shows with the band i of an annotated code block (```{.term .steps}```)
          if el.classes:includes("annside") then d.attributes["data-fragment-index"] = tostring(i) end
        end
        out:insert(d)
      end
    else
      out:insert(block)
    end
  end
  el.classes:insert("col")
  el.content = out
end

local function flow(el)
  local out, items = pandoc.Blocks({}), nil
  for _, block in ipairs(el.content) do
    if block.t == "BulletList" then items = block.content end
  end
  local step = el.classes:includes("steps")
  for i, item in ipairs(items) do
    local title, inlines = split_item(item)
    local t, txt, cls = row_html(title, inlines, "ct md")
    if i > 1 then
      local a = pandoc.Div({ raw(lib.icon("mdi-arrow-right")) }, pandoc.Attr("", { "arrow" }))
      if step then a.classes:insert("fragment") end
      out:insert(a)
    end
    local d = pandoc.Div({ raw(t .. '<span class="txt">' .. txt .. "</span>") }, pandoc.Attr("", { "card", "col", "flow-step" }))
    if step then d.classes:insert("fragment") end
    out:insert(d)
  end
  el.classes:insert("row")
  el.classes:insert("stretch")
  el.content = out
end

local function person(el)
  local name, photo, flag, site = take(el, "name"), take(el, "photo"), take(el, "flag"), take(el, "site")
  local face = string.format('<img class="face" src="%s" alt="%s">', photo, lib.esc(name))
  if flag then face = face .. string.format('<img class="flag" src="assets/flags/%s.svg" alt="%s">', flag, flag) end
  -- site="Rome": the EMBL site, as a badge on the portrait and a line under the name.
  if site then face = face .. '<img class="flag site" src="assets/brand/embl_mark.png" alt="EMBL">' end
  local sub = site and ('<div class="psite">EMBL ' .. lib.esc(site) .. "</div>") or ""
  el.content:insert(1, raw('<div class="portrait">' .. face .. '</div><div class="pname">' .. lib.esc(name) .. "</div>" .. sub))
end

local function message(el)
  local icon = take(el, "icon")
  if icon then el.content:insert(1, raw(lib.icon(icon))) end
end

local function funding(el)
  local grant = el.classes:includes("compact")
    and '<span class="fsep"></span><span class="t-sm closing-grant">ARISE, H2020 MSCA<br>grant No 945405</span>' or ""
  el.content = pandoc.Blocks({ raw('<div class="fgrp"><span class="flbl">Funding</span><div class="flogos">'
    .. '<img src="assets/img/EMBL_logo_colour_DIGITAL.png" alt="EMBL">'
    .. '<img class="dsc" src="assets/img/EMBL_DSC_logo.svg" alt="EMBL Data Science Centre">'
    .. '<img src="assets/funding/AriseLogo300dpi.png" alt="ARISE">'
    .. '<img class="eu" src="assets/funding/eu_funded_vertical.png" alt="Funded by the European Union">'
    .. '</div></div><span class="fsep"></span><div class="fgrp"><span class="flbl">Partner</span><div class="flogos">'
    .. '<img class="scilife" src="assets/funding/scilifelab_datacentre.svg" alt="SciLifeLab Data Centre">'
    .. "</div></div>" .. grant) })
end

local function rose(_) return raw('<svg class="rose" id="rose-title" aria-hidden="true"></svg>') end

-- ::: {.menti src="https://www.mentimeter.com/.../embed"} -> the live results, in an iframe
-- loaded when the slide opens. Without src, the div's own content is shown (a placeholder).
local function menti(el)
  local src = take(el, "src")
  local src2 = take(el, "src2")
  if not src or src == "" then el.classes:insert("menti-empty"); return el end
  local function frame(u) return string.format('<iframe data-src="%s" title="Live poll results" allowfullscreen loading="lazy"></iframe>', lib.esc(u)) end
  -- src2: a second question of the same poll (Mentimeter embeds one question per iframe)
  if src2 and src2 ~= "" then
    return raw('<div class="menti-live menti-two">' .. frame(src) .. frame(src2) .. '</div>')
  end
  return raw('<div class="menti-live">' .. frame(src) .. '</div>')
end

-- ::: {.docpage src="tutorials/workshop-2026-12/day1/view/#guide" title="..." part=true}
-- -> a lesson page in an iframe, under a bar: previous slide, full screen, open in a
-- new tab, next slide (after.html). Full tab opens the page in the Docs / Depictio
-- panel (after.html), over the whole browser tab. src is relative to the deck's `docs-base`
-- (front matter; default: the published docs). part=true shows only the section the
-- #anchor opens (javascripts/workshop-embed.js in the docs).
-- ::: {.apppage src="dashboards" title="..."} -> the same, for a Depictio page: src is
-- relative to `app-base`, given at render time only (quarto render -M app-base:...),
-- so the server address stays out of the sources. Without it, the div's own content
-- is shown (a placeholder). An absolute src (a public server) needs no app-base.
local DOCS_BASE = "https://depictio.github.io/depictio-docs/latest/"
local APP_BASE = ""
local function framepage(el, kind)
  local app = kind == "app"
  local src = take(el, "src") or ""
  local title = take(el, "title") or (app and "Depictio" or "Training material")
  local part = take(el, "part")
  -- local="dashboard/<id>": the page of the app-base server, shown instead of src when
  -- a render has app-base (local decks); the public deck keeps src.
  local here = take(el, "local")
  if app and here and APP_BASE ~= "" then
    src = here
    title = APP_BASE:gsub("^https?://", ""):gsub("/$", "") .. " › " .. (title:match("› (.*)$") or title)
  end
  -- zoom=0.6: the page is laid out wider (1/zoom) and scaled down to fit the slide;
  -- full screen shows it at its own size. Apps default to 0.6, lesson pages to 1.
  local zoom = tonumber(take(el, "zoom") or (app and "0.6" or "1")) or 1
  if not src:match("^https?://") then
    local base = app and APP_BASE or DOCS_BASE
    if base == "" then el.classes:insert("apppage-empty"); return el end
    src = base .. src
  end
  local page, anchor = src:match("^([^#]*)#?(.*)$")
  local frame = page
  if part and anchor ~= "" then frame = page .. (page:find("?", 1, true) and "&" or "?") .. "only=" .. anchor end
  if anchor ~= "" then frame = frame .. "#" .. anchor end
  local open = anchor ~= "" and (page .. "#" .. anchor) or page
  local btn = function(act, icon, label, cls)
    return string.format('<button type="button" class="df-btn %s" data-df="%s" title="%s">%s<span class="df-l">%s</span></button>',
      cls or "", act, label, lib.icon(icon), label)
  end
  return raw(table.concat({
    '<div class="docpage', app and ' apppage' or '', '"><div class="df-bar">',
    lib.icon(app and "mdi-monitor-dashboard" or "mdi-book-open-page-variant-outline"),
    '<span class="df-title">', lib.esc(title), '</span>',
    btn("prev", "mdi-chevron-left", "Previous slide", "df-nav"),
    string.format('<button type="button" class="df-btn" data-df="tab" data-k="%s" data-url="%s" title="Show it in the panel, over the whole tab">%s<span class="df-l">Full tab</span></button>',
      app and "app" or "docs", lib.esc(frame:gsub("[?&]only=[^&#]*", ""):gsub("%?#", "#"):gsub("%?$", "")), lib.icon("mdi-arrow-expand")),
    string.format('<a class="df-btn" href="%s" target="_blank" rel="noopener" title="Open in a new tab">%s<span class="df-l">New tab</span></a>', lib.esc(open), lib.icon("mdi-open-in-new")),
    btn("next", "mdi-chevron-right", "Next slide", "df-nav"),
    string.format('</div><div class="df-view" style="--z:%s"><iframe data-src="%s" title="%s"%s></iframe></div></div>', zoom, lib.esc(frame), lib.esc(title),
      app and ' allow="clipboard-write; fullscreen"' or ''),
  }))
end
local function docpage(el) return framepage(el, "doc") end
local function apppage(el) return framepage(el, "app") end

-- ::: {.workspace doc="tutorials/workshop-2026-12/day1/view/#multiqc" app="dashboards"} -> the place, on
-- this slide, where the docs and the Depictio server show side by side (after.html).
-- doc= and app= are optional: without them each side follows the slides.
local function workspace(el)
  local doc, app = take(el, "doc"), take(el, "app")
  return raw(string.format('<div class="ws-slot"%s%s></div>',
    doc and (' data-doc="' .. lib.esc(doc) .. '"') or "", app and (' data-app="' .. lib.esc(app) .. '"') or ""))
end

local HANDLERS = {
  funding = funding, stack = stack, cols = cols, card = card, stat = stat, list = list, flow = flow, person = person, message = message,
}

local function div(el)
  if el.classes:includes("rose") then return rose(el) end
  if el.classes:includes("menti") then return menti(el) end
  if el.classes:includes("docpage") then return docpage(el) end
  if el.classes:includes("apppage") then return apppage(el) end
  if el.classes:includes("workspace") then return workspace(el) end
  for class, handler in pairs(HANDLERS) do
    if el.classes:includes(class) then handler(el) end
  end
  return el
end

-- A looping, muted clip. poster= shows a still before it plays; fit= and pos= set
-- object-fit and object-position; label= is read by screen readers.
local function video(im)
  local style = ""
  if im.attributes.fit then style = style .. "object-fit:" .. im.attributes.fit .. ";" end
  if im.attributes.pos then style = style .. "object-position:" .. im.attributes.pos .. ";" end
  return string.format('<video data-autoplay muted loop playsinline preload="metadata"%s%s%s src="%s"></video>',
    im.attributes.poster and string.format(' poster="%s"', lib.esc(im.attributes.poster)) or "",
    im.attributes.label and string.format(' aria-label="%s"', lib.esc(im.attributes.label)) or "",
    style ~= "" and string.format(' style="%s"', style) or "", lib.esc(im.src))
end

-- ![](x.mp4){.frame} or ![](x.jpg){.frame height=300}: a browser frame around the media.
-- On a Summit-style slide: .nobar drops the browser bar, .nozoom keeps a clip in place,
-- box= styles the frame itself, and ![](x.mp4){.bare} is the clip alone (a bento tile).
local function para(p)
  if #p.content ~= 1 or p.content[1].t ~= "Image" then return nil end
  local im = p.content[1]
  local src = im.src
  if im.classes:includes("bare") and src:match("%.mp4$") then return raw(video(im)) end
  if not im.classes:includes("frame") then return nil end
  local bar = not im.classes:includes("nobar")
  local box = im.attributes.box and string.format(' style="%s"', lib.esc(im.attributes.box)) or ""
  local extra = ""
  for _, class in ipairs(im.classes) do
    if class ~= "frame" and class ~= "nobar" and class ~= "nozoom" then extra = extra .. " " .. class end
  end
  if src:match("%.mp4$") then
    local zoom = im.classes:includes("nozoom") and "" or " zoomable"
    local plain = extra == "" and not im.attributes.poster and not im.attributes.box
    local cls = "frame" .. (bar and " bar" or "") .. zoom .. (plain and " clip" or extra)
    return raw(string.format('<div class="%s"%s>%s</div>', cls, box, video(im)))
  end
  if im.attributes.box or not bar then
    local st = im.attributes.style and string.format(' style="%s"', lib.esc(im.attributes.style)) or ""
    return raw(string.format('<div class="frame%s%s"%s><img src="%s" alt="%s"%s></div>',
      bar and " bar" or "", extra, box, lib.esc(src), lib.esc(im.attributes.label or ""), st))
  end
  local h = im.attributes.height
  local style = h and string.format(' style="height:%spx;width:auto"', h:gsub("px", "")) or ""
  return raw(string.format('<div class="frame bar shot%s"><img src="%s" alt=""%s></div>', extra, src, style))
end

-- ```{.term}``` : a terminal as on the Summit 26 slides. A line starting with "$ " gets the
-- green prompt, ==x== marks the part that matters (orange), ~~x~~ a flag (blue).
-- .framed puts it in a browser frame; style= styles the terminal itself.
-- .console draws it dark, as a real terminal: the command lines (a "$ " line and its
-- " \\" continuations) stand out, and each output line takes the colour the CLI prints
-- it in, from its first character: ✓ ok, • info, ! warn, ✗ error, │ ┃ table, … elided.
-- A line ending in " [[N]]" (N = 1..6) gets the band of group N and its number: the
-- code half of an annotated slide, whose .annside list uses the same colours.
local KINDS = { ["✓"] = "ok", ["•"] = "info", ["!"] = "warn", ["✗"] = "err", ["│"] = "tbl", ["┃"] = "tbl", ["…"] = "dim", ["#"] = "cmt" }
local function term(cb)
  if not cb.classes:includes("term") then return nil end
  local console = cb.classes:includes("console")
  local lines = {}
  local cont, prevgrp = false, nil
  for line in (cb.text .. "\n"):gmatch("(.-)\n") do
    local grp = line:match("%s*%[%[(%d)%]%]%s*$")
    if grp then line = line:gsub("%s*%[%[%d%]%]%s*$", "") end
    local kind
    if console then
      if line:match("^%$ ") or cont then kind = "cmd"
      else
        local first = line:match("^%s*([%z\1-\127\194-\244][\128-\191]*)")
        kind = (first and KINDS[first]) or "out"
      end
      cont = (kind == "cmd") and line:match("\\%s*$") ~= nil
    end
    line = lib.esc(line)
    line = line:gsub("^%$ ", '<span class="p">$</span> ')
    line = line:gsub("==(.-)==", '<span class="hi">%1</span>')
    line = line:gsub("~~(.-)~~", '<span class="s">%1</span>')
    if grp then
      local head = grp ~= prevgrp
      local frag = cb.classes:includes("steps") and string.format(' fragment" data-fragment-index="%s', grp) or ""
      line = string.format('<span class="ln g%s%s%s%s">%s%s</span>', grp, kind and (" " .. kind) or "", head and " gh" or "", frag,
        head and string.format('<span class="gn">%s</span>', grp) or "", line)
    elseif kind then
      line = string.format('<span class="ln %s">%s</span>', kind, line)
    end
    prevgrp = grp
    lines[#lines + 1] = line
  end
  if console or cb.text:match("%[%[%d%]%]") then
    for i, l in ipairs(lines) do
      if not l:match('^<span class="ln') then lines[i] = '<span class="ln">' .. l .. '</span>' end
    end
  end
  local style = cb.attributes.style and string.format(' style="%s"', lib.esc(cb.attributes.style)) or ""
  local cls = "code" .. (console and " console" or "") .. (cb.classes:includes("dark") and " dark" or "") .. (cb.text:match("%[%[%d%]%]") and " ann" or "")
  local code = string.format('<div class="%s" data-id="term"%s><div>%s</div></div>', cls, style, table.concat(lines, cls ~= "code" and "" or "\n"))
  if cb.classes:includes("framed") then
    local box = cb.attributes.box and string.format(' style="%s"', lib.esc(cb.attributes.box)) or ""
    code = string.format('<div class="frame bar term"%s>%s</div>', box, code)
  end
  return raw(code)
end

-- ::: {.mt title="metadata" icon="mdi-table" key="sample" hl="A,B"} + a pipe table:
-- a data collection drawn as a small table. key= marks the linking column; rows whose
-- first cell is listed in hl= get the class "hit" (the rows a filter keeps).
local function mt(el)
  local tbl
  for _, b in ipairs(el.content) do if b.t == "Table" then tbl = b end end
  if not tbl then return nil end
  local title, icon, key, hl = take(el, "title"), take(el, "icon"), take(el, "key"), take(el, "hl")
  local hits = {}
  for v in (hl or ""):gmatch("[^,]+") do hits[v] = true end
  local cols, keycol = {}, nil
  local out = {}
  local function cell(c) return pandoc.utils.stringify(c.contents) end
  local head = tbl.head.rows[1]
  out[#out + 1] = "<thead><tr>"
  for i, c in ipairs(head.cells) do
    local txt = cell(c)
    cols[i] = txt
    if txt == key then keycol = i end
    out[#out + 1] = string.format('<th%s>%s</th>', i == keycol and ' class="key"' or "", lib.esc(txt))
  end
  out[#out + 1] = "</tr></thead><tbody>"
  for _, row in ipairs(tbl.bodies[1].body) do
    local first = cell(row.cells[1])
    out[#out + 1] = string.format('<tr%s>', hits[first] and ' class="hit"' or "")
    for i, c in ipairs(row.cells) do
      out[#out + 1] = string.format('<td%s>%s</td>', i == keycol and ' class="key"' or "", lib.esc(cell(c)))
    end
    out[#out + 1] = "</tr>"
  end
  out[#out + 1] = "</tbody>"
  local h = title and string.format('<div class="mt-h">%s<span>%s</span></div>', icon and lib.icon(icon) or "", lib.esc(title)) or ""
  local blocks = pandoc.Blocks({ raw(h .. '<table>' .. table.concat(out) .. "</table>") })
  for _, b in ipairs(el.content) do if b.t ~= "Table" then blocks:insert(b) end end
  el.content = blocks
  return el
end

-- A slide ported from the Summit 26 deck (.port) is built from plain divs and spans:
-- the components above are not applied there, only the media and terminal blocks.
local function components(doc)
  if doc.meta["docs-base"] then
    DOCS_BASE = pandoc.utils.stringify(doc.meta["docs-base"]):gsub("/*$", "/")
  end
  if doc.meta["app-base"] then
    local b = pandoc.utils.stringify(doc.meta["app-base"])
    if b ~= "" then APP_BASE = b:gsub("/*$", "/") end
  end
  -- The Docs / Depictio panel (after.html) reads both addresses from here.
  -- app-pages: [[slide id, page], ...], local only (local/workshop.yml): the page the
  -- Depictio side opens from that slide on.
  local function js(v) return '"' .. tostring(v):gsub('[\\"<>]', function(c) return string.format("\\u%04x", c:byte()) end) .. '"' end
  local pages = {}
  for _, pair in ipairs(doc.meta["app-pages"] or {}) do
    if #pair == 2 then
      table.insert(pages, "[" .. js(pandoc.utils.stringify(pair[1])) .. "," .. js(pandoc.utils.stringify(pair[2])) .. "]")
    end
  end
  quarto.doc.include_text("after-body", string.format(
    '<script>window.DEPICTIO_DECK_CONFIG = { docs: %s, app: %s, pages: [%s] };</script>',
    js(DOCS_BASE), js(APP_BASE), table.concat(pages, ",")))
  local port = false
  for i, block in ipairs(doc.blocks) do
    if block.t == "Header" and block.level <= 2 then
      port = block.classes:includes("port")
    else
      local function divs(el)
        if el.classes:includes("mt") then return mt(el) end
        if el.classes:includes("menti") then return menti(el) end
        if el.classes:includes("docpage") then return docpage(el) end
        if el.classes:includes("apppage") then return apppage(el) end
        if el.classes:includes("workspace") then return workspace(el) end
        if not port then return div(el) end
      end
      local f = { Div = divs, Para = para, CodeBlock = term }
      doc.blocks[i] = pandoc.Pandoc({ block }):walk(f).blocks[1]
    end
  end
  return doc
end

-- "# Title {short= icon= time=}" opens a part: a divider, then its colour, pill and
-- footer label on every slide that follows. "## Title {pill= pill-icon= sub= mark=}"
local function parts(doc)
  local list_ = {}
  for _, block in ipairs(doc.blocks) do
    if block.t == "Header" and block.level == 1 then
      list_[#list_ + 1] = { name = block.attributes.short or pandoc.utils.stringify(block), icon = block.attributes.icon }
    end
  end
  local out, current, n, cur = pandoc.Blocks({}), 0, 0, nil

  local function flush()
    if not cur then return end
    out:insert(cur.header)
    out:insert(raw('<div class="canvas' .. (cur.canvas and (" " .. lib.esc(cur.canvas)) or "") .. '">' .. cur.open))
    -- A slide ported from the Summit 26 deck (.port) is written as divs and spans that
    -- mirror that deck's HTML, so its text must not be wrapped in paragraphs.
    if cur.header.classes:includes("port") then
      cur.body = pandoc.Blocks(cur.body):walk({ Para = function(p) return pandoc.Plain(p.content) end })
    end
    out:extend(cur.body)
    if cur.foot then
      out:insert(raw(string.format(
        '<div class="dp-foot"><img class="dp" src="assets/brand/depictio_wordmark.svg" alt="Depictio"><span class="lbl">%s</span><span class="rt"><img class="embl" src="assets/img/EMBL_logo_colour_DIGITAL.png" alt="EMBL"><img class="dsc" src="assets/img/EMBL_DSC_logo.svg" alt="EMBL Data Science Centre"><span class="no">%d</span></span></div>',
        current > 0 and (list_[current].name:match("^%d") and lib.esc(list_[current].name) or (current .. " · " .. lib.esc(list_[current].name))) or "", n)))
    end
    out:insert(raw("</div>"))
    out:extend(cur.notes)
    cur = nil
  end

  for _, block in ipairs(doc.blocks) do
    if block.t == "Header" and block.level <= 2 then
      flush()
      n = n + 1
      if block.level == 1 then
        current = current + 1
        local time = take(block, "time")
        block.attributes.short, block.attributes.icon = nil, nil
        block.level = 2
        block.classes:insert("part")
        block.classes:insert("p" .. current)
        local items = {}
        for i, part in ipairs(list_) do
          items[#items + 1] = string.format('<span class="%s">%s%s</span>', i == current and "now" or "", lib.icon(part.icon), lib.esc(part.name))
        end
        cur = { header = block, foot = false, body = pandoc.Blocks({}), notes = pandoc.Blocks({}),
          open = string.format('<div class="part-main"><span class="pill">%s</span><div class="t-display">%s</div><div class="ptime">%s</div><div class="roadmap">%s</div></div><svg class="part-logo part-rose" data-rose="loading" aria-hidden="true"></svg>',
            -- "# 3. Title" is an episode of the training material: its pill says so
            (pandoc.utils.stringify(block.content):match("^(%d+)%.%s") and ("Episode " .. pandoc.utils.stringify(block.content):match("^(%d+)%.%s") .. " of the training material") or string.format("Part %d of %d", current, #list_)),
            html(block.content), lib.esc(time or ""), table.concat(items)) }
      else
        local pill, picon, sub, mark = take(block, "pill"), take(block, "pill-icon"), take(block, "sub"), take(block, "mark")
        local markicon, canvas = take(block, "mark-icon"), take(block, "canvas")
        local bare = block.classes:includes("cover") or block.classes:includes("no-head")
        if current > 0 then block.classes:insert("p" .. current) end
        local open = ""
        if not bare then
          local part = list_[current]
          if pill or part then
            open = string.format('<span class="pill corner">%s%s</span>', lib.icon(picon or (part and part.icon) or "mdi-circle-medium"), lib.esc(pill or part.name))
          end
          local txt = '<div class="t-h1">' .. html(block.content) .. "</div>"
          if sub then txt = txt .. '<div class="t-sm">' .. lib.esc(sub) .. "</div>" end
          if mark then
            open = open .. string.format('<div class="head brand"><img class="mark" src="%s" alt=""><div class="htxt">%s</div></div>', mark, txt)
          elseif markicon then
            open = open .. string.format('<div class="head brand"><span class="i i-%s mark"></span><div class="htxt">%s</div></div>', lib.esc(markicon), txt)
          else
            open = open .. '<div class="head">' .. txt .. "</div>"
          end
        end
        cur = { header = block, foot = not block.classes:includes("no-foot"), body = pandoc.Blocks({}), notes = pandoc.Blocks({}), open = open, canvas = canvas }
      end
    elseif cur and block.t == "Div" and block.classes:includes("notes") then
      cur.notes:insert(block)
    elseif cur then
      cur.body:insert(block)
    else
      out:insert(block)
    end
  end
  flush()
  doc.blocks = out
  return doc
end

-- [the code is in the Zoom chat]{.mcode} inside a .pollbar: the public deck keeps that text. A local
-- render with `menti-code` set (local/workshop.yml, gitignored) replaces the bar by a large block
-- with the code and, if local/menti-qr.svg exists, its QR code (make_qr.py of menti.com/<code>).
local function menti_code(doc)
  local code = doc.meta["menti-code"] and pandoc.utils.stringify(doc.meta["menti-code"]) or ""
  return doc:walk({
    Span = function(sp)
      if code == "" and sp.classes:includes("mcode") then return sp.content end
      return nil
    end,
    Div = function(d)
      if code == "" or not d.classes:includes("pollbar") then return nil end
      local has = false
      d:walk({ Span = function(sp) if sp.classes:includes("mcode") then has = true end end })
      if not has then return nil end
      local qr = ""
      local f = io.open("local/menti-qr.svg", "r")
      if f then
        qr = '<div style="width:96px;height:96px;flex:none;background:#fff;border-radius:10px;padding:3px;">' .. f:read("*a"):gsub("^<%?xml.-%?>", "") .. '</div>'
        f:close()
      end
      local hint = d.attributes["hint"] or ""
      if hint ~= "" then hint = '<span style="font-weight:400;color:#868e96;"> · ' .. hint .. '</span>' end
      return pandoc.RawBlock("html",
        '<div class="mcbox" style="flex:none;display:flex;justify-content:center;align-items:center;gap:24px;margin-top:8px;">'
        .. qr ..
        '<div><div style="font-size:19px;font-weight:600;color:#5b5b7a;line-height:1.2;">Answer on <b>menti.com</b>, code' .. hint .. '</div>'
        .. '<div style="font-size:52px;font-weight:800;letter-spacing:.02em;color:#0B0B2B;line-height:1.1;font-variant-numeric:tabular-nums;white-space:nowrap;">' .. code .. '</div></div></div>')
    end,
  })
end

-- Local decks only: join.js writes the server address and the Mentimeter code on the slides
-- and adds the M key card. Nothing is included without local/workshop.yml.
local function join(doc)
  local function meta(k) return doc.meta[k] and pandoc.utils.stringify(doc.meta[k]) or "" end
  local code, app = meta("menti-code"), meta("app-base")
  if code == "" and app == "" then return doc end
  local function read(path)
    local f = io.open(path, "r")
    if not f then return "" end
    local c = f:read("*a"); f:close(); return c
  end
  local function js(v) return '"' .. tostring(v):gsub('[\\"<>\n\r]', function(c) return string.format("\\u%04x", c:byte()) end) .. '"' end
  quarto.doc.include_text("after-body", string.format("<script>window.DEPICTIO_JOIN = { code: %s, app: %s, qr: %s };\n%s</script>",
    js(code), js(app), js((read("local/menti-qr.svg"):gsub("^<%?xml.-%?>", ""))), read(quarto.utils.resolve_path("join.js"))))
  return doc
end

return { { Pandoc = menti_code }, { Pandoc = join }, { Pandoc = components }, { Pandoc = parts } }
