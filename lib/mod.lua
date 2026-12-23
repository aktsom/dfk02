local mod = require 'core/mods'
local musicutil = require 'musicutil'

local data_dir = _path.data .. "dfk02/"
local config_file = data_dir .. "config.lua"

local note_names = {"C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"}

local scale_names = {
  "Chromatic",
  "Major",
  "Natural Minor",
  "Dorian",
  "Phrygian",
  "Lydian",
  "Mixolydian",
  "Locrian",
  "Major Pentatonic",
  "Minor Pentatonic",
  "Harmonic Minor",
  "Melodic Minor",
  "Whole Tone"
}

local function make_default_behaviors()
  local t = {}
  for i = 1, 17 do t[i] = 1 end
  return t
end

local state = {
  mode = 1,             -- 1 = CC Map, 2 = Note Trig
  ch = 1,
  port = 1,
  cc_behaviors = make_default_behaviors(),   -- 1 = Mom, 2 = Toggle, 3 = Alt CC
  note_behaviors = make_default_behaviors(), -- 1 = Mom, 2 = Toggle
  base = 20,            -- Starting CC (in CC mode)
  root = 1,             -- 1..12 (C..B)
  octave = 2,           -- -1..7 (Oct 2 = MIDI 36 / C2)
  scale = 1,            -- Index in scale_names
  vel = 100,
  last_msg = "READY"
}

local selected_key = 1
local toggle_states = {}
local active_notes = {}
for i = 0, 16 do
  toggle_states[i] = false
  active_notes[i] = nil
end

-- Ordered bottom-to-top, left-to-right (0 = lowest at bottom-left, 16 = highest at top-right)
local code_to_key = {
  [110] = 0,  [82] = 0,   -- Key 01: 0 / Ins
  [111] = 1,  [83] = 1,   -- Key 02: . / Del
  [107] = 2,  [79] = 2,   -- Key 03: 1 / End
  [108] = 3,  [80] = 3,   -- Key 04: 2 / Down
  [109] = 4,  [81] = 4,   -- Key 05: 3 / PgDn
  [28]  = 5,  [96] = 5,   -- Key 06: Enter
  [105] = 6,  [75] = 6,   -- Key 07: 4 / Left
  [76]  = 7,              -- Key 08: 5 (Center key - NumLock ON)
  [106] = 8,  [77] = 8,   -- Key 09: 6 / Right
  [78]  = 9,              -- Key 10: +
  [102] = 10, [71] = 10,  -- Key 11: 7 / Home
  [103] = 11, [72] = 11,  -- Key 12: 8 / Up
  [104] = 12, [73] = 12,  -- Key 13: 9 / PgUp
  [74]  = 13,             -- Key 14: -
  [98]  = 14,             -- Key 15: /
  [55]  = 15,             -- Key 16: *
  [14]  = 16,             -- Key 17: Backspace
}

local scale_notes = {}

local function get_root_midi()
  return util.clamp(((state.octave + 1) * 12) + (state.root - 1), 0, 108)
end

local function rebuild_scale()
  local name = scale_names[state.scale] or "Chromatic"
  scale_notes = musicutil.generate_scale(get_root_midi(), name, 4)
end

local function save_config()
  util.make_dir(data_dir)
  tab.save(state, config_file)
end

local function load_config()
  if util.file_exists(config_file) then
    local saved = tab.load(config_file)
    if saved then
      for k, v in pairs(saved) do
        if k ~= "last_msg" then state[k] = v end
      end
    end
  end
  if type(state.cc_behaviors) ~= "table" then state.cc_behaviors = make_default_behaviors() end
  if type(state.note_behaviors) ~= "table" then state.note_behaviors = make_default_behaviors() end
  for i = 1, 17 do
    if state.cc_behaviors[i] == nil then state.cc_behaviors[i] = 1 end
    if state.note_behaviors[i] == nil then state.note_behaviors[i] = 1 end
  end
  rebuild_scale()
end

load_config()

local function active_behaviors()
  return (state.mode == 1) and state.cc_behaviors or state.note_behaviors
end

local function has_alt_cc()
  for i = 1, 17 do
    if state.cc_behaviors[i] == 3 then return true end
  end
  return false
end

local function dispatch_midi(msg)
  if _norns.midi.event then
    _norns.midi.event(state.port, msg)
  elseif midi.vports[state.port] and midi.vports[state.port].event then
    midi.vports[state.port].event(msg)
  end
end

local function send_midi(idx, active, alt_step)
  local beh = active_behaviors()[idx + 1] or 1
  if state.mode == 1 then
    if beh == 3 then
      local offset = alt_step and 17 or 0
      local num = util.clamp(state.base + idx + offset, 0, 127)
      dispatch_midi(midi.to_data({type = "cc", cc = num, val = 127, ch = state.ch}))
      dispatch_midi(midi.to_data({type = "cc", cc = num, val = 0, ch = state.ch}))
      state.last_msg = string.format("KEY %02d (%s) > CC %d", idx + 1, alt_step and "B" or "A", num)
    else
      local num = util.clamp(state.base + idx, 0, 127)
      local val = active and 127 or 0
      dispatch_midi(midi.to_data({type = "cc", cc = num, val = val, ch = state.ch}))
      state.last_msg = string.format("KEY %02d  >  CC %d [%d]", idx + 1, num, val)
    end
  else
    if active then
      local note = util.clamp(scale_notes[idx + 1] or (get_root_midi() + idx), 0, 127)
      active_notes[idx] = note
      dispatch_midi(midi.to_data({type = "note_on", note = note, vel = state.vel, ch = state.ch}))
      local note_name = musicutil.note_num_to_name(note, true)
      state.last_msg = string.format("KEY %02d  >  %s (%d)", idx + 1, note_name, note)
    else
      local note = active_notes[idx] or util.clamp(scale_notes[idx + 1] or (get_root_midi() + idx), 0, 127)
      active_notes[idx] = nil
      dispatch_midi(midi.to_data({type = "note_off", note = note, vel = 0, ch = state.ch}))
      local note_name = musicutil.note_num_to_name(note, true)
      state.last_msg = string.format("KEY %02d  >  %s OFF", idx + 1, note_name)
    end
  end
