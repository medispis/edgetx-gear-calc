-- gear.lua
-- Gear Ratio Calculator for EdgeTX
-- /SCRIPTS/TOOLS/gear.lua
-- Long-press RTN (EXIT) to close

local W = LCD_W
local PI = 3.14159265
local NOMV = 3.7

-- Traxxas Slash 4x4 VXL defaults
local fields = {
  {"Pinion",    13,    8,   50,    1, "T"},
  {"Spur",      54,   30,  250,    1, "T"},
  {"Int Ratio", 285,  50,  800,    1, "x"},
  {"Motor KV",  3500, 500, 10000, 100, "KV"},
  {"Cells",     2,     1,   24,    1, "S"},
  {"Tire Dia",  109,  20,  200,    1, "mm"},
}

local NUM = #fields
local VISIBLE = 5
local cursor = 1
local scroll = 1
local editing = false
local blinkCnt = 0
local blinkOn = true

local function clamp(v, lo, hi)
  if v < lo then return lo end
  if v > hi then return hi end
  return v
end

local function calc()
  local p  = fields[1][2]
  local s  = fields[2][2]
  local ir = fields[3][2] / 100
  local kv = fields[4][2]
  local c  = fields[5][2]
  local d  = fields[6][2]
  if p < 1 then p = 1 end
  local fdr  = ir * s / p
  local v    = c * NOMV
  local wRPM = kv * v / fdr
  local roll = d * PI / fdr
  local kmh  = wRPM * d * PI * 60 / 1000000
  local mph  = kmh * 0.6214
  return fdr, roll, kmh, mph
end

local function drawVal(x, y, f)
  local v = f[2]
  local u = f[6]
  if u == "x" then
    lcd.drawNumber(x, y, v, SMLSIZE + PREC2)
  elseif u == "T" then
    lcd.drawNumber(x, y, v, SMLSIZE)
    lcd.drawText(lcd.getLastRightPos(), y, "T", SMLSIZE)
  elseif u == "KV" then
    lcd.drawNumber(x, y, v, SMLSIZE)
  elseif u == "S" then
    lcd.drawNumber(x, y, v, SMLSIZE)
    lcd.drawText(lcd.getLastRightPos(), y, "S", SMLSIZE)
  elseif u == "mm" then
    lcd.drawNumber(x, y, v, SMLSIZE)
    lcd.drawText(lcd.getLastRightPos(), y, "mm", SMLSIZE)
  end
end

local function valWidth(f)
  local n = #tostring(f[2])
  local u = f[6]
  if u == "T"  then return n * 5 + 5 end
  if u == "KV" then return n * 5 end
  if u == "S"  then return n * 5 + 5 end
  if u == "mm" then return n * 5 + 10 end
  if u == "x"  then return n * 5 + 12 end
  return n * 5
end

local function init()
end

local function run(event, touchState)
  blinkCnt = blinkCnt + 1
  if blinkCnt >= 25 then
    blinkCnt = 0
    blinkOn = not blinkOn
  end

  local fdr, roll, kmh, mph = calc()
  lcd.clear()

  local lx = 3
  local vx = W >= 200 and 96 or 80
  local gw = W - vx
  local ox = 3

  -- Title bar
  lcd.drawFilledRectangle(0, 0, W, 8)
  lcd.drawText(lx, 0, "GEAR CALCULATOR", SMLSIZE + INVERS)
  lcd.drawNumber(W - 16, 0, cursor, SMLSIZE + INVERS)
  lcd.drawText(lcd.getLastRightPos(), 0, "/" .. NUM, SMLSIZE + INVERS)

  -- Input fields
  for vi = 1, VISIBLE do
    local i = scroll + vi - 1
    if i > NUM then break end
    local fy = 9 + (vi - 1) * 8
    lcd.drawText(lx, fy, fields[i][1], SMLSIZE)

    if cursor == i then
      if editing and blinkOn then
        lcd.drawFilledRectangle(vx - 2, fy - 1, gw + 2, 8)
        drawVal(vx, fy, fields[i])
      else
        drawVal(vx, fy, fields[i])
        lcd.drawFilledRectangle(vx - 1, fy - 1, valWidth(fields[i]) + 2, 8)
        drawVal(vx, fy, fields[i])
      end
    else
      drawVal(vx, fy, fields[i])
    end
  end

  -- Separator
  local sy = 9 + VISIBLE * 8
  lcd.drawLine(0, sy, W, sy, SOLID, 0)

  -- FDR + Rollout
  local oy = sy + 2
  lcd.drawText(ox, oy, "FDR:", SMLSIZE)
  lcd.drawNumber(ox + 26, oy, fdr * 100, SMLSIZE + PREC2)

  if W >= 200 then
    lcd.drawText(ox + 80, oy, "Roll:", SMLSIZE)
    lcd.drawNumber(ox + 106, oy, roll * 10, SMLSIZE + PREC1)
    lcd.drawText(lcd.getLastRightPos(), oy, "mm", SMLSIZE)
  else
    lcd.drawText(ox + 70, oy, "R:", SMLSIZE)
    lcd.drawNumber(ox + 82, oy, roll * 10, SMLSIZE + PREC1)
  end

  -- Speed
  lcd.drawText(ox, oy + 7, "Spd:", SMLSIZE)
  lcd.drawNumber(ox + 24, oy + 7, kmh * 10, SMLSIZE + PREC1)
  lcd.drawText(lcd.getLastRightPos(), oy + 7, "km/h", SMLSIZE)
  lcd.drawNumber(ox + 78, oy + 7, mph * 10, SMLSIZE + PREC1)
  lcd.drawText(lcd.getLastRightPos(), oy + 7, "mph", SMLSIZE)

  -- Events
  if event == EVT_VIRTUAL_ENTER then
    editing = not editing
    blinkOn = true
    blinkCnt = 0
  elseif event == EVT_VIRTUAL_EXIT then
    if editing then
      editing = false
    else
      return 1  -- exit tool
    end
  elseif not editing then
    if event == EVT_VIRTUAL_NEXT then
      cursor = cursor + 1
      if cursor > NUM then cursor = 1 end
    elseif event == EVT_VIRTUAL_PREV then
      cursor = cursor - 1
      if cursor < 1 then cursor = NUM end
    elseif event == EVT_VIRTUAL_NEXT_PAGE then
      cursor = clamp(cursor + VISIBLE, 1, NUM)
    elseif event == EVT_VIRTUAL_PREV_PAGE then
      cursor = clamp(cursor - VISIBLE, 1, NUM)
    end
    if cursor < scroll then
      scroll = cursor
    elseif cursor > scroll + VISIBLE - 1 then
      scroll = cursor - VISIBLE + 1
    end
  else
    local f = fields[cursor]
    if event == EVT_VIRTUAL_NEXT then
      f[2] = clamp(f[2] + f[5], f[3], f[4])
    elseif event == EVT_VIRTUAL_PREV then
      f[2] = clamp(f[2] - f[5], f[3], f[4])
    elseif event == EVT_VIRTUAL_INC then
      f[2] = clamp(f[2] + f[5] * 5, f[3], f[4])
    elseif event == EVT_VIRTUAL_DEC then
      f[2] = clamp(f[2] - f[5] * 5, f[3], f[4])
    end
  end

  return 0  -- keep running
end

return { run = run, init = init }
