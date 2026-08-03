--!strict
--[[
	레벨 기반 로거.

	print/warn을 직접 부르는 대신 이 모듈을 쓴다. 라이브 환경에서 디버그 로그가
	그대로 남는 것을 막고, 로그마다 출처(scope)를 강제하기 위함이다.

	사용:
		local Logger = require(ReplicatedStorage.Shared.Logger)
		local log = Logger.new("PlayerDataService")
		log:info("데이터 로드 완료: %s", player.Name)
]]

local Config = require(script.Parent.Config)

local LEVEL_ORDER: { [Config.LogLevel]: number } = {
	trace = 10,
	debug = 20,
	info = 30,
	warn = 40,
	error = 50,
}

local Logger = {}
Logger.__index = Logger

export type Logger = typeof(setmetatable(
	{} :: {
		scope: string,
	},
	Logger
))

local function shouldLog(level: Config.LogLevel): boolean
	return LEVEL_ORDER[level] >= LEVEL_ORDER[Config.LogLevel]
end

local function format(message: string, ...: any): string
	if select("#", ...) == 0 then
		return message
	end

	local ok, formatted = pcall(string.format, message, ...)
	if ok then
		return formatted
	end

	-- 포맷 인자가 어긋나도 로그 자체가 에러를 던지면 안 된다.
	return message .. " <로그 포맷 실패>"
end

function Logger.new(scope: string): Logger
	assert(
		type(scope) == "string" and scope ~= "",
		"Logger.new: scope는 비어있지 않은 문자열이어야 합니다"
	)

	return setmetatable({
		scope = scope,
	}, Logger)
end

function Logger.trace(self: Logger, message: string, ...: any)
	if shouldLog("trace") then
		print(`[TRACE][{self.scope}] {format(message, ...)}`)
	end
end

function Logger.debug(self: Logger, message: string, ...: any)
	if shouldLog("debug") then
		print(`[DEBUG][{self.scope}] {format(message, ...)}`)
	end
end

function Logger.info(self: Logger, message: string, ...: any)
	if shouldLog("info") then
		print(`[INFO][{self.scope}] {format(message, ...)}`)
	end
end

function Logger.warn(self: Logger, message: string, ...: any)
	if shouldLog("warn") then
		warn(`[WARN][{self.scope}] {format(message, ...)}`)
	end
end

-- 에러는 레벨과 무관하게 항상 남긴다. 스택 트레이스를 함께 출력한다.
function Logger.error(self: Logger, message: string, ...: any)
	warn(`[ERROR][{self.scope}] {format(message, ...)}\n{debug.traceback("", 2)}`)
end

return Logger
