--!strict
--[[
	리모트 이벤트/함수 래퍼.

	서버가 리모트를 생성하고, 클라이언트는 이름으로 가져다 쓴다.
	Instance.new를 흩뿌리는 대신 여기를 통과시켜서:
	  - 리모트 이름이 한 곳에 모이고
	  - 클라이언트에서 존재하지 않는 리모트를 요청하면 명확하게 실패한다.

	주의: 클라이언트에서 넘어오는 모든 인자는 신뢰할 수 없다.
	핸들러 안에서 반드시 타입과 범위를 검증할 것.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(script.Parent.Config)

local IS_SERVER = RunService:IsServer()

local Net = {}

local function getRemoteFolder(): Folder
	if IS_SERVER then
		local existing = ReplicatedStorage:FindFirstChild(Config.RemoteFolderName)
		if existing then
			return existing :: Folder
		end

		local folder = Instance.new("Folder")
		folder.Name = Config.RemoteFolderName
		folder.Parent = ReplicatedStorage
		return folder
	end

	local folder = ReplicatedStorage:WaitForChild(Config.RemoteFolderName, Config.RemoteWaitTimeout)
	if not folder then
		error(
			`Net: '{Config.RemoteFolderName}' 폴더를 {Config.RemoteWaitTimeout}초 안에 찾지 못했습니다. `
				.. `서버 부트스트랩이 실행됐는지 확인하세요.`,
			2
		)
	end

	return folder :: Folder
end

local function getOrCreate<T>(className: string, name: string): T
	local folder = getRemoteFolder()

	if IS_SERVER then
		local existing = folder:FindFirstChild(name)
		if existing then
			if not existing:IsA(className) then
				error(
					`Net: '{name}'이(가) 이미 {existing.ClassName}으로 존재합니다 ({className} 요청)`,
					3
				)
			end
			return existing :: any
		end

		local remote = Instance.new(className)
		remote.Name = name
		remote.Parent = folder
		return remote :: any
	end

	local remote = folder:WaitForChild(name, Config.RemoteWaitTimeout)
	if not remote then
		error(
			`Net: 리모트 '{name}'을(를) {Config.RemoteWaitTimeout}초 안에 찾지 못했습니다`,
			3
		)
	end
	if not remote:IsA(className) then
		error(
			`Net: 리모트 '{name}'의 타입이 {remote.ClassName}입니다 ({className} 기대)`,
			3
		)
	end

	return remote :: any
end

--[[
	RemoteEvent를 가져온다. 서버에서 호출하면 없을 때 생성하고,
	클라이언트에서 호출하면 서버가 만들 때까지 기다린다.
]]
function Net.event(name: string): RemoteEvent
	assert(
		type(name) == "string" and name ~= "",
		"Net.event: name은 비어있지 않은 문자열이어야 합니다"
	)
	return getOrCreate("RemoteEvent", name)
end

--[[
	RemoteFunction을 가져온다.

	가능하면 RemoteEvent를 쓰는 것을 권장한다. RemoteFunction은 상대편에서
	yield하거나 에러를 던지면 호출자가 영구히 멈출 수 있다.
]]
function Net.func(name: string): RemoteFunction
	assert(
		type(name) == "string" and name ~= "",
		"Net.func: name은 비어있지 않은 문자열이어야 합니다"
	)
	return getOrCreate("RemoteFunction", name)
end

--[[
	UnreliableRemoteEvent — 위치 동기화처럼 유실돼도 되는 고빈도 데이터용.
]]
function Net.unreliableEvent(name: string): UnreliableRemoteEvent
	assert(
		type(name) == "string" and name ~= "",
		"Net.unreliableEvent: name은 비어있지 않은 문자열이어야 합니다"
	)
	return getOrCreate("UnreliableRemoteEvent", name)
end

return Net
