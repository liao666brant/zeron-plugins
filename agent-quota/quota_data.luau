local zeron = require("./zeron")("agent-quota")

local REFRESH_INTERVAL_SECONDS = 15 * 60
local REFRESH_INTERVAL_MS = REFRESH_INTERVAL_SECONDS * 1000
local cache = zeron.store("quota-cache", { rows = {}, refreshed_at = 0 })
local saved = cache:get()
if type(saved) ~= "table" then
	saved = { rows = {}, refreshed_at = 0 }
end

local rows = ui.state("agent-quota-rows", if type(saved.rows) == "table" then saved.rows else {})
local loading = ui.state("agent-quota-loading", false)
local error_text = ui.state("agent-quota-error", "")
local last_refresh = ui.state("agent-quota-last-refresh", if type(saved.refreshed_at) == "number" then saved.refreshed_at else 0)

local function trim(text: string): string
	return string.gsub(text, "^%s*(.-)%s*$", "%1")
end

local function error_message(err: any): string
	local value = tostring(err or "额度读取失败")
	return if value == "" then "额度读取失败" else value
end

local function parse_agy_usage(output: string): any
	local windows = {}
	for line in string.gmatch(output, "[^\r\n]+") do
		local group, label, remaining, reset_at = string.match(line, "^(.-)\t(.-)\t(.-)\t(.*)$")
		if group and label and remaining then
			local value = tonumber(string.match(remaining, "[%d%.]+"))
			table.insert(windows, {
				label = `{trim(group)} · {trim(label)}`,
				remaining = if value ~= nil then value else trim(remaining),
				reset_text = trim(reset_at or ""),
			})
		end
	end
	if #windows == 0 then
		return nil
	end
	return {
		provider = "antigravity",
		account = "agy",
		active = true,
		plan = "官方 CLI",
		windows = windows,
	}
end

local function read_host_usage(on_ok: (any) -> (), on_failed: (any) -> ())
	local settled = false
	local function succeed(value: any)
		if settled then
			return
		end
		settled = true
		on_ok(value)
	end
	local function fail(err: any)
		if settled then
			return
		end
		settled = true
		on_failed(err)
	end
	local function read_after_refresh(previous_error: any?)
		local refreshed = false
		local function finish_refresh()
			if refreshed then
				return
			end
			refreshed = true
			zeron.usage():after(succeed, function(err: any)
				fail(err or previous_error)
			end)
		end
		zeron.usage_refresh():after(finish_refresh, finish_refresh)
		ui.after(5000, function()
			if settled then
				return
			end
			zeron.usage():after(function(value: any)
				if type(value) == "table" and #value > 0 then
					succeed(value)
				else
					fail("额度刷新超时")
				end
			end, function(err: any)
				fail(err or previous_error or "额度读取失败")
			end)
		end)
	end
	zeron.usage():after(function(value: any)
		if type(value) == "table" and #value > 0 then
			succeed(value)
			zeron.usage_refresh():after(function() end, function() end)
		else
			read_after_refresh(nil)
		end
	end, read_after_refresh)
end

local function read_agy_usage(on_ok: (any) -> (), on_failed: (any) -> ())
	zeron.run("agy", { "usage", "--output-format", "text" }, {
		timeout = 30,
		env = { NO_COLOR = "1" },
	}):after(function(result: any)
		if result.status ~= 0 then
			local stderr = trim(tostring(result.stderr or ""))
			on_failed(if stderr == "" then `agy usage exited with status {result.status}` else stderr)
			return
		end
		local row = parse_agy_usage(tostring(result.stdout or ""))
		on_ok(if row ~= nil then row else "agy usage 没有返回可识别的额度数据")
	end, on_failed)
end

local function refresh()
	if loading:get() then
		return
	end
	loading:set(true)
	error_text:set("")

	local host_rows: any = nil
	local host_error: any = nil
	local agy_row: any = nil
	local agy_error: any = nil
	local pending = 2

	local function finish_source()
		pending -= 1
		if pending > 0 then
			return
		end

		local actual = {}
		if type(host_rows) == "table" then
			for _, value in host_rows do
				table.insert(actual, value)
			end
		end
		if agy_row ~= nil then
			table.insert(actual, agy_row)
		end

		local merged = {}
		for _, value in actual do
			table.insert(merged, value)
		end
		if host_error ~= nil then
			table.insert(merged, { provider = "zeron", account = "Zeron 账户", error = error_message(host_error) })
		end
		if agy_error ~= nil then
			table.insert(merged, { provider = "antigravity", account = "agy", error = error_message(agy_error) })
		end

		if #actual > 0 then
			local now = os.time() * 1000
			rows:set(merged)
			last_refresh:set(now)
			cache:set({ rows = actual, refreshed_at = now })
		elseif host_error == nil and agy_error == nil then
			local now = os.time() * 1000
			rows:set({})
			error_text:set("")
			last_refresh:set(now)
			cache:set({ rows = {}, refreshed_at = now })
		else
			rows:set(merged)
			error_text:set(error_message(host_error or agy_error))
		end
		loading:set(false)
	end

	read_host_usage(function(value: any)
		if type(value) == "table" then
			host_rows = value
		else
			host_error = "额度接口返回了无效数据"
		end
		finish_source()
	end, function(err: any)
		host_error = err
		finish_source()
	end)
	read_agy_usage(function(value: any)
		if type(value) == "table" then
			agy_row = value
		else
			agy_error = value
		end
		finish_source()
	end, function(err: any)
		agy_error = err
		finish_source()
	end)
end

local started = false
local function start()
	if started then
		return
	end
	started = true
	zeron.every(REFRESH_INTERVAL_SECONDS, refresh)
	local previous = last_refresh:peek()
	if type(previous) ~= "number" or previous <= 0 or os.time() * 1000 - previous >= REFRESH_INTERVAL_MS then
		refresh()
	end
end

return {
	rows = rows,
	loading = loading,
	error = error_text,
	last_refresh = last_refresh,
	refresh = refresh,
	start = start,
}
