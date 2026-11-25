local M = {}

local HEIGHT = 4
local PH = HEIGHT * 2 -- 8 vertical half-block sub-pixels
local TICK_MS = 33
local IDLE_COOL_MS = 8000
local HALF_BLOCK = "\226\150\128" -- U+2580 '▀'

local ns = vim.api.nvim_create_namespace("EqualizerHD")

local state = {
  buf = nil,
  win = nil,
  timer = nil,
  timer_running = false,
  bars = {},
  peaks = {},
  peak_hold = {},
  num_bars = 0,
  width = 0,
  level = 0,
  streak = 0,
  is_heaven = false,
  bg_hex = "#1e1e2e",
  accent_fg = "#ff4000",
  theme_key = nil,
  palette = nil,
  hl_cache = {},
  last_pulse_ms = 0,
  cooling_down = false,
  phase = 0.0,
}

local function clamp(val, lo, hi)
  if val < lo then
    return lo
  elseif val > hi then
    return hi
  end
  return val
end

local function sanitize_hex(hex, fallback)
  if type(hex) == "string" and hex:match("^#%x%x%x%x%x%x$") then
    return hex:lower()
  end
  return fallback
end

local function hex_to_rgb(hex)
  hex = sanitize_hex(hex, "#1e1e2e")
  return tonumber(hex:sub(2, 3), 16), tonumber(hex:sub(4, 5), 16), tonumber(hex:sub(6, 7), 16)
end

local function lerp_hex(c1, c2, alpha)
  local r1, g1, b1 = hex_to_rgb(c1)
  local r2, g2, b2 = hex_to_rgb(c2)
  local r = clamp(math.floor(r1 + (r2 - r1) * alpha + 0.5), 0, 255)
  local g = clamp(math.floor(g1 + (g2 - g1) * alpha + 0.5), 0, 255)
  local b = clamp(math.floor(b1 + (b2 - b1) * alpha + 0.5), 0, 255)
  return string.format("#%02x%02x%02x", r, g, b)
end

-- 9-stop vertical audio spectrum gradient (0 = transparent/bg, 1..8 = bottom->top, 9 = white-hot peak cap)
local function build_palette(is_heaven, bg_hex, accent_fg)
  local mid_hi = is_heaven and "#00f5ff" or "#ffd700"
  local top_hot = is_heaven and "#fff3b0" or "#ff4000"
  local palette = {
    [0] = bg_hex,
    [1] = lerp_hex(bg_hex, accent_fg, 0.30),
    [2] = lerp_hex(bg_hex, accent_fg, 0.55),
    [3] = lerp_hex(bg_hex, accent_fg, 0.80),
    [4] = accent_fg,
    [5] = lerp_hex(accent_fg, mid_hi, 0.35),
    [6] = lerp_hex(accent_fg, mid_hi, 0.70),
    [7] = lerp_hex(mid_hi, top_hot, 0.45),
    [8] = top_hot,
    [9] = "#ffffff",
  }
  return palette
end

local function rebuild_highlights()
  local palette = state.palette or build_palette(state.is_heaven, state.bg_hex, state.accent_fg)
  state.palette = palette
  state.hl_cache = {}

  vim.api.nvim_set_hl(0, "EqHDBg", { fg = "NONE", bg = palette[0] })

  for t = 0, 9 do
    for b = 0, 9 do
      if t ~= 0 or b ~= 0 then
        local name = string.format("EqHD_T%d_B%d", t, b)
        vim.api.nvim_set_hl(0, name, {
          fg = palette[t],
          bg = palette[b],
        })
        state.hl_cache[t * 16 + b] = name
      end
    end
  end
end

local function ensure_bars(width)
  local num_bars = math.max(8, math.floor(width / 2))
  if state.width == width and state.num_bars == num_bars then
    return
  end
  state.width = width
  state.num_bars = num_bars
  state.bars = {}
  state.peaks = {}
  state.peak_hold = {}
  for i = 1, num_bars do
    state.bars[i] = 0.0
    state.peaks[i] = 0.0
    state.peak_hold[i] = 0
  end
end

