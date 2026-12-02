--!nonstrict
-- Погодный виджет Noctalia: текущая погода, 7 часов, 7 дней.
-- Данные приходят из fetch.py (Яндекс.Погода), виджет только рисует.

local data = nil
local fetching = false
local lastFetchMs = 0
local errorText = nil
local cityName = "Москва"
local refreshMinutes = tonumber(noctalia.getConfig("refresh_minutes")) or 15
if refreshMinutes < 5 then
  refreshMinutes = 5
end
local updateIntervalMs = refreshMinutes * 60 * 1000

local function fmtTemp(value)
  if value == nil then
    return "—"
  end
  return string.gsub(tostring(value), "-", "−") .. "°"
end

local function iconFor(condition, day)
  local c = condition or ""
  if string.find(c, "гроза", 1, true) then
    return "cloud-bolt"
  end
  if string.find(c, "снег", 1, true) then
    return "cloud-snow"
  end
  if string.find(c, "дождь", 1, true) or string.find(c, "ливень", 1, true) then
    return "cloud-rain"
  end
  if
    string.find(c, "туман", 1, true)
    or string.find(c, "дымка", 1, true)
    or string.find(c, "мгла", 1, true)
  then
    return "cloud-fog"
  end
  if string.find(c, "ясно", 1, true) then
    return day and "sun" or "moon"
  end
  if string.find(c, "малооблачно", 1, true) then
    return day and "cloud-sun" or "cloud"
  end
  if string.find(c, "прояснен", 1, true) then
    return day and "cloud-sun" or "cloud"
  end
  if string.find(c, "облачно", 1, true) or string.find(c, "пасмурно", 1, true) then
    return "cloud"
  end
  return "cloud"
end

local function stat(text)
  return ui.label({ text = text, fontSize = 12, color = "on_surface_variant" })
end

