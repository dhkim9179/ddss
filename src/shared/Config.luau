--!strict
--[[
	게임 전역 설정. 하드코딩된 매직 넘버는 여기에 모은다.

	런타임에 변경되면 안 되므로 freeze 한다. 값을 바꿔야 하는 경우
	새 테이블을 만들어 반환하는 헬퍼를 별도로 두고, 이 테이블은 읽기 전용으로 유지한다.
]]

local RunService = game:GetService("RunService")

export type LogLevel = "trace" | "debug" | "info" | "warn" | "error"

export type ConfigData = {
	GameName: string,
	IsStudio: boolean,
	LogLevel: LogLevel,
	RemoteFolderName: string,
	RemoteWaitTimeout: number,
}

local Config: ConfigData = {
	GameName = "ddss",

	-- Studio에서만 켜지는 개발 편의 기능의 기준값.
	IsStudio = RunService:IsStudio(),

	-- Studio에서는 상세 로그, 라이브에서는 정보 이상만.
	LogLevel = if RunService:IsStudio() then "debug" else "info",

	-- Net 모듈이 리모트를 모아두는 ReplicatedStorage 하위 폴더 이름.
	RemoteFolderName = "Remotes",

	-- 클라이언트가 리모트를 기다리는 최대 시간(초).
	RemoteWaitTimeout = 15,
}

return table.freeze(Config)
