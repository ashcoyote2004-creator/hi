-- Parses Open-Meteo JSON (no API key needed) and pushes values into meters.
local CODES = {
  [0]="Clear",[1]="Mostly Clear",[2]="Partly Cloudy",[3]="Overcast",[45]="Fog",[48]="Fog",
  [51]="Light Drizzle",[53]="Drizzle",[55]="Heavy Drizzle",[61]="Light Rain",[63]="Rain",
  [65]="Heavy Rain",[80]="Showers",[81]="Showers",[82]="Heavy Showers",[95]="Thunderstorm",
  [96]="Thunderstorm",[99]="Thunderstorm",[71]="Snow",[73]="Snow",[75]="Heavy Snow"}
local GLYPH = function(c)
  if c <= 1 then return "☀" elseif c <= 3 then return "☁" elseif c <= 48 then return "≋"
  elseif c >= 95 then return "⚡" elseif c >= 71 and c <= 77 then return "❄" else return "☂" end
end
local function arr(json, key)
  local s = json:match('"daily".-"' .. key .. '":%[(.-)%]')
  local t = {}
  if s then for v in s:gmatch('[^,]+') do t[#t+1] = v:gsub('"', '') end end
  return t
end
function Initialize() end
function Update()
  local json = SKIN:GetMeasure('mWeatherRaw'):GetStringValue()
  if not json or json == '' then return 'loading' end
  local cur = json:match('"current":%b{}') or ''
  local temp = tonumber(cur:match('"temperature_2m":(%-?[%d%.]+)'))
  local code = tonumber(cur:match('"weather_code":(%d+)'))
  local tmax, tmin, wc, days = arr(json,'temperature_2m_max'), arr(json,'temperature_2m_min'), arr(json,'weather_code'), arr(json,'time')
  if not temp or not code then return 'error' end
  local set = function(k, v) SKIN:Bang('!SetVariable', k, v) end
  set('CurTemp', string.format('%d°', math.floor(temp + 0.5)))
  set('CurText', CODES[code] or ('Code ' .. code))
  set('CurGlyph', GLYPH(code))
  if tmax[1] then set('TodayHL', string.format('%d° - %d°', math.floor(tmax[1]+0.5), math.floor(tmin[1]+0.5))) end
  for i = 1, 3 do
    local d = i + 1
    if days[d] then
      local y, m, dd = days[d]:match('(%d+)-(%d+)-(%d+)')
      local name = os.date('%A', os.time{year=y, month=m, day=dd, hour=12})
      set('D'..i..'Name', name)
      set('D'..i..'Hi', math.floor(tonumber(tmax[d])+0.5) .. '°')
      set('D'..i..'Lo', math.floor(tonumber(tmin[d])+0.5) .. '°')
      set('D'..i..'Glyph', GLYPH(tonumber(wc[d]) or 0))
    end
  end
  SKIN:Bang('!UpdateMeter', '*') SKIN:Bang('!Redraw')
  return 'ok'
end