local function push_cursor_above(win_row)
  local cur_win = vim.api.nvim_get_current_win()
  if not vim.api.nvim_win_is_valid(cur_win) or cur_win == state.win then
    return
  end
  local cur_buf = vim.api.nvim_win_get_buf(cur_win)
  if not vim.api.nvim_buf_is_valid(cur_buf) or vim.bo[cur_buf].buftype ~= "" then
    return
  end
  local cursor = vim.api.nvim_win_get_cursor(cur_win)
  local ok, sp = pcall(vim.fn.screenpos, cur_win, cursor[1], cursor[2] + 1)
  if ok and sp and sp.row > 0 and sp.row >= win_row then
    local push = (sp.row - win_row) + 2
    local view = vim.api.nvim_win_call(cur_win, vim.fn.winsaveview)
    local max_top = vim.api.nvim_buf_line_count(cur_buf)
    local new_top = math.min(max_top, view.topline + push)
    if new_top > view.topline then
      vim.api.nvim_win_call(cur_win, function()
        vim.fn.winrestview({ topline = new_top })
      end)
    end
  end
end

local function ensure_window(width)
  if not state.buf or not vim.api.nvim_buf_is_valid(state.buf) then
    state.buf = vim.api.nvim_create_buf(false, true)
    vim.bo[state.buf].bufhidden = "wipe"
  end

  local row = math.max(0, vim.o.lines - (HEIGHT + 2))
  push_cursor_above(row)

  if not state.win or not vim.api.nvim_win_is_valid(state.win) then
    local ok, w = pcall(vim.api.nvim_open_win, state.buf, false, {
      relative = "editor",
      row = row,
      col = 0,
      width = width,
      height = HEIGHT,
      style = "minimal",
      focusable = false,
      noautocmd = true,
      zindex = 40,
    })
    if not ok then
      return false
    end
    state.win = w
    pcall(vim.api.nvim_win_set_option, state.win, "winhighlight", "Normal:EqHDBg,NormalFloat:EqHDBg")
    pcall(vim.api.nvim_win_set_option, state.win, "winblend", 20)
  else
    pcall(vim.api.nvim_win_set_config, state.win, {
      relative = "editor",
      row = row,
      col = 0,
      width = width,
      height = HEIGHT,
    })
  end

  return true
end

