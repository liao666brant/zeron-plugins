local zeron = require("./zeron")("agent-quota")
local quota = require("./quota_data")
local Icon = require("@ds/icon")
local Button = require("@ds/button")
local Menu = require("@ds/menu")
local Layout = require("@ds/layout")
local Progress = require("@ds/progress")
local Skeleton = require("@ds/skeleton")
local FadeText = require("@ds/fade_text")
local motion = require("@ds/motion")
local Mark = require("@ds/mark")

local open = ui.state("agent-quota-open", false)
local cached_rows = ui.state("agent-quota-cached-rows", {} :: { any })
local SHOW_CODEX = zeron.setting("show_codex")
local SHOW_ANTIGRAVITY = zeron.setting("show_antigravity")
local SHOW_CLAUDE_CODE = zeron.setting("show_claude_code")
local SHOW_CURSOR = zeron.setting("show_cursor")
local SHOW_DEVIN = zeron.setting("show_devin")
local SHOW_GROK = zeron.setting("show_grok")
local SHOW_HERMES = zeron.setting("show_hermes")
local SHOW_GEMINI_CLI = zeron.setting("show_gemini_cli")
local SHOW_OPENCODE = zeron.setting("show_opencode")
local SHOW_PI = zeron.setting("show_pi")
local SHOW_MUSE = zeron.setting("show_muse")
local SHOW_FX = zeron.setting("show_fx")
local SHOW_OMP = zeron.setting("show_omp")
local SHOW_REGISTRY = zeron.setting("show_registry")
local SHOW_ZERON = zeron.setting("show_zeron")
local SHOW_OTHER = zeron.setting("show_other")

local PANEL_MIN_WIDTH = 248
local PANEL_MAX_WIDTH = 356
local PANEL_MARGIN = 24
local LIST_MIN_HEIGHT = 160
local LIST_MAX_HEIGHT = 380
local METER_DURATION_MS = 200
local FADE_DURATION_MS = 160

local PROVIDER_NAMES: { [string]: string } = {
	["antigravity"] = "Antigravity",
	["antigravity-acp"] = "Antigravity",
	["claude-code"] = "Claude Code",
	["codex"] = "Codex",
	["codex-cli"] = "Codex",
	["gemini-cli"] = "Gemini CLI",
	["opencode"] = "OpenCode",
	["zeron"] = "Zeron",
}

local PROVIDER_MARKS: { [string]: string } = {
	["antigravity"] = "antigravity",
	["antigravity-acp"] = "antigravity",
	["claude-code"] = "claude",
	["codex"] = "provider-openai",
	["codex-cli"] = "provider-openai",
	["gemini-cli"] = "provider-gemini",
	["opencode"] = "opencode",
}

local function provider_enabled(provider: any): boolean
	local key = string.lower(tostring(provider or ""))
	if key == "codex" or key == "codex-cli" then
		return SHOW_CODEX:get() ~= false
	end
	if key == "antigravity" or key == "antigravity-acp" then
		return SHOW_ANTIGRAVITY:get() ~= false
	end
	if key == "claude-code" then
		return SHOW_CLAUDE_CODE:get() ~= false
	end
	if key == "cursor" then
		return SHOW_CURSOR:get() ~= false
	end
	if key == "devin" then
		return SHOW_DEVIN:get() ~= false
	end
	if key == "grok" then
		return SHOW_GROK:get() ~= false
	end
	if key == "hermes" then
		return SHOW_HERMES:get() ~= false
	end
	if key == "gemini" or key == "gemini-cli" or key == "acp.gemini" then
		return SHOW_GEMINI_CLI:get() ~= false
	end
	if key == "opencode" then
		return SHOW_OPENCODE:get() ~= false
	end
	if key == "pi" then
		return SHOW_PI:get() ~= false
	end
	if key == "muse" then
		return SHOW_MUSE:get() ~= false
	end
	if key == "fx" then
		return SHOW_FX:get() ~= false
	end
	if key == "omp" then
		return SHOW_OMP:get() ~= false
	end
	if string.sub(key, 1, 4) == "acp." then
		return SHOW_REGISTRY:get() ~= false
	end
	if key == "zeron" then
		return SHOW_ZERON:get() ~= false
	end
	return SHOW_OTHER:get() ~= false
end

