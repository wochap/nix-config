-- keep a valid monitor around while every real one is disconnected
-- (powered off DisplayPort monitor). Hyprland 0.56 segfaults when a window is
-- mapped with only its internal FALLBACK output left

local M = {}

local NAME = "placeholder"
local SYNC_DELAY_MS = 100

local function is_real(m)
  return m.name ~= NAME and m.name ~= "FALLBACK"
end

function M.has_real_monitor()
  for _, m in ipairs(hl.get_monitors()) do
    if is_real(m) then
      return true
    end
  end
  return false
end

local function has_placeholder()
  for _, m in ipairs(hl.get_monitors()) do
    if m.name == NAME then
      return true
    end
  end
  return false
end

local function sync()
  local real, placeholder = M.has_real_monitor(), has_placeholder()
  if not real and not placeholder then
    hl.exec_cmd("hyprctl output create headless " .. NAME)
  elseif real and placeholder then
    hl.exec_cmd("hyprctl output remove " .. NAME)
  end
end

function M.setup()
  local function schedule_sync()
    hl.timer(sync, { timeout = SYNC_DELAY_MS, type = "oneshot" })
  end

  hl.on("monitor.removed", schedule_sync)
  hl.on("monitor.added", schedule_sync)
end

return M
