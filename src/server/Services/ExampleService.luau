--!strict
--[[
	서비스 작성 패턴 예시.

	실제 기능을 만들 때 이 파일을 복사해서 시작하고, 다 만든 뒤에는 지운다.

	규칙:
	  - Init에서는 상태만 준비한다. 다른 서비스를 호출하거나 yield하지 않는다.
	  - Start에서 이벤트를 연결하고 루프를 돌린다.
	  - 클라이언트에서 온 인자는 전부 검증한다.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Logger = require(Shared.Logger)
local Net = require(Shared.Net)

local log = Logger.new("ExampleService")

local ExampleService = {
	Name = "ExampleService",

	-- 플레이어별 상태. 나갈 때 반드시 정리한다.
	_playerJoinTimes = {} :: { [Player]: number },
}

function ExampleService.Init(_self: typeof(ExampleService))
	-- 리모트는 클라이언트가 기다리기 전에 만들어져야 하므로 Init에서 생성한다.
	Net.event("ExamplePing")
end

function ExampleService.Start(self: typeof(ExampleService))
	local pingRemote = Net.event("ExamplePing")

	pingRemote.OnServerEvent:Connect(function(player: Player, payload: unknown)
		-- 클라이언트 입력 검증: 타입과 길이를 모두 확인한다.
		if type(payload) ~= "string" or #payload > 128 then
			log:warn("%s에게서 잘못된 payload를 받았습니다", player.Name)
			return
		end

		log:debug("%s ping: %s", player.Name, payload)
		pingRemote:FireClient(player, "pong")
	end)

	local function onPlayerAdded(player: Player)
		self._playerJoinTimes[player] = os.time()
		log:info("%s 입장", player.Name)
	end

	for _, player in Players:GetPlayers() do
		onPlayerAdded(player)
	end
	Players.PlayerAdded:Connect(onPlayerAdded)

	Players.PlayerRemoving:Connect(function(player: Player)
		local joinedAt = self._playerJoinTimes[player]
		if joinedAt then
			log:info("%s 퇴장 (플레이 시간 %d초)", player.Name, os.time() - joinedAt)
		end

		-- 메모리 누수 방지 — 플레이어 참조를 반드시 해제한다.
		self._playerJoinTimes[player] = nil
	end)
end

return ExampleService