local ANTIGRAVITY_MARK = [[<svg xmlns="http://www.w3.org/2000/svg" viewBox="12 17 87 80"><defs><linearGradient id="agent-quota-antigravity" x1="18" y1="91" x2="92" y2="20" gradientUnits="userSpaceOnUse"><stop stop-color="#3186FF"/><stop offset=".35" stop-color="#00B95C"/><stop offset=".68" stop-color="#FFE432"/><stop offset="1" stop-color="#FC413D"/></linearGradient></defs><path d="M89.6992 93.695C94.3659 97.195 101.366 94.8617 94.9492 88.445C75.6992 69.7783 79.7825 18.445 55.8659 18.445C31.9492 18.445 36.0325 69.7783 16.7825 88.445C9.78251 95.445 17.3658 97.195 22.0325 93.695C40.1159 81.445 38.9492 59.8617 55.8659 59.8617C72.7825 59.8617 71.6159 81.445 89.6992 93.695Z" fill="url(#agent-quota-antigravity)"/></svg>]]
local CODEX_MARK = [[<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="#AAB3C2" fill-rule="evenodd"><path d="M21.55 10.004a5.416 5.416 0 00-.478-4.501c-1.217-2.09-3.662-3.166-6.05-2.66A5.59 5.59 0 0010.831 1C8.39.995 6.224 2.546 5.473 4.838A5.553 5.553 0 001.76 7.496a5.487 5.487 0 00.691 6.5 5.416 5.416 0 00.477 4.502c1.217 2.09 3.662 3.165 6.05 2.66A5.586 5.586 0 0013.168 23c2.443.006 4.61-1.546 5.361-3.84a5.553 5.553 0 003.715-2.66 5.488 5.488 0 00-.693-6.497v.001zm-8.381 11.558a4.199 4.199 0 01-2.675-.954c.034-.018.093-.05.132-.074l4.44-2.53a.71.71 0 00.364-.623v-6.176l1.877 1.069c.02.01.033.029.036.05v5.115c-.003 2.274-1.87 4.118-4.174 4.123zM4.192 17.78a4.059 4.059 0 01-.498-2.763c.032.02.09.055.131.078l4.44 2.53c.225.13.504.13.73 0l5.42-3.088v2.138a.068.068 0 01-.027.057L9.9 19.288c-1.999 1.136-4.552.46-5.707-1.51h-.001zM3.023 8.216A4.15 4.15 0 015.198 6.41l-.002.151v5.06a.711.711 0 00.364.624l5.42 3.087-1.876 1.07a.067.067 0 01-.063.005l-4.489-2.559c-1.995-1.14-2.679-3.658-1.53-5.63h.001zm15.417 3.54l-5.42-3.088L14.896 7.6a.067.067 0 01.063-.006l4.489 2.557c1.998 1.14 2.683 3.662 1.529 5.633a4.163 4.163 0 01-2.174 1.807V12.38a.71.71 0 00-.363-.623zm1.867-2.773a6.04 6.04 0 00-.132-.078l-4.44-2.53a.731.731 0 00-.729 0l-5.42 3.088V7.325a.068.068 0 01.027-.057L14.1 4.713c2-1.137 4.555-.46 5.707 1.513.487.833.664 1.809.499 2.757h.001zm-11.741 3.81l-1.877-1.068a.065.065 0 01-.036-.051V6.559c.001-2.277 1.873-4.122 4.181-4.12.976 0 1.92.338 2.671.954-.034.018-.092.05-.131.073l-4.44 2.53a.71.71 0 00-.365.623l-.003 6.173v.002zm1.02-2.168L12 9.25l2.414 1.375v2.75L12 14.75l-2.415-1.375v-2.75z"/></svg>]]

local WINDOW_GROUP_NAMES: { [string]: string } = {
	["Gemini Models"] = "Gemini 模型",
	["Claude and GPT models"] = "Claude 与 GPT 模型",
	["Claude and GPT Models"] = "Claude 与 GPT 模型",
}

local WINDOW_LABEL_NAMES: { [string]: string } = {
	["Week"] = "每周额度",
	["Weekly Limit Remaining"] = "每周剩余额度",
	["Day"] = "每日额度",
	["Daily"] = "每日额度",
	["Daily Limit Remaining"] = "每日剩余额度",
	["Hour"] = "每小时额度",
	["Hourly"] = "每小时额度",
	["Hourly Limit Remaining"] = "每小时剩余额度",
	["Five Hour"] = "5 小时额度",
	["Five Hour Limit Remaining"] = "5 小时剩余额度",
	["Five-Hour Limit Remaining"] = "5 小时剩余额度",
	["Month"] = "每月额度",
	["Monthly"] = "每月额度",
	["Monthly Limit Remaining"] = "每月剩余额度",
	["Year"] = "每年额度",
	["Yearly Limit Remaining"] = "每年剩余额度",
	["Limit Remaining"] = "剩余额度",
	["Remaining"] = "剩余额度",
}

