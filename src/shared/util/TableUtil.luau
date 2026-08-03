--!strict
--[[
	불변 테이블 유틸리티.

	모든 함수는 입력을 변경하지 않고 새 테이블을 반환한다.
	상태를 제자리에서 수정하면 추적하기 어려운 버그가 생기므로,
	상태 갱신은 항상 이 유틸을 거치도록 한다.
]]

local TableUtil = {}

--[[
	얕은 복사본을 만든다.
]]
function TableUtil.copy<K, V>(source: { [K]: V }): { [K]: V }
	return table.clone(source)
end

--[[
	깊은 복사본을 만든다. 순환 참조는 지원하지 않는다.
]]
function TableUtil.deepCopy<T>(source: T & {}): T
	local result: any = {}
	for key, value in (source :: any) :: { [any]: any } do
		if type(value) == "table" then
			result[key] = TableUtil.deepCopy(value)
		else
			result[key] = value
		end
	end
	return result
end

--[[
	source 위에 patch를 얹은 새 테이블을 반환한다. 원본은 그대로 둔다.
	patch의 값이 nil이어도 키는 제거되지 않는다 (Lua 테이블에 nil을 담을 수 없으므로).
	키를 제거하려면 TableUtil.without을 쓴다.
]]
function TableUtil.merge<K, V>(source: { [K]: V }, patch: { [K]: V }): { [K]: V }
	local result = TableUtil.copy(source)
	for key, value in patch do
		result[key] = value
	end
	return result
end

--[[
	지정한 키들을 제외한 새 테이블을 반환한다.
]]
function TableUtil.without<K, V>(source: { [K]: V }, keys: { K }): { [K]: V }
	local excluded: { [K]: boolean } = {}
	for _, key in keys do
		excluded[key] = true
	end

	local result: { [K]: V } = {}
	for key, value in source do
		if not excluded[key] then
			result[key] = value
		end
	end
	return result
end

--[[
	배열의 각 원소에 transform을 적용한 새 배열을 반환한다.
]]
function TableUtil.map<T, U>(array: { T }, transform: (value: T, index: number) -> U): { U }
	local result: { U } = table.create(#array)
	for index, value in array do
		result[index] = transform(value, index)
	end
	return result
end

--[[
	predicate가 true를 반환하는 원소만 담은 새 배열을 반환한다.
]]
function TableUtil.filter<T>(array: { T }, predicate: (value: T, index: number) -> boolean): { T }
	local result: { T } = {}
	for index, value in array do
		if predicate(value, index) then
			table.insert(result, value)
		end
	end
	return result
end

--[[
	배열을 하나의 값으로 접는다.
]]
function TableUtil.reduce<T, A>(
	array: { T },
	reducer: (accumulator: A, value: T, index: number) -> A,
	initial: A
): A
	local accumulator = initial
	for index, value in array do
		accumulator = reducer(accumulator, value, index)
	end
	return accumulator
end

--[[
	배열에서 값의 인덱스를 찾는다. 없으면 nil.
]]
function TableUtil.indexOf<T>(array: { T }, target: T): number?
	for index, value in array do
		if value == target then
			return index
		end
	end
	return nil
end

--[[
	중첩된 테이블까지 모두 freeze 한다. 원본을 freeze 하므로,
	freeze 하면 안 되는 테이블에는 deepCopy를 먼저 적용할 것.
]]
function TableUtil.deepFreeze<T>(target: T & {}): T
	for _, value in (target :: any) :: { [any]: any } do
		if type(value) == "table" and not table.isfrozen(value) then
			TableUtil.deepFreeze(value)
		end
	end

	if not table.isfrozen(target :: any) then
		table.freeze(target :: any)
	end

	return target
end

--[[
	두 테이블이 같은 내용인지 깊게 비교한다.
]]
function TableUtil.deepEquals(a: { [any]: any }, b: { [any]: any }): boolean
	if a == b then
		return true
	end

	for key, valueA in a do
		local valueB = b[key]
		if type(valueA) == "table" and type(valueB) == "table" then
			if not TableUtil.deepEquals(valueA, valueB) then
				return false
			end
		elseif valueA ~= valueB then
			return false
		end
	end

	for key in b do
		if a[key] == nil then
			return false
		end
	end

	return true
end

return TableUtil
