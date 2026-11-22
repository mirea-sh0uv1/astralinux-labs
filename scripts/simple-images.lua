local function trim(s)
  return (s:gsub("^%s+", ""):gsub("%s+$", ""))
end

local function is_image_file(s)
  local low = s:lower()
  return low:match("%.png$") or low:match("%.jpe?g$") or low:match("%.webp$") or low:match("%.gif$") or low:match("%.svg$")
end

local function resolve_path(name)
  local clean = trim(name):gsub("^[!%[%s]+", ""):gsub("[%]]+$", "")
  local f = io.open(clean, "r")
  if f then f:close(); return clean end

  local in_assets = "assets/" .. clean
  f = io.open(in_assets, "r")
  if f then f:close(); return in_assets end

  return nil
end

function Para(el)
  local raw = pandoc.utils.stringify(el)
  if not raw:find("![[", 1, true) then
    return el
  end

  -- Весь текст вне [[...]] считаем общей подписью к первому скриншоту блока
  local outside = raw:gsub("!%[%[.-%]%]", ""):gsub("%[%[.-%]%]", "")
  outside = trim(outside:gsub("[!%[%]]", ""))

  local blocks = {}
  local used_outside = false

  for bracketed in raw:gmatch("%[%[([^%[%]]+)%]%]") do
    local left, right = bracketed:match("^([^|]+)|?(.*)$")
    left = trim(left or "")
    right = trim(right or "")

    local file_part, inline_cap
    if is_image_file(left) then
      file_part, inline_cap = left, right
    elseif is_image_file(right) then
      file_part, inline_cap = right, left
    else
      file_part, inline_cap = left, right
    end

    local src = resolve_path(file_part)
    if src then
      local cap_text = ""
      if not used_outside and outside ~= "" then
        cap_text = outside
        used_outside = true
      end
      if inline_cap ~= "" and not inline_cap:match("^%d+$") then
        cap_text = trim(cap_text .. " " .. inline_cap)
      end
      cap_text = trim(cap_text:gsub("^[|%s%-:]+", ""):gsub("[|%s]+$", ""))

      local caption = {}
      if cap_text ~= "" then
        caption = { pandoc.Str(cap_text) }
      end

      local attrs = pandoc.Attr("", {}, {{"width", "100%"}})
      local img = pandoc.Image({}, src, "", attrs)

      local fig_caption = pandoc.Caption({})
      if cap_text ~= "" then
        fig_caption = pandoc.Caption({ pandoc.Plain({ pandoc.Str(cap_text) }) })
      end

      table.insert(blocks, pandoc.Figure({ pandoc.Plain({ img }) }, fig_caption))
    else
      io.stderr:write("WARNING: image not found: " .. tostring(file_part) .. "\n")
    end
  end

  if #blocks > 0 then
    return blocks
  end
  return el
end
