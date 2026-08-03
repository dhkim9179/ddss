--!strict
--[[
	커밋 전 전체 검증.

		lune run check

	포맷 검사 → 린트 → 타입 체크 → 빌드 검증 순서로 실행하고,
	첫 실패에서 멈춘다.
]]

local fs = require("@lune/fs")

local shell = require("./util/shell")

local SOURCES = { "src", "tests", ".lune" }

-- sourcemap은 타입 체크의 입력이므로 항상 최신 상태로 다시 만든다.
shell.info("sourcemap 갱신")
shell.run("rojo", { "sourcemap", "dev.project.json", "--output", "sourcemap.json" })

shell.info("포맷 검사 (stylua)")
local formatArgs = { "--check" }
for _, source in SOURCES do
	table.insert(formatArgs, source)
end
shell.run("stylua", formatArgs)

shell.info("린트 (selene)")
local lintArgs = {}
for _, source in SOURCES do
	table.insert(lintArgs, source)
end
shell.run("selene", lintArgs)

shell.info("타입 체크 (luau-lsp)")
if not fs.isFile("globalTypes.d.luau") then
	error("globalTypes.d.luau가 없습니다. `lune run setup`을 먼저 실행하세요.")
end

shell.run("luau-lsp", {
	"analyze",
	"--sourcemap=sourcemap.json",
	"--definitions=globalTypes.d.luau",
	"--definitions=types/testez.d.luau",
	"--base-luaurc=.luaurc",
	"--ignore=**/Packages/**",
	"--ignore=**/ServerPackages/**",
	"--ignore=**/DevPackages/**",
	"src",
	"tests",
})

shell.info("빌드 검증 (rojo)")
if not fs.isDir("build") then
	fs.writeDir("build")
end
shell.run("rojo", { "build", "default.project.json", "--output", "build/check.rbxl" })

shell.ok("모든 검사 통과")
