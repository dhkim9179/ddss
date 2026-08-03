--!strict
--[[
	컨트롤러 작성 패턴 예시.

	실제 기능을 만들 때 이 파일을 복사해서 시작하고, 다 만든 뒤에는 지운다.

	규칙:
	  - 서버 응답을 신뢰하되, 화면에 그리기 전에 nil 체크는 한다.
	  - 연결(Connection)은 컨트롤러가 살아있는 동안 유지되므로, 수명이 짧은
	    연결은 반드시 Disconnect 한다.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Logger = require(Shared.Logger)
local Net = require(Shared.Net)

local log = Logger.new("ExampleController")

local ExampleController = {
	Name = "ExampleController",
}

function ExampleController.Start(_self: typeof(ExampleController))
	local pingRemote = Net.event("ExamplePing")

	pingRemote.OnClientEvent:Connect(function(response: unknown)
		if type(response) ~= "string" then
			log:warn("예상치 못한 응답 타입: %s", typeof(response))
			return
		end

		log:debug("서버 응답: %s", response)
	end)

	pingRemote:FireServer("hello")
end

return ExampleController
