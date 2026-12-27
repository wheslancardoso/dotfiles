-- ==============================================================================
-- ✂️ Excerpt — Recorte Cirúrgico de Clipes (60-90s) para Laboratório Acústico
-- ==============================================================================
-- Marca início (Alt+1), fim (Alt+2) e exporta o trecho de áudio em WAV/MP3
-- diretamente para english-mastery/speaking/clips/ para shadowing e Praat.
-- ==============================================================================

local mp = require 'mp'
local utils = require 'mp.utils'

local CLIP_DIR = "/mnt/dados/02_Estudos_e_Concursos/02.5_Ingles_e_Imersao/english-mastery/speaking/clips"
local start_time = nil
local end_time = nil

local function fmt_time(sec)
    if not sec then return "??:??" end
    local m = math.floor(sec / 60)
    local s = sec % 60
    return string.format("%02d:%05.2f", m, s)
end

local function set_start()
    start_time = mp.get_property_number("time-pos", 0)
    mp.osd_message("✂️ [Excerpt] Início marcado: " .. fmt_time(start_time), 2.5)
end

local function set_end()
    end_time = mp.get_property_number("time-pos", 0)
    local dur = start_time and (end_time - start_time) or 0
    mp.osd_message(string.format("✂️ [Excerpt] Fim marcado: %s (duração: %.1fs)", fmt_time(end_time), dur), 2.5)
end

local function export_clip()
    local path = mp.get_property("path", "")
    if path == "" or path:find("^%a[%a%d_]+://") then
        mp.osd_message("❌ [Excerpt] Funciona apenas para arquivos locais.", 3.0)
        return
    end
    if not start_time or not end_time or end_time <= start_time then
        mp.osd_message("⚠️ [Excerpt] Marque início (Alt+1) e fim (Alt+2) válidos primeiro.", 3.0)
        return
    end

    mp.command_native({
        name = "subprocess",
        playback_only = false,
        args = { "mkdir", "-p", CLIP_DIR }
    })

    local filename = mp.get_property("filename/no-ext", "clip"):gsub("[^%w%._-]", "_")
    if #filename > 50 then filename = filename:sub(1, 50) end
    local stamp = os.date("%Y%m%d_%H%M%S")
    local out_wav = string.format("%s/%s_%s.wav", CLIP_DIR, filename, stamp)
    local duration = end_time - start_time

    mp.osd_message(string.format("✂️ [Excerpt] Exportando %.1fs para speaking/clips/...", duration), 2.5)

    mp.command_native_async({
        name = "subprocess",
        playback_only = false,
        args = {
            "ffmpeg", "-y",
            "-ss", string.format("%.3f", start_time),
            "-i", path,
            "-t", string.format("%.3f", duration),
            "-vn", "-ac", "1", "-ar", "16000",
            out_wav
        }
    }, function(success, res)
        if success and res.status == 0 then
            mp.osd_message("✅ [Excerpt] Clipe salvo em speaking/clips/!", 3.5)
        else
            mp.osd_message("❌ [Excerpt] Erro no ffmpeg ao exportar clipe.", 3.5)
        end
    end)
end

mp.add_key_binding(nil, "set_start", set_start)
mp.add_key_binding(nil, "set_end", set_end)
mp.add_key_binding(nil, "export_clip", export_clip)