local function provider_name(provider: any): string
	local value = tostring(provider or "未知 Agent")
	return PROVIDER_NAMES[value] or value
end

local function window_label(value: any): string
	local text = tostring(value or "额度窗口")
	local group, label = string.match(text, "^(.-)%s*·%s*(.-)$")
	if group ~= nil and label ~= nil then
		return `{WINDOW_GROUP_NAMES[group] or group} · {WINDOW_LABEL_NAMES[label] or label}`
	end
	return WINDOW_LABEL_NAMES[text] or text
end

local FIVE_HOUR_TERMS = { "five hour", "five-hour", "5 hour", "5-hour", "5h", "五小时" }
local WEEKLY_TERMS = { "weekly", "week", "每周" }
local ANTIGRAVITY_TITLEBAR_GROUP = "gemini models"

local function find_window(item: any, terms: any, group_name: string?): any
	if type(item) ~= "table" or type(item.windows) ~= "table" then
		return nil
	end
	for _, window in item.windows do
		local label = string.lower(tostring(if type(window) == "table" then window.label else ""))
		local group = string.match(label, "^(.-)%s*·")
		if group_name == nil or group == group_name then
			for _, term in terms do
				if string.find(label, term, 1, true) ~= nil then
					return window
				end
			end
		end
	end
	return nil
end

local function compact_remaining(window: any): string
	if type(window) ~= "table" then
		return "—"
	end
	if type(window.remaining) == "number" then
		return `{math.floor(math.clamp(window.remaining, 0, 100) + 0.5)}%`
	end
	if window.remaining ~= nil and tostring(window.remaining) ~= "" then
		return tostring(window.remaining)
	end
	if type(window.used) == "number" then
		return `{math.floor(math.clamp(100 - window.used, 0, 100) + 0.5)}%`
	end
	return "—"
end

local function has_valid_row(list: any): boolean
	if type(list) ~= "table" then
		return false
	end
	for _, item in list do
		if type(item) == "table" then
			local has_err = type(item.error) == "string" and item.error ~= ""
			local has_windows = type(item.windows) == "table" and #item.windows > 0
			if not has_err or has_windows then
				return true
			end
		end
	end
	return false
end

do
	local initial = quota.rows:peek()
	if has_valid_row(initial) then
		cached_rows:set(initial)
	end
end

ui.effect(function()
	local current = quota.rows:get()
	if has_valid_row(current) then
		cached_rows:set(current)
	end
end)

local function visible_rows(): { any }
	local function enabled_rows(list: any): { any }
		local result = {}
		if type(list) ~= "table" then
			return result
		end
		for _, item in list do
			if type(item) == "table" and provider_enabled(item.provider) then
				table.insert(result, item)
			end
		end
		return result
	end
	local current = quota.rows:get()
	if has_valid_row(current) then
		return enabled_rows(current)
	end
	local err = quota.error:get()
	local backup = cached_rows:get()
	if err ~= "" and type(backup) == "table" and #backup > 0 then
		return enabled_rows(backup)
	end
	return enabled_rows(current)
end

local display_rows = ui.computed(visible_rows)

local window_size = ui.shared("zeron.window", { width = 1280, height = 800 })

local function window_dimensions(): (number, number)
	local ok, value = pcall(function(): any
		return window_size:get()
	end)
	if ok and type(value) == "table" then
		local width = if type(value.width) == "number" and value.width > 0 then value.width else 1280
		local height = if type(value.height) == "number" and value.height > 0 then value.height else 800
		return width, height
	end
	return 1280, 800
end

local function panel_width(): number
	local width = window_dimensions()
	return math.clamp(width - PANEL_MARGIN, PANEL_MIN_WIDTH, PANEL_MAX_WIDTH)
end

local function list_max_height(): number
	local _, height = window_dimensions()
	return math.clamp(height - 172, LIST_MIN_HEIGHT, LIST_MAX_HEIGHT)
end

