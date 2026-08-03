--!strict
--[[
	포맷 적용.

		lune run fmt
]]

local shell = require("./util/shell")

shell.run("stylua", { "src", "tests", ".lune" })
shell.ok("포맷 완료")