end

mod.hook.register("system_post_startup", "dfk02_midi_bridge", function()
  local orig_hid_event = _norns.hid.event
  _norns.hid.event = function(id, ev_type, ev_code, value)
    if ev_type == 1 then
      local idx = code_to_key[ev_code]
      if idx ~= nil then
        if value == 1 or value == 0 then
          if value == 1 then
            selected_key = idx + 1
          end
          local beh = active_behaviors()[idx + 1] or 1
          if state.mode == 2 and beh == 3 then beh = 1 end

          if beh == 1 then
            send_midi(idx, value == 1, false)
          elseif beh == 2 then
            if value == 1 then
              toggle_states[idx] = not toggle_states[idx]
              send_midi(idx, toggle_states[idx], false)
            end
          elseif beh == 3 then
            if value == 1 then
              send_midi(idx, true, toggle_states[idx])
              toggle_states[idx] = not toggle_states[idx]
            end
          end
          if mod.menu.is_open then mod.menu.redraw() end
        end
        return
      elseif value == 1 and mod.menu.is_open then
        state.last_msg = string.format("UNMAPPED CODE: %d", ev_code)
        mod.menu.redraw()
      end
    end

    if orig_hid_event then
      orig_hid_event(id, ev_type, ev_code, value)
    end
  end
end)

-- Clean, minimal Mod Menu UI (SYSTEM > MODS > DFK02)
local sel = 1
local k3_held = false
local m = {}

m.key = function(n, z)
  if n == 2 and z == 1 then
    mod.menu.exit()
  elseif n == 3 then
    k3_held = (z == 1)
  end
end

m.enc = function(n, d)
  local max_items = (state.mode == 2) and 6 or 4
  if n == 2 then
    sel = util.clamp(sel + d, 1, max_items)
  elseif n == 3 then
    if sel == 1 then
      if k3_held then
        local target = active_behaviors()
        for i = 1, 17 do target[i] = 1 end
        for i = 0, 16 do toggle_states[i] = false end
        state.last_msg = "ALL KEYS RESET TO MOM"
      else
        state.mode = util.clamp(state.mode + d, 1, 2)
        for i = 0, 16 do toggle_states[i] = false end
        sel = util.clamp(sel, 1, (state.mode == 2) and 6 or 4)
      end
    elseif sel == 2 then
      if k3_held then
        state.port = util.clamp(state.port + d, 1, 16)
      else
        state.ch = util.clamp(state.ch + d, 1, 16)
      end
    elseif sel == 3 then
      if k3_held then
        selected_key = ((selected_key - 1 + d) % 17) + 1
      else
        local max_beh = (state.mode == 1) and 3 or 2
        local target = active_behaviors()
        local cur = target[selected_key] or 1
        target[selected_key] = util.clamp(cur + d, 1, max_beh)
        toggle_states[selected_key - 1] = false
      end
    elseif sel == 4 then
      if state.mode == 1 then
        local max_base = has_alt_cc() and 94 or 111
        state.base = util.clamp(state.base + d, 0, max_base)
      else
        if k3_held then
          state.octave = util.clamp(state.octave + d, -1, 7)
        else
          state.root = ((state.root - 1 + d) % 12) + 1
        end
        rebuild_scale()
      end
    elseif sel == 5 and state.mode == 2 then
      state.scale = util.clamp(state.scale + d, 1, #scale_names)
      rebuild_scale()
    elseif sel == 6 and state.mode == 2 then
      state.vel = util.clamp(state.vel + d, 1, 127)
    end
    save_config()
  end
  mod.menu.redraw()
end

m.redraw = function()
  screen.clear()

  screen.level(15)
  screen.move(0, 8)
  screen.text("DFK02")
  screen.level(4)
  screen.move(127, 8)
  screen.text_right(state.mode == 1 and "CC MAP" or "NOTE TRIG")

  local beh_names = {"Mom", "Toggle", "Alt CC"}
  local cur_beh = active_behaviors()[selected_key] or 1
  if state.mode == 2 and cur_beh == 3 then cur_beh = 1 end

  local rows = {
    {"Mode", state.mode == 1 and "CC Map" or "Note Trig"},
    {"Ch / Port", string.format("%d / %d", state.ch, state.port)},
    {"Key Action", string.format("K%02d: %s", selected_key, beh_names[cur_beh])},
  }

  if state.mode == 1 then
    local span = has_alt_cc() and 33 or 16
    table.insert(rows, {"Range", string.format("%d - %d", state.base, state.base + span)})
  else
    table.insert(rows, {"Root / Oct", string.format("%s / %d", note_names[state.root], state.octave)})
    table.insert(rows, {"Scale", scale_names[state.scale]})
    table.insert(rows, {"Velocity", tostring(state.vel)})
  end

  local row_spacing = (#rows > 5) and 7 or 8
  for i, r in ipairs(rows) do
    local y = 17 + (i - 1) * row_spacing
    screen.level(sel == i and 15 or 4)
    screen.move(0, y)
    screen.text(r[1])
    screen.move(127, y)
    screen.text_right(r[2])
  end

  screen.level(10)
  screen.move(0, 62)
  screen.text(state.last_msg)

  screen.update()
end

m.init = function()
  mod.menu.is_open = true
end

m.deinit = function()
  mod.menu.is_open = false
end

mod.menu.register(mod.this_name, m)