local function format_refresh_time(ts: any): string
	if type(ts) ~= "number" or ts <= 0 then
		return "尚未刷新"
	end
	local seconds = math.floor(ts / 1000)
	local ok, dt = pcall(os.date, "*t", seconds)
	local now_ok, now = pcall(os.date, "*t")
	if not ok or type(dt) ~= "table" then
		return "尚未刷新"
	end
	if now_ok and type(now) == "table" then
		if dt.year == now.year and dt.month == now.month and dt.day == now.day then
			return string.format("%02d:%02d:%02d", dt.hour, dt.min, dt.sec)
		end
		if dt.year == now.year then
			return string.format("%02d-%02d %02d:%02d", dt.month, dt.day, dt.hour, dt.min)
		end
	end
	return string.format("%04d-%02d-%02d %02d:%02d", dt.year, dt.month, dt.day, dt.hour, dt.min)
end

local function refresh_meta_text(): string
	local ts = quota.last_refresh:get()
	local is_loading = quota.loading:get()
	local has_time = type(ts) == "number" and ts > 0
	if is_loading then
		if has_time then
			return `上次刷新 {format_refresh_time(ts)} · 正在刷新…`
		end
		return "尚未刷新 · 正在读取…"
	end
	if has_time then
		return `上次刷新 {format_refresh_time(ts)}`
	end
	return "尚未刷新"
end

local function remaining_ratio(window: any): number?
	if type(window) ~= "table" then
		return nil
	end
	if type(window.remaining) == "number" then
		return math.clamp(window.remaining / 100, 0, 1)
	end
	if type(window.used) == "number" then
		return math.clamp((100 - window.used) / 100, 0, 1)
	end
	return nil
end

local function remaining_text(window: any): string
	if type(window) ~= "table" then
		return "—"
	end
	if type(window.remaining) == "number" then
		local pct = math.floor(math.clamp(window.remaining, 0, 100) + 0.5)
		return `{pct}% 剩余`
	end
	if window.remaining ~= nil and tostring(window.remaining) ~= "" then
		return `{tostring(window.remaining)} 剩余`
	end
	if type(window.used) == "number" then
		local pct = math.floor(math.clamp(100 - window.used, 0, 100) + 0.5)
		return `{pct}% 剩余`
	end
	return "—"
end

local function ratio_value_color(ratio: number?): string
	if ratio == nil then
		return "$text.secondary"
	end
	if ratio < 0.2 then
		return "$danger"
	end
	if ratio < 0.5 then
		return "$warning"
	end
	return "$text.primary"
end

local function ratio_bar_color(ratio: number?): string
	if ratio == nil then
		return "$text.tertiary"
	end
	if ratio < 0.2 then
		return "$danger"
	end
	if ratio < 0.5 then
		return "$warning"
	end
	return "$accent"
end

local function reset_text(value: any): string
	if type(value) == "string" and value ~= "" then
		if string.sub(value, 1, 6) == "重置" then
			return value
		end
		return `重置 {value}`
	end
	if type(value) ~= "number" then
		return ""
	end
	local minutes = math.max(0, math.floor((value - os.time() * 1000) / 60000))
	if minutes < 1 then
		return "即将重置"
	end
	if minutes < 60 then
		return `约 {minutes} 分钟后重置`
	end
	if minutes < 24 * 60 then
		local hours = math.floor(minutes / 60)
		local rem = minutes % 60
		if rem > 0 then
			return `约 {hours} 小时 {rem} 分钟后重置`
		end
		return `约 {hours} 小时后重置`
	end
	local days = math.floor(minutes / (24 * 60))
	local hours = math.floor((minutes % (24 * 60)) / 60)
	if hours > 0 then
		return `约 {days} 天 {hours} 小时后重置`
	end
	return `约 {days} 天后重置`
end

local function current_row(item: any, row_state: any): any
	if row_state == nil then
		return item
	end
	local ok, value = pcall(function()
		return row_state:get()
	end)
	return if ok and value ~= nil then value else item
end

local function provider_icon(provider: any): Node
	local key = string.lower(tostring(provider or ""))
	local mark_name = PROVIDER_MARKS[key]
	if mark_name ~= nil then
		local mark_node = if mark_name == "antigravity"
			then ui.svg { code = ANTIGRAVITY_MARK, w = 16, h = 16, shrink = 0, aria_hidden = true }
			elseif mark_name == "provider-openai"
			then ui.svg { code = CODEX_MARK, w = 16, h = 16, shrink = 0, aria_hidden = true }
			else Mark { name = mark_name, size = 16, bare = true }
		return ui.div {
			w = 20,
			h = 20,
			shrink = 0,
			items = "center",
			justify = "center",
			color = "$text.secondary",
			mark_node,
		}
	end
	return ui.div {
		w = 20,
		h = 20,
		shrink = 0,
		items = "center",
		justify = "center",
		color = "$text.tertiary",
		Icon { name = "bot", size = 15 },
	}
