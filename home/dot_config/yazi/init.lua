-- ==============================================================================
-- 🚀 YAZI INIT CONFIGURATION — Estética Catppuccin Mocha & Plugins de Elite
-- ==============================================================================

-- 1. Bordas Arredondadas Completas (Full Border)
require("full-border"):setup {
	type = ui.Border.ROUNDED,
}

-- 2. Indicadores de Status Git em Tempo Real no Linemode
require("git"):setup {
	order = 1500,
}

-- 3. Formatação Brasileira de Datas e Linemode Customizado (Tamanho + Data de Modificação)
local function format_br_time(raw_time)
	local time = math.floor(raw_time or 0)
	if time == 0 then
		return ""
	elseif os.date("%Y", time) == os.date("%Y") then
		return os.date("%d/%m %H:%M", time)
	else
		return os.date("%d/%m/%Y", time)
	end
end

function Linemode:mtime()
	return format_br_time(self._file.cha.mtime)
end

function Linemode:btime()
	return format_br_time(self._file.cha.btime)
end

function Linemode:size_and_mtime()
	local time_str = format_br_time(self._file.cha.mtime)

	local size = self._file:size()
	local size_str = ""
	if size then
		size_str = ya.readable_size(size)
	else
		local folder = cx.active:history(self._file.url)
		size_str = folder and (tostring(#folder.files) .. " itens") or ""
	end

	if size_str ~= "" and time_str ~= "" then
		return string.format("%s │ %s", size_str, time_str)
	elseif size_str ~= "" then
		return size_str
	else
		return time_str
	end
end

-- 4. Badge Visual de Ordenação Ativa no Header (Direita)
Header:children_add(function()
	local pref = cx.active and cx.active.pref
	if not pref then
		return ""
	end

	local sort_by = pref.sort_by or "none"
	local labels = {
		natural      = "󰒺 nat",
		alphabetical = "󰒽 abc",
		mtime        = "󰔠 mtime",
		btime        = "󰃰 btime",
		size         = "󰙴 size",
		extension    = "󰈔 ext",
		random       = "󰒝 rand",
		none         = "󰒿 none",
	}

	local label = labels[sort_by] or ("󰒺 " .. tostring(sort_by))
	local arrow = pref.sort_reverse and "↓" or "↑"

	return ui.Line {
		ui.Span(string.format("[%s %s] ", label, arrow)):fg("#89b4fa"):bold(),
	}
end, 500, Header.RIGHT)

-- 5. Alvo de Symlink na Barra de Status (Esquerda, logo após o nome)
Status:children_add(function(self)
	local h = self._current and self._current.hovered
	if h and h.link_to then
		return " -> " .. tostring(h.link_to)
	else
		return ""
	end
end, 3500, Status.LEFT)

-- 6. Metadados Completos (Data Completa + Dono:Grupo) na Barra de Status (Direita)
Status:children_add(function(self)
	local h = self._current and self._current.hovered
	if not h or ya.target_family() ~= "unix" then
		return ""
	end

	local uid = h.cha and h.cha.uid
	local gid = h.cha and h.cha.gid
	local user = (uid and ya.user_name and ya.user_name(uid)) or tostring(uid or "")
	local group = (gid and ya.group_name and ya.group_name(gid)) or tostring(gid or "")

	local time = math.floor((h.cha and h.cha.mtime) or 0)
	local mtime_str = time > 0 and os.date("%d/%m/%Y %H:%M", time) or ""

	local spans = {}
	if mtime_str ~= "" then
		spans[#spans + 1] = ui.Span(" " .. mtime_str .. " "):fg("#a6adc8")
	end
	if user ~= "" then
		spans[#spans + 1] = ui.Span(user):fg("#cba6f7"):bold()
		spans[#spans + 1] = ui.Span(":"):fg("#6c7086")
		spans[#spans + 1] = ui.Span(group .. " "):fg("#cba6f7"):bold()
	end
	return ui.Line(spans)
end, 500, Status.RIGHT)
