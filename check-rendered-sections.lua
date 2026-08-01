local template_path = "template.tex"

local function is_referenced(template, path)
  local escaped_path = path:gsub("([^%w])", "%%%1")
  return template:match("%$" .. escaped_path .. "%$")
    or template:match("%$for%(" .. escaped_path .. "%)%$")
end

local function collect_sections(value, path, sections)
  local value_type = pandoc.utils.type(value)

  if value_type == "List" or value_type == "MetaList" then
    if path then
      sections[path] = true
    end

    for _, item in ipairs(value) do
      collect_sections(item, path, sections)
    end
  elseif value_type == "Meta" or value_type == "table" or value_type == "MetaMap" then
    for key, item in pairs(value) do
      local item_path = path and (path .. "." .. key) or key
      collect_sections(item, item_path, sections)
    end
  end
end

function Meta(meta)
  local template_file, open_error = io.open(template_path, "r")
  if not template_file then
    error("cannot open " .. template_path .. ": " .. open_error)
  end

  local template = template_file:read("*a")
  template_file:close()

  local sections = {}
  collect_sections(meta, nil, sections)

  local missing = {}
  for path in pairs(sections) do
    if not is_referenced(template, path) then
      table.insert(missing, path)
    end
  end
  table.sort(missing)

  if #missing > 0 then
    error(
      "details.yml contains sections that are not rendered by "
        .. template_path
        .. ":\n  - "
        .. table.concat(missing, "\n  - ")
    )
  end

  return meta
end