end

local function quota_meter(get_ratio: () -> number?): Node
	local track = ui.ref()
	local target_width = ui.computed(function(): number
		local ratio = get_ratio()
		local full = track.width or 0
		if ratio == nil or full <= 0 then
			return 0
		end
		return math.clamp(ratio, 0, 1) * full
	end)
	return ui.div {
		ref = track,
		relative = true,
		w_full = true,
		h = 4,
		overflow = "hidden",
		rounded = "$radius.full",
		bg = "$zeron.switch.track",
		ui.div {
			absolute = true,
			left = 0,
			top = 0,
			h = 4,
			rounded = "$radius.full",
			bg = function(): string
				return ratio_bar_color(get_ratio())
			end,
			w = motion.tween(target_width, { duration = METER_DURATION_MS, ease = "out(3)" }),
		},
	}
end

local function window_line(item: any, row_state: any, index: number): Node
	local function get_window(): any
		local row = current_row(item, row_state)
		local windows = row.windows
		return if type(windows) == "table" then windows[index] else nil
	end
	local function get_ratio(): number?
		return remaining_ratio(get_window())
	end
	local function get_reset(): string
		local window = get_window()
		if type(window) ~= "table" then
			return ""
		end
		return reset_text(window.resets_at or window.reset_text)
	end
	return ui.column {
		w_full = true,
		gap = "$space.1",
		py = "$zeron.space.hair",
		ui.row {
			w_full = true,
			items = "center",
			justify = "between",
			gap = "$space.2",
			FadeText {
				function(): string
					local window = get_window()
					return if type(window) == "table" then window_label(window.label) else ""
				end,
				grow = 1,
				min_w = 0,
				text_size = "$font.size.xs",
				color = "$text.secondary",
			},
			ui.text {
				function(): string
					return remaining_text(get_window())
				end,
				literal = true,
				shrink = 0,
				tabular = true,
				text_size = "$font.size.xs",
				weight = "$font.weight.medium",
				color = function(): string
					return ratio_value_color(get_ratio())
				end,
			},
		},
		ui.show(function(): boolean
			return get_ratio() ~= nil
		end, quota_meter(get_ratio)),
		ui.show(function(): boolean
			return get_reset() ~= ""
		end, ui.text {
			get_reset,
			literal = true,
			tabular = true,
			text_size = "$font.size.xs",
			color = "$text.tertiary",
		}),
	}
end

local function window_lines(item: any, row_state: any): Node
	return ui.each(ui.computed(function()
		local row = current_row(item, row_state)
		return if type(row.windows) == "table" then row.windows else {}
	end), function(_window: any, index: number): Node
		return window_line(item, row_state, index)
	end, {
		key = function(window: any, index: number): string
			return `{tostring(window.label or "window")}:{index}`
		end,
	})
end

local function usage_row(item: any, index: number, row_state: any): Node
	local row = current_row(item, row_state)
	local content = ui.column {
		w_full = true,
		gap = "$space.2",
		py = "$space.3",
		ui.row {
			w_full = true,
			items = "center",
			gap = "$space.2",
			provider_icon(row.provider),
			ui.column {
				grow = 1,
				min_w = 0,
				gap = "$zeron.space.hair",
				ui.row {
					w_full = true,
					items = "center",
					gap = "$space.2",
					FadeText {
						function(): string
							local value = current_row(row, row_state)
							return provider_name(value.provider)
						end,
						grow = 1,
						min_w = 0,
						text_size = "$font.size.sm",
						weight = "$font.weight.medium",
						color = "$text.primary",
					},
					ui.show(function(): boolean
						local value = current_row(row, row_state)
						return value.active == true
					end, ui.row {
						shrink = 0,
						items = "center",
						gap = "$space.1",
						ui.div {
							w = 5,
							h = 5,
							shrink = 0,
							rounded = "$radius.full",
							bg = "$success",
						},
						ui.text {
							"当前",
							literal = true,
							text_size = "$font.size.xs",
							color = "$text.tertiary",
						},
					}),
				},
				FadeText {
					function(): string
						local value = current_row(row, row_state)
						local account = tostring(value.account or "默认账户")
						if value.plan ~= nil and tostring(value.plan) ~= "" then
							return `{account} · {tostring(value.plan)}`
						end
						return account
					end,
					w_full = true,
					text_size = "$font.size.xs",
					color = "$text.tertiary",
				},
			},
		},
		ui.show(function(): boolean
			local value = current_row(row, row_state)
			return type(value.error) == "string" and value.error ~= ""
		end, ui.row {
			w_full = true,
			items = "start",
			gap = "$space.2",
			px = "$space.2",
			py = "$zeron.space.tight",
			rounded = "$radius.md",
			bg = "$zeron.tone.danger.wash",
			border = 1,
			border_color = "$zeron.tone.danger.edge",
			ui.div {
				pt = 1,
				shrink = 0,
				color = "$danger",
				Icon { name = "danger-triangle", size = 12 },
			},
			ui.text {
				function(): string
					local value = current_row(row, row_state)
					return tostring(value.error or "")
				end,
				literal = true,
				grow = 1,
				min_w = 0,
				wrap = true,
				text_size = "$font.size.xs",
				color = "$danger",
			},
		}),
		ui.show(function(): boolean
			local value = current_row(row, row_state)
			return type(value.windows) == "table" and #value.windows > 0
		end, ui.column {
			w_full = true,
			gap = "$space.2",
			window_lines(row, row_state),
		}),
	}
	if index > 1 then
		return ui.column {
			w_full = true,
			gap = 0,
			Layout.Divider {},
			content,
		}
	end
	return content
