--!strict
--[[
	클라이언트 진입점.

	StarterPlayer.StarterPlayerScripts.Client 로 매핑된다.
	실제 로직은 Controllers/ 아래 모듈에 둔다.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Logger = require(Shared.Logger)
local ModuleLoader = require(Shared.ModuleLoader)

local log = Logger.new("ClientBootstrap")

log:info("%s 클라이언트 시작", Config.GameName)

local startedAt = os.clock()
ModuleLoader.load(script:WaitForChild("Controllers"), "Controllers")

log:info("부팅 완료 (%.1fms)", (os.clock() - startedAt) * 1000)
