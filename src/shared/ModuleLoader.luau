--!strict
--[[
	서비스(서버)와 컨트롤러(클라이언트)를 로드하는 공용 로더.

	각 모듈은 아래 형태의 테이블을 반환한다:
		return {
			Name = "ExampleService",       -- 선택. 없으면 ModuleScript 이름을 쓴다
			Init = function(self) end,     -- 선택. 모든 모듈이 require된 뒤 순차 실행
			Start = function(self) end,    -- 선택. 모든 Init이 끝난 뒤 각각 별도 스레드로 실행
		}

	두 단계로 나누는 이유: Init 단계에서는 서로를 참조할 수 있게 등록만 하고,
	Start 단계에서 실제 동작(이벤트 연결, 루프)을 시작해 초기화 순서 의존을 없앤다.
]]

local Logger = require(script.Parent.Logger)

export type LoadableModule = {
	Name: string?,
	Init: ((self: any) -> ())?,
	Start: ((self: any) -> ())?,
	[any]: any,
}

local ModuleLoader = {}

--[[
	라이프사이클 훅을 호출하고, 실패해도 호출자를 죽이지 않는다.
	스택 트레이스를 함께 남겨서 어느 모듈에서 터졌는지 추적 가능하게 한다.
]]
-- callback의 반환 타입을 `...any`로 둬야 xpcall이 (boolean, 에러) 두 값을 반환하는
-- 것으로 추론된다. `-> ()`로 선언하면 두 번째 반환값이 타입상 존재하지 않게 된다.
local function safeCall(
	label: string,
	callback: (self: any) -> ...any,
	context: any,
	log: Logger.Logger
)
	local ok, err = xpcall(callback, function(message: any): string
		return `{tostring(message)}\n{debug.traceback("", 2)}`
	end, context)

	if not ok then
		log:error("%s 실패: %s", label, err)
	end
end

local function requireModule(
	moduleScript: ModuleScript,
	log: Logger.Logger
): (string?, LoadableModule?)
	local ok, result = pcall(require, moduleScript)

	if not ok then
		log:error("모듈 require 실패 '%s': %s", moduleScript:GetFullName(), tostring(result))
		return nil, nil
	end

	if type(result) ~= "table" then
		log:error(
			"모듈 '%s'이(가) 테이블이 아닌 %s을(를) 반환했습니다",
			moduleScript:GetFullName(),
			typeof(result)
		)
		return nil, nil
	end

	local loadable = result :: LoadableModule
	return loadable.Name or moduleScript.Name, loadable
end

--[[
	container 하위의 모든 ModuleScript를 재귀적으로 로드하고 Init/Start를 실행한다.
	이름으로 조회 가능한 테이블을 반환한다.

	한 모듈이 실패해도 나머지는 계속 로드된다 — 부팅 전체가 한 모듈 때문에 죽지 않게.
]]
function ModuleLoader.load(container: Instance, label: string): { [string]: LoadableModule }
	local log = Logger.new(`ModuleLoader:{label}`)
	local loaded: { [string]: LoadableModule } = {}

	for _, descendant in container:GetDescendants() do
		if not descendant:IsA("ModuleScript") then
			continue
		end

		local name, module = requireModule(descendant, log)
		if not name or not module then
			continue
		end

		if loaded[name] then
			log:error(
				"이름이 중복된 모듈입니다: '%s' (%s)",
				name,
				descendant:GetFullName()
			)
			continue
		end

		loaded[name] = module
	end

	-- 1단계: Init — 순차 실행. 여기서 yield하면 부팅이 지연되므로 피할 것.
	for name, module in loaded do
		local init = module.Init
		if init then
			safeCall(`{name}:Init()`, init, module, log)
		end
	end

	-- 2단계: Start — 각각 별도 스레드. 무한 루프나 yield가 있어도 서로를 막지 않는다.
	for name, module in loaded do
		local start = module.Start
		if start then
			task.spawn(safeCall, `{name}:Start()`, start, module, log)
		end
	end

	local count = 0
	for _ in loaded do
		count += 1
	end
	log:info("모듈 %d개 로드 완료", count)

	return loaded
end

return ModuleLoader