end

local function has_cached_content(): boolean
	local list = display_rows:get()
	return type(list) == "table" and #list > 0 and (has_valid_row(list) or quota.error:get() == "")
end

local function panel_state(): string
	if has_cached_content() then
		return "rows"
	end
	if quota.loading:get() then
		return "loading"
	end
	if quota.error:get() ~= "" then
		return "error"
	end
	return "empty"
end

local function loading_bar(props: { w: any?, h: number?, w_full: boolean?, rounded: string? }): Node
	if motion.reduced_now() then
		return ui.div {
			w = props.w,
			w_full = props.w_full,
			h = props.h or 10,
			shrink = 0,
			rounded = props.rounded or "$radius.sm",
			bg = "$zeron.secondary.hover",
			opacity = 0.7,
			aria_hidden = true,
		}
	end
	return Skeleton.Bar(props)
end

local function skeleton_group(): Node
	return ui.column {
		w_full = true,
		gap = "$space.2",
		py = "$space.3",
		ui.row {
			w_full = true,
			items = "center",
			gap = "$space.2",
			loading_bar { w = 18, h = 18, rounded = "$radius.sm" },
			ui.column {
				grow = 1,
				min_w = 0,
				gap = "$space.1",
				loading_bar { w = 104, h = 11 },
				loading_bar { w = 148, h = 9 },
			},
		},
		ui.column {
			w_full = true,
			gap = "$space.1",
			ui.row {
				w_full = true,
				justify = "between",
				loading_bar { w = 96, h = 9 },
				loading_bar { w = 52, h = 9 },
			},
			loading_bar { w_full = true, h = 4, rounded = "$radius.full" },
		},
	}
end

local function loading_view(): Node
	return ui.column {
		w_full = true,
		px = "$space.3",
		py = "$space.1",
		gap = 0,
		skeleton_group(),
		Layout.Divider {},
		skeleton_group(),
		ui.row {
			w_full = true,
			pb = "$space.3",
			pt = "$space.1",
			items = "center",
			gap = "$space.2",
			ui.text {
				"正在读取已接入 Agent 的额度…",
				literal = true,
				text_size = "$font.size.xs",
				color = "$text.tertiary",
			},
		},
	}
end

local function error_view(): Node
	return ui.column {
		w_full = true,
		px = "$space.3",
		py = "$space.4",
		gap = "$space.3",
		ui.row {
			w_full = true,
			items = "start",
			gap = "$space.2",
			ui.div {
				pt = 1,
				shrink = 0,
				color = "$danger",
				Icon { name = "danger-triangle", size = 15 },
			},
			ui.column {
				grow = 1,
				min_w = 0,
				gap = "$space.1",
				ui.text {
					"额度读取失败",
					literal = true,
					text_size = "$font.size.sm",
					weight = "$font.weight.medium",
					color = "$text.primary",
				},
				ui.text {
					function(): string
						return quota.error:get()
					end,
					literal = true,
					wrap = true,
					text_size = "$font.size.xs",
					color = "$danger",
				},
				ui.text {
					"请检查 Agent 登录状态或稍后重试。",
					literal = true,
					wrap = true,
					text_size = "$font.size.xs",
					color = "$text.tertiary",
				},
			},
		},
		ui.row {
			w_full = true,
			justify = "end",
			Button {
				size = "xs",
				tone = "secondary",
				busy = quota.loading,
				disabled = function(): boolean
					return quota.loading:get()
				end,
				on_click = quota.refresh,
				Icon { name = "refresh", size = 12 },
				ui.text { "重试", literal = true, text_size = "$font.size.xs", weight = "$font.weight.medium" },
			},
		},
	}
