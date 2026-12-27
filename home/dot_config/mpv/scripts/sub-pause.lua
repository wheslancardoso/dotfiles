-- ==============================================================================
-- ⏸️ Sub-Pause & Blind Shadowing — Estação de Shadowing em 4 Passos no MPV
-- ==============================================================================
-- 1. Toggle Auto-Pause (p): Pausa automaticamente ao final de cada legenda
--    para repetição controlada (Delayed / Prosodic Shadowing).
-- 2. Toggle Blind-Sub (Alt+v): Oculta a legenda enquanto o vídeo toca e mostra
--    automaticamente ao pausar (Passo 4 do Shadowing — sem depender do texto).
-- ==============================================================================

local mp = require 'mp'

local auto_pause = false
local hide_while_playing = false
local last_sub_end = nil
local paused_for_sub = false

local function show_osd(msg_text)
    mp.osd_message(msg_text, 2.5)
end

local function toggle_auto_pause()
    auto_pause = not auto_pause
    paused_for_sub = false
    if auto_pause then
        show_osd("⏸️ [Shadowing] Auto-Pause no fim da legenda: LIGADO")
    else
        show_osd("▶️ [Shadowing] Auto-Pause no fim da legenda: DESLIGADO")
    end
end

local function toggle_hide_playing()
    hide_while_playing = not hide_while_playing
    if hide_while_playing then
        local is_paused = mp.get_property_bool("pause", false)
        mp.set_property_bool("sub-visibility", is_paused)
        show_osd("🙈 [Shadowing] Legenda oculta ao tocar (aparece na pausa): LIGADO")
    else
        mp.set_property_bool("sub-visibility", true)
        show_osd("👁️ [Shadowing] Legenda oculta ao tocar: DESLIGADO")
    end
end

mp.observe_property("pause", "bool", function(_, is_paused)
    if hide_while_playing then
        mp.set_property_bool("sub-visibility", is_paused == true)
    end
    if not is_paused then
        paused_for_sub = false
    end
end)

mp.observe_property("sub-end", "number", function(_, sub_end)
    if sub_end and sub_end ~= last_sub_end then
        last_sub_end = sub_end
        paused_for_sub = false
    end
end)

mp.observe_property("time-pos", "number", function(_, pos)
    if not auto_pause or not pos or paused_for_sub then
        return
    end
    local sub_end = mp.get_property_number("sub-end")
    local sub_text = mp.get_property("sub-text", "")
    if sub_end and sub_text ~= "" then
        local sub_delay = mp.get_property_number("sub-delay", 0)
        local target_end = sub_end + sub_delay
        if pos >= (target_end - 0.06) and pos <= (target_end + 0.25) then
            paused_for_sub = true
            mp.set_property_bool("pause", true)
        end
    end
end)

mp.add_key_binding(nil, "toggle", toggle_auto_pause)
mp.add_key_binding(nil, "toggle_hide_playing", toggle_hide_playing)
