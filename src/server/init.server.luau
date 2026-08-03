--!strict
--[[
	서버 진입점.

	ServerScriptService.Server 로 매핑된다. 하는 일은 부팅뿐이다 —
	실제 게임 로직은 Services/ 아래 모듈에 둔다.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Logger = require(Shared.Logger)
local ModuleLoader = require(Shared.ModuleLoader)

local log = Logger.new("ServerBootstrap")

log:info("%s 서버 시작 (Studio=%s)", Config.GameName, tostring(Config.IsStudio))

local startedAt = os.clock()
ModuleLoader.load(script:WaitForChild("Services"), "Services")

log:info("부팅 완료 (%.1fms)", (os.clock() - startedAt) * 1000)