end

local function empty_view(): Node
	return ui.column {
		w_full = true,
		px = "$space.3",
		py = "$space.4",
		gap = "$space.2",
		ui.row {
			w_full = true,
			items = "center",
			gap = "$space.2",
			ui.div {
				shrink = 0,
				color = "$text.tertiary",
				Icon { name = "info-circle", size = 15 },
			},
			ui.text {
				"暂无已接入 Agent 的额度数据",
				literal = true,
				text_size = "$font.size.sm",
				weight = "$font.weight.medium",
				color = "$text.secondary",
			},
		},
		ui.text {
			"当前宿主与 CLI 未返回可查询的账户，可点击右上角刷新重试。",
			literal = true,
			wrap = true,
			text_size = "$font.size.xs",
			color = "$text.tertiary",
		},
	}
end

local function cached_error_banner(): Node
	return ui.show(function(): boolean
		return quota.error:get() ~= "" and has_cached_content()
	end, ui.div {
		w_full = true,
		px = "$space.3",
		pt = "$space.2",
		ui.row {
			w_full = true,
			items = "start",
			gap = "$space.2",
			px = "$space.2",
			py = "$space.2",
			rounded = "$radius.md",
			bg = "$zeron.tone.danger.wash",
			border = 1,
			border_color = "$zeron.tone.danger.edge",
			ui.div {
				pt = 1,
				shrink = 0,
				color = "$danger",
				Icon { name = "danger-triangle", size = 13 },
			},
			ui.column {
				grow = 1,
				min_w = 0,
				gap = "$zeron.space.hair",
				ui.text {
					"刷新失败，当前显示缓存数据",
					literal = true,
					text_size = "$font.size.xs",
					weight = "$font.weight.medium",
					color = "$danger",
				},
				ui.text {
					function(): string
						return quota.error:get()
					end,
					literal = true,
					wrap = true,
					text_size = "$font.size.xs",
					color = "$text.secondary",
				},
			},
		},
	})
end

local PopupContent = ui.component(function(): Node
	local entered = ui.use_state(motion.reduced_now())
	return ui.column {
		w_full = true,
		gap = 0,
		opacity = motion.tween(entered, { from = 0, to = 1, duration = FADE_DURATION_MS, ease = motion.EASE }),
		on_mount = function()
			entered:set(true)
		end,
		ui.row {
			w_full = true,
			px = "$space.3",
			py = "$space.3",
			items = "center",
			justify = "between",
			gap = "$space.2",
			ui.column {
				grow = 1,
				min_w = 0,
				gap = "$zeron.space.hair",
				ui.text {
					"Agent 额度",
					literal = true,
					text_size = "$font.size.sm",
					weight = "$font.weight.semibold",
					color = "$text.primary",
				},
				ui.row {
					w_full = true,
					items = "center",
					gap = "$space.1",
					ui.div {
						shrink = 0,
						color = "$text.tertiary",
						Icon { name = "clock-circle", size = 11 },
					},
					FadeText {
						refresh_meta_text,
						grow = 1,
						min_w = 0,
						tabular = true,
						text_size = "$font.size.xs",
						color = "$text.tertiary",
					},
				},
			},
			Button {
				size = "xs",
				tone = "secondary",
				shrink = 0,
				busy = quota.loading,
				disabled = function(): boolean
					return quota.loading:get()
				end,
				tooltip = "手动刷新额度",
				tooltip_placement = { side = "bottom", align = "center", offset = 4 },
				on_click = quota.refresh,
				Icon { name = "refresh", size = 12 },
				ui.text { "刷新", literal = true, text_size = "$font.size.xs", weight = "$font.weight.medium" },
			},
		},
		ui.div {
			relative = true,
			w_full = true,
			Layout.Divider {},
			ui.show(function(): boolean
				return quota.loading:get()
			end, ui.div {
				absolute = true,
				left = 0,
				right = 0,
				top = -1,
				Progress.ProgressBar {
					value = nil,
					size = "thin",
					w_full = true,
					tone = "accent",
					label = "正在刷新额度",
				},
			}),
		},
		cached_error_banner(),
		ui.presence(panel_state, function(kind: string): Node
			if kind == "loading" then
				return loading_view()
			elseif kind == "error" then
				return error_view()
			elseif kind == "empty" then
				return empty_view()
			end
			return ui.scroll {
				w_full = true,
				max_h = list_max_height,
				fade = { 10, 10 },
				fade_overflow = true,
				ui.column {
					w_full = true,
					px = "$space.3",
					gap = 0,
					ui.each(display_rows, usage_row, {
						key = function(item: any, index: number): string
							return `{tostring(item.provider or "unknown")}:{tostring(item.account or index)}`
						end,
					}),
				},
			}
		end, { w_full = true }),
		Layout.Divider {},
		ui.row {
			w_full = true,
			px = "$space.3",
			py = "$space.2",
			items = "center",
			justify = "between",
			gap = "$space.2",
			ui.text {
				"每 15 分钟自动更新",
				literal = true,
				text_size = "$font.size.xs",
				color = "$text.tertiary",
			},
			ui.show(has_cached_content, ui.text {
				function(): string
					local list = display_rows:get()
					local count = if type(list) == "table" then #list else 0
					return `{count} 个账户`
				end,
				literal = true,
				tabular = true,
				text_size = "$font.size.xs",
				color = "$text.tertiary",
			}),
		},
	}
end)