local function render()
  local width = math.max(16, vim.o.columns)
  ensure_bars(width)
  if not state.palette then
    rebuild_highlights()
  end
  if not ensure_window(width) then
    return
  end

  -- Build 8xwidth pixel bucket grid (y=1 is top, y=8 is bottom)
  local pgrid = {}
  for y = 1, PH do
    local row = {}
    for x = 1, width do
      row[x] = 0
    end
    pgrid[y] = row
  end

  for b = 1, state.num_bars do
    local col = (b - 1) * 2 + 1
    if col <= width then
      local h = math.floor(clamp(state.bars[b], 0, 1) * PH + 0.5)
      for k = 1, h do
        local py = PH - k + 1
        pgrid[py][col] = clamp(k, 1, 8)
      end
      local pk = math.floor(clamp(state.peaks[b], 0, 1) * PH + 0.5)
      if pk > 0 then
        local py = clamp(PH - pk + 1, 1, PH)
        pgrid[py][col] = 9
      end
    end
  end

  local lines = {}
  local row_spans = {}
  local cache = state.hl_cache

  for cy = 0, HEIGHT - 1 do
    local top_row = pgrid[cy * 2 + 1]
    local bot_row = pgrid[cy * 2 + 2]
    local chars = {}
    local spans = {}
    local byte_pos = 0
    local run_hl = nil
    local run_start = 0

    for cx = 1, width do
      local tb = top_row[cx]
      local bb = bot_row[cx]
      local ch, hl

      if tb == 0 and bb == 0 then
        ch = " "
        hl = nil
      else
        ch = HALF_BLOCK
        hl = cache[tb * 16 + bb]
      end

      chars[cx] = ch
      if hl ~= run_hl then
        if run_hl then
          spans[#spans + 1] = { run_start, byte_pos, run_hl }
        end
        run_hl = hl
        run_start = byte_pos
      end
      byte_pos = byte_pos + #ch
    end

    if run_hl then
      spans[#spans + 1] = { run_start, byte_pos, run_hl }
    end

    lines[cy + 1] = table.concat(chars)
    row_spans[cy + 1] = spans
  end

  vim.api.nvim_buf_set_lines(state.buf, 0, -1, false, lines)
  vim.api.nvim_buf_clear_namespace(state.buf, ns, 0, -1)

  for row_idx, spans in ipairs(row_spans) do
    for _, sp in ipairs(spans) do
      pcall(vim.api.nvim_buf_set_extmark, state.buf, ns, row_idx - 1, sp[1], {
        end_col = sp[2],
        hl_group = sp[3],
      })
    end
  end
end

local function on_tick()
  local width = math.max(16, vim.o.columns)
  ensure_bars(width)
  state.phase = state.phase + 0.22

  local now = vim.uv.now()
  local idle_ms = now - state.last_pulse_ms
  if idle_ms >= IDLE_COOL_MS then
    state.cooling_down = true
  end

  local active = false
  local decay = state.cooling_down and 0.84 or 0.89

  for i = 1, state.num_bars do
    local v = state.bars[i]
    -- Gentle ambient music groove while active & not cooling down
    if not state.cooling_down and state.level > 0 then
      local groove = (math.sin(state.phase + i * 0.45) * 0.5 + 0.5) * (0.10 + math.min(state.level, 10) * 0.015)
      if groove > v then
        v = groove
      end
    end

    v = v * decay
    if v < 0.02 then
      v = 0.0
    else
      active = true
    end
    state.bars[i] = v

    if v >= state.peaks[i] then
      state.peaks[i] = v
      state.peak_hold[i] = 8
    else
      if state.peak_hold[i] > 0 then
        state.peak_hold[i] = state.peak_hold[i] - 1
      else
        state.peaks[i] = math.max(0.0, state.peaks[i] - 0.045)
      end
    end

    if state.peaks[i] > 0.02 then
      active = true
    end
  end

  if not active and state.cooling_down then
    M.close()
    return
  end

  render()
end

local function ensure_timer()
  if not state.timer then
    state.timer = vim.uv.new_timer()
  end
  if state.timer and not state.timer_running then
    state.timer_running = true
    state.timer:start(TICK_MS, TICK_MS, vim.schedule_wrap(on_tick))
  end
end

function M.set_theme(is_heaven, bg_hex, accent_fg, level)
  local new_heaven = is_heaven and true or false
  local new_bg = sanitize_hex(bg_hex, state.bg_hex)
  local new_accent = sanitize_hex(accent_fg, state.accent_fg)
  local key = string.format("%s|%s|%s", tostring(new_heaven), new_bg, new_accent)

  state.is_heaven = new_heaven
  state.bg_hex = new_bg
  state.accent_fg = new_accent
  if level ~= nil then
    state.level = math.max(0, tonumber(level) or 0)
  end

  if state.theme_key ~= key then
    state.theme_key = key
    state.palette = build_palette(new_heaven, new_bg, new_accent)
    rebuild_highlights()
  end

  if state.win and vim.api.nvim_win_is_valid(state.win) then
    render()
  end
end

function M.pulse(level, streak, is_heaven, bg_hex, accent_fg)
  M.set_theme(is_heaven, bg_hex, accent_fg, level)
  if streak ~= nil then
    state.streak = math.max(0, tonumber(streak) or 0)
  end

  local width = math.max(16, vim.o.columns)
  ensure_bars(width)

  -- Map cursor screen column to bar index + add harmonic side lobes
  local cur_col = math.floor(width * 0.5)
  local cur_win = vim.api.nvim_get_current_win()
  if vim.api.nvim_win_is_valid(cur_win) and cur_win ~= state.win then
    local cursor = vim.api.nvim_win_get_cursor(cur_win)
    local ok, sp = pcall(vim.fn.screenpos, cur_win, cursor[1], cursor[2] + 1)
    if ok and sp and sp.col > 0 then
      cur_col = clamp(sp.col, 1, width)
    end
  end

  local center_bar = clamp(math.floor((cur_col - 1) / 2) + 1, 1, state.num_bars)
  local spread = 4 + math.min(state.level, 10)
  local power = 0.65 + math.min(state.level, 10) * 0.035

  for off = -spread, spread do
    local b = center_bar + off
    if b >= 1 and b <= state.num_bars then
      local falloff = 1.0 - (math.abs(off) / (spread + 1))
      local energy = clamp(falloff * power * (0.75 + math.random() * 0.35), 0, 1)
      if energy > state.bars[b] then
        state.bars[b] = energy
      end
    end
  end

  -- Harmonic side-band bounce so the whole music spectrum dances
  for _ = 1, 3 do
    local hb = math.random(1, state.num_bars)
    local he = 0.35 + math.random() * 0.45
    if he > state.bars[hb] then
      state.bars[hb] = he
    end
  end

  state.last_pulse_ms = vim.uv.now()
  state.cooling_down = false

  render()
  ensure_timer()
end

function M.cool_down()
  state.cooling_down = true
end

function M.close()
  if state.timer and state.timer_running then
    state.timer:stop()
    state.timer_running = false
  end
  state.cooling_down = false
  for i = 1, #state.bars do
    state.bars[i] = 0.0
    state.peaks[i] = 0.0
    state.peak_hold[i] = 0
  end
  if state.win and vim.api.nvim_win_is_valid(state.win) then
    pcall(vim.api.nvim_win_close, state.win, true)
  end
  state.win = nil
end

return M
