--!strict
--[[
	Studio 동기화 서버 시작.

		lune run serve          → dev.project.json (테스트 포함, 기본값)
		lune run serve -- prod  → default.project.json

	Studio에서 Rojo 플러그인을 열고 Connect를 누르면 파일 변경이 실시간 반영된다.
]]

local process = require("@lune/process")

local shell = require("./util/shell")

local isProd = process.args[1] == "prod"
local projectFile = if isProd then "default.project.json" else "dev.project.json"

shell.info(`Rojo 서버 시작: {projectFile} (Studio에서 Connect)`)
shell.run("rojo", { "serve", projectFile })