local function titlebar_rows(): { any }
	local rows = display_rows:get()
	local result = {}
	if type(rows) ~= "table" then
		return result
	end
	for _, item in rows do
		if type(item) == "table" and type(item.windows) == "table" and #item.windows > 0 then
			table.insert(result, item)
		end
	end
	return result
end

local titlebar_display = ui.computed(titlebar_rows)

local function titlebar_agent(item: any): Node
	local provider = string.lower(tostring(item.provider or ""))
	local group_name = if provider == "antigravity" or provider == "antigravity-acp"
		then ANTIGRAVITY_TITLEBAR_GROUP
		else nil
	local five_hour = find_window(item, FIVE_HOUR_TERMS, group_name)
	local weekly = find_window(item, WEEKLY_TERMS, group_name)
	local five_hour_text = if five_hour == nil
		then nil
		else ui.text {
			function(): string
				return `5小时 {compact_remaining(five_hour)}`
			end,
			literal = true,
			tabular = true,
			text_size = "$font.size.xs",
			color = ratio_value_color(remaining_ratio(five_hour)),
		}
	return ui.row {
		shrink = 0,
		items = "center",
		gap = "$space.1",
		tooltip = provider_name(item.provider),
		provider_icon(item.provider),
		five_hour_text,
		ui.text {
			function(): string
				return `每周 {compact_remaining(weekly)}`
			end,
			literal = true,
			tabular = true,
			text_size = "$font.size.xs",
			color = ratio_value_color(remaining_ratio(weekly)),
		},
	}
end

local function titlebar_empty(): Node
	return ui.row {
		shrink = 0,
		items = "center",
		gap = "$space.1",
		Icon { name = "wallet", size = 14 },
		ui.text {
			"额度",
			literal = true,
			text_size = "$font.size.xs",
			color = "$text.secondary",
		},
	}
end

zeron.place {
	at = "#titlebar-actions",
	before = function(): Node
		quota.start()
		local trigger = ui.button {
			h = 24,
			px = "$space.2",
			rounded = "$radius.md",
			bg = "#00000000",
			hover = { bg = "$zeron.bar.hover" },
			active = { bg = "$zeron.bar.pressed" },
			cursor = "pointer",
			items = "center",
			gap = "$space.2",
			tooltip = "Agent 额度",
			tooltip_placement = { side = "bottom", align = "end", offset = 4 },
			on_click = function()
				open:set(not open:peek())
			end,
			ui.show(function(): boolean
				return #titlebar_display:get() > 0
			end, ui.row {
				items = "center",
				gap = "$space.2",
				ui.each(titlebar_display, titlebar_agent, {
					key = function(item: any, index: number): string
						return `{tostring(item.provider or "unknown")}:{tostring(item.account or index)}`
					end,
				}),
			}),
			ui.show(function(): boolean
				return #titlebar_display:get() == 0
			end, titlebar_empty()),
		}
		return ui.popover(Menu.panel {
			open = open,
			anchor = trigger,
			label = "Agent 额度",
			placement = { side = "bottom", align = "end", offset = 6 },
			w = panel_width,
			p = 0,
			gap = 0,
			overflow = "hidden",
			build = function(): Node
				return PopupContent {}
			end,
		})
	end,
}