local function render()
  if data == nil then
    -- Фон рисует сам хост desktop-виджета Noctalia. Свой fill здесь
    -- давал вторую рамку поверх его карточки.
    desktopWidget.render(ui.column({
      paddingH = 22,
      paddingV = 16,
      align = "center",
      justify = "center",
    }, {
      ui.label({
        text = errorText or "Загрузка…",
        fontSize = 16,
        color = "on_surface",
      }),
    }))
    return
  end

  local cur = data.current
  local left = ui.column({ gap = 1, flexGrow = 1 }, {
    ui.row({ gap = 8, align = "center" }, {
      ui.glyph({
        name = iconFor(cur.condition_key, true),
        size = 52,
        color = "on_surface",
      }),
      ui.label({
        text = fmtTemp(cur.temp),
        fontSize = 82,
        fontWeight = "bold",
        color = "on_surface",
      }),
    }),
    ui.label({
      text = cur.condition or "",
      fontSize = 19,
      fontWeight = "bold",
      color = "on_surface",
      maxWidth = 340,
      maxLines = 2,
    }),
    ui.label({
      text = cur.feels ~= nil and ("Ощущается как " .. fmtTemp(cur.feels)) or "",
      fontSize = 13,
      color = "on_surface_variant",
    }),
  })

  local rightChildren = {
    ui.label({
      text = cityName,
      fontSize = 16,
      fontWeight = "bold",
      color = "on_surface",
    }),
    ui.label({
      text = errorText
          and ("нет связи · " .. (data.updated or ""))
        or ("обновлено " .. (data.updated or "—")),
      fontSize = 11,
      color = errorText and "error" or "on_surface_variant",
    }),
  }
  if cur.humidity ~= nil and cur.humidity ~= "" then
    table.insert(rightChildren, stat("Влажность " .. cur.humidity .. "%"))
  end
  if cur.wind ~= nil and cur.wind ~= "" then
    local dir = ""
    if cur.wind_dir ~= nil and cur.wind_dir ~= "" then
      dir = " · " .. cur.wind_dir
    end
    table.insert(rightChildren, stat("Ветер " .. cur.wind .. " м/с" .. dir))
  end
  if cur.sunrise ~= nil and cur.sunset ~= nil then
    table.insert(
      rightChildren,
      stat("Восход " .. cur.sunrise .. " · Закат " .. cur.sunset)
    )
  end
  local right = ui.column({ gap = 4, align = "end" }, rightChildren)

  local header = ui.row({ gap = 14, align = "center" }, { left, right })

  local hourCols = {}
  for _, item in ipairs(data.hourly or {}) do
    table.insert(hourCols, ui.column({ flexGrow = 1, align = "center", gap = 2 }, {
      ui.label({
        text = item.time,
        fontSize = 12,
        color = "on_surface_variant",
      }),
      ui.glyph({
        name = iconFor(item.condition_key, item.is_day),
        size = 30,
        color = "on_surface",
      }),
      ui.label({
        text = fmtTemp(item.temp),
        fontSize = 16,
        fontWeight = "bold",
        color = "on_surface",
      }),
    }))
  end
  local hourly = ui.column({ gap = 4 }, {
    ui.label({
      text = "БЛИЖАЙШИЕ 7 ЧАСОВ",
      fontSize = 11,
      color = "on_surface_variant",
    }),
    ui.row({ gap = 0 }, hourCols),
  })

  local dayCols = {}
  for _, item in ipairs(data.daily or {}) do
    table.insert(dayCols, ui.column({ flexGrow = 1, align = "center", gap = 2 }, {
      ui.label({ text = item.name, fontSize = 12, color = "on_surface_variant" }),
      ui.label({ text = item.date, fontSize = 10, color = "on_surface_variant" }),
      ui.glyph({
        name = iconFor(item.condition_key, true),
        size = 24,
        color = "on_surface",
      }),
      ui.label({
        text = fmtTemp(item.temp_day) .. " / " .. fmtTemp(item.temp_night),
        fontSize = 11,
        color = "on_surface",
      }),
    }))
  end
  local daily = ui.column({ gap = 4 }, {
    ui.label({
      text = "7 ДНЕЙ · ДЕНЬ / НОЧЬ",
      fontSize = 11,
      color = "on_surface_variant",
    }),
    ui.row({ gap = 0 }, dayCols),
  })

  desktopWidget.render(ui.column({
    paddingH = 22,
    paddingV = 16,
    gap = 8,
    align = "stretch",
  }, {
    header,
    ui.separator({ color = "on_surface/0.12" }),
    hourly,
    ui.separator({ color = "on_surface/0.12" }),
    daily,
  }))
end

local function refresh()
  if fetching then
    return
  end
  fetching = true
  local url = noctalia.getConfig("city_url")
    or "https://yandex.ru/pogoda/ru/moscow"
  local script = (noctalia.pluginDir() or ".") .. "/fetch.py"
  local started = noctalia.runAsync({ "python3", script, url }, function(result)
    fetching = false
    lastFetchMs = noctalia.nowMs()
    if result == nil or result.exitCode ~= 0 then
      errorText = "нет связи"
      local detail = "no result"
      if result ~= nil then
        detail = result.stderr or ("exit " .. tostring(result.exitCode))
      end
      noctalia.log("weather: " .. detail)
      render()
      return
    end
    local ok, decoded = pcall(noctalia.json.decode, result.stdout)
    if not ok or decoded == nil then
      errorText = "ошибка данных"
      noctalia.log("weather: bad json")
      render()
      return
    end
    data = decoded
    errorText = nil
    render()
  end)
  if not started then
    fetching = false
    errorText = "не удалось запустить"
    render()
  end
end

function update()
  cityName = noctalia.getConfig("city_name") or "Москва"
  if data == nil or noctalia.nowMs() - lastFetchMs >= updateIntervalMs then
    refresh()
  end
  render()
end

noctalia.setUpdateInterval(updateIntervalMs)
cityName = noctalia.getConfig("city_name") or "Москва"
render()
refresh()
