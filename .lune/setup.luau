--!strict
--[[
	최초 1회 또는 클론 직후 실행하는 셋업.

		lune run setup

	하는 일:
	  1. rokit 툴체인 설치
	  2. wally 패키지 설치
	  3. selene용 Roblox 표준 라이브러리 생성
	  4. luau-lsp용 Roblox 타입 정의 다운로드
	  5. sourcemap 생성
]]

local fs = require("@lune/fs")
local net = require("@lune/net")

local shell = require("./util/shell")

local GLOBAL_TYPES_URL =
	"https://raw.githubusercontent.com/JohnnyMorganz/luau-lsp/main/scripts/globalTypes.d.luau"

shell.info("툴체인 설치")
shell.run("rokit", { "install", "--no-trust-check" })

shell.info("Wally 패키지 설치")
shell.run("wally", { "install" })

shell.info("selene Roblox 표준 라이브러리 생성")
shell.run("selene", { "generate-roblox-std" })

shell.info("luau-lsp Roblox 타입 정의 다운로드")
local response = net.request({
	url = GLOBAL_TYPES_URL,
	method = "GET",
})

if not response.ok then
	error(`globalTypes.d.luau 다운로드 실패: HTTP {response.statusCode}`)
end
fs.writeFile("globalTypes.d.luau", response.body)

shell.info("sourcemap 생성")
shell.run("rojo", { "sourcemap", "dev.project.json", "--output", "sourcemap.json" })

shell.ok(
	"셋업 완료. `lune run check`로 검증하거나 `rojo serve dev.project.json`으로 시작하세요."
)
