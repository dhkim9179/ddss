--!strict
--[[
	배포용 place 파일 빌드.

		lune run build          → build/ddss.rbxl (프로덕션, 테스트 제외)
		lune run build -- dev   → build/ddss-dev.rbxl (테스트 포함)
]]

local fs = require("@lune/fs")
local process = require("@lune/process")

local shell = require("./util/shell")

if not fs.isDir("build") then
	fs.writeDir("build")
end

local isDev = process.args[1] == "dev"
local projectFile = if isDev then "dev.project.json" else "default.project.json"
local outputFile = if isDev then "build/ddss-dev.rbxl" else "build/ddss.rbxl"

shell.info(`빌드: {projectFile}`)
shell.run("rojo", { "build", projectFile, "--output", outputFile })
shell.ok(`{outputFile} 생성 완료`)
