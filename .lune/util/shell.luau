--!strict
--[[
	Lune 태스크 스크립트가 공유하는 프로세스 실행 헬퍼.
]]

local process = require("@lune/process")
local stdio = require("@lune/stdio")

local shell = {}

--[[
	외부 명령을 실행하고 출력을 그대로 흘려보낸다.
	실패하면 즉시 같은 코드로 종료한다 — 체크 파이프라인은 첫 실패에서 멈춰야 한다.
]]
function shell.run(program: string, args: { string })
	stdio.write(
		`{stdio.color("blue")}▸ {program} {table.concat(args, " ")}{stdio.color("reset")}\n`
	)

	local result = process.exec(program, args, {
		stdio = "forward",
	})

	if not result.ok then
		stdio.ewrite(
			`{stdio.color("red")}✗ 실패: {program} (exit {result.code}){stdio.color("reset")}\n`
		)
		process.exit(result.code)
	end
end

--[[
	실패해도 계속 진행하는 실행. 성공 여부를 반환한다.
]]
function shell.tryRun(program: string, args: { string }): boolean
	local result = process.exec(program, args, {
		stdio = "forward",
	})
	return result.ok
end

function shell.ok(message: string)
	stdio.write(`{stdio.color("green")}✓ {message}{stdio.color("reset")}\n`)
end

function shell.info(message: string)
	stdio.write(`{stdio.color("cyan")}› {message}{stdio.color("reset")}\n`)
end

return shell
