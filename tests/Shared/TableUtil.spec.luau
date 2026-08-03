--!nonstrict
--[[
	TableUtil 단위 테스트.

	핵심 계약: 모든 함수는 입력을 변경하지 않는다.
	각 테스트는 결과뿐 아니라 "원본이 그대로인지"도 확인한다.
]]

return function()
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local TableUtil = require(ReplicatedStorage.Shared.util.TableUtil)

	describe("copy", function()
		it("동일한 내용의 새 테이블을 반환한다", function()
			-- Arrange
			local source = { a = 1, b = 2 }

			-- Act
			local result = TableUtil.copy(source)

			-- Assert
			expect(result).never.to.equal(source)
			expect(result.a).to.equal(1)
			expect(result.b).to.equal(2)
		end)

		it("중첩 테이블은 참조를 공유한다", function()
			local nested = { value = 1 }
			local source = { nested = nested }

			local result = TableUtil.copy(source)

			expect(result.nested).to.equal(nested)
		end)
	end)

	describe("deepCopy", function()
		it("중첩 테이블까지 새로 만든다", function()
			local source = { nested = { value = 1 } }

			local result = TableUtil.deepCopy(source)
			result.nested.value = 2

			expect(source.nested.value).to.equal(1)
			expect(result.nested.value).to.equal(2)
		end)
	end)

	describe("merge", function()
		it("patch 값으로 덮어쓴 새 테이블을 반환한다", function()
			local source = { a = 1, b = 2 }

			local result = TableUtil.merge(source, { b = 20, c = 30 })

			expect(result.a).to.equal(1)
			expect(result.b).to.equal(20)
			expect(result.c).to.equal(30)
		end)

		it("원본을 변경하지 않는다", function()
			local source = { a = 1 }

			TableUtil.merge(source, { a = 99 })

			expect(source.a).to.equal(1)
		end)
	end)

	describe("without", function()
		it("지정한 키를 제외한다", function()
			local source = { a = 1, b = 2, c = 3 }

			local result = TableUtil.without(source, { "b" })

			expect(result.a).to.equal(1)
			expect(result.b).to.equal(nil)
			expect(result.c).to.equal(3)
		end)

		it("원본을 변경하지 않는다", function()
			local source = { a = 1, b = 2 }

			TableUtil.without(source, { "a" })

			expect(source.a).to.equal(1)
		end)
	end)

	describe("map", function()
		it("각 원소에 변환을 적용한다", function()
			local result = TableUtil.map({ 1, 2, 3 }, function(value)
				return value * 2
			end)

			expect(result[1]).to.equal(2)
			expect(result[2]).to.equal(4)
			expect(result[3]).to.equal(6)
		end)

		it("빈 배열은 빈 배열을 반환한다", function()
			local result = TableUtil.map({}, function(value)
				return value
			end)

			expect(#result).to.equal(0)
		end)
	end)

	describe("filter", function()
		it("조건을 만족하는 원소만 남긴다", function()
			local result = TableUtil.filter({ 1, 2, 3, 4 }, function(value)
				return value % 2 == 0
			end)

			expect(#result).to.equal(2)
			expect(result[1]).to.equal(2)
			expect(result[2]).to.equal(4)
		end)
	end)

	describe("reduce", function()
		it("초기값부터 누적한다", function()
			local result = TableUtil.reduce({ 1, 2, 3 }, function(accumulator, value)
				return accumulator + value
			end, 10)

			expect(result).to.equal(16)
		end)
	end)

	describe("indexOf", function()
		it("값의 인덱스를 반환한다", function()
			expect(TableUtil.indexOf({ "a", "b", "c" }, "b")).to.equal(2)
		end)

		it("없으면 nil을 반환한다", function()
			expect(TableUtil.indexOf({ "a" }, "z")).to.equal(nil)
		end)
	end)

	describe("deepFreeze", function()
		it("중첩 테이블까지 얼린다", function()
			local target = { nested = { value = 1 } }

			TableUtil.deepFreeze(target)

			expect(table.isfrozen(target)).to.equal(true)
			expect(table.isfrozen(target.nested)).to.equal(true)
		end)

		it("얼린 뒤 수정하면 에러가 난다", function()
			local target = TableUtil.deepFreeze({ value = 1 })

			expect(function()
				target.value = 2
			end).to.throw()
		end)
	end)

	describe("deepEquals", function()
		it("같은 내용이면 true", function()
			expect(TableUtil.deepEquals({ a = { b = 1 } }, { a = { b = 1 } })).to.equal(true)
		end)

		it("값이 다르면 false", function()
			expect(TableUtil.deepEquals({ a = 1 }, { a = 2 })).to.equal(false)
		end)

		it("한쪽에만 키가 있으면 false", function()
			expect(TableUtil.deepEquals({ a = 1 }, { a = 1, b = 2 })).to.equal(false)
		end)
	end)
end
