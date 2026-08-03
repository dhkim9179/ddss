--!nonstrict
--[[
	Logger 단위 테스트.

	출력 자체는 print/warn이라 검증하기 어렵다. 대신 계약을 확인한다:
	잘못된 scope는 거부하고, 포맷 인자가 어긋나도 에러를 던지지 않는다.
]]

return function()
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local Logger = require(ReplicatedStorage.Shared.Logger)

	describe("new", function()
		it("scope 문자열로 로거를 만든다", function()
			local log = Logger.new("TestScope")

			expect(log).to.be.ok()
			expect(log.scope).to.equal("TestScope")
		end)

		it("빈 scope는 거부한다", function()
			expect(function()
				Logger.new("")
			end).to.throw()
		end)

		it("문자열이 아닌 scope는 거부한다", function()
			expect(function()
				-- 런타임 방어를 검증하는 테스트라 의도적으로 타입을 어긴다.
				Logger.new(123 :: any)
			end).to.throw()
		end)
	end)

	describe("포맷", function()
		it("포맷 인자가 어긋나도 에러를 던지지 않는다", function()
			local log = Logger.new("TestScope")

			expect(function()
				-- %d에 문자열을 넘기는 잘못된 호출.
				log:error("값: %d", "문자열")
			end).never.to.throw()
		end)

		it("인자 없이 호출해도 동작한다", function()
			local log = Logger.new("TestScope")

			expect(function()
				log:error("단순 메시지")
			end).never.to.throw()
		end)
	end)
end
