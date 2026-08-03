--!strict
--[[
	테스트 러너. dev.project.json 으로 동기화했을 때만 place에 포함된다.

	실행 방법:
		rojo serve dev.project.json  → Studio에서 연결 → F5 (Run)
		출력 창에 TestEZ 결과가 찍힌다.

	프로덕션 빌드(default.project.json)에는 이 폴더가 포함되지 않는다.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

-- 안전장치: 라이브 서버에서는 절대 실행하지 않는다.
if not RunService:IsStudio() then
	return
end

local devPackages = ReplicatedStorage:FindFirstChild("DevPackages")
if not devPackages then
	warn("[TestRunner] DevPackages가 없습니다. `wally install`을 먼저 실행하세요.")
	return
end

local testEZModule = devPackages:FindFirstChild("TestEZ")
if not testEZModule then
	warn("[TestRunner] TestEZ가 설치되지 않았습니다. `wally install`을 실행하세요.")
	return
end

local TestEZ = require(testEZModule :: ModuleScript) :: any

print("[TestRunner] 테스트 시작...")

local results = TestEZ.TestBootstrap:run({ script }, TestEZ.Reporters.TextReporter)

if results.failureCount > 0 then
	warn(`[TestRunner] 실패 {results.failureCount}건`)
else
	print(`[TestRunner] 전체 통과 ({results.successCount}건)`)
end
