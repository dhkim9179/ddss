--!strict
--[[
	TestEZ 전역 함수의 타입 정의 (luau-lsp 전용).

	`luau-lsp analyze --definitions=types/testez.d.luau` 로 로드된다.
	selene 쪽 동일 목적 파일은 루트의 testez.yml 이다. 둘 다 수정해야 한다.
]]

declare function describe(phrase: string, callback: () -> ()): ()
declare function describeFOCUS(phrase: string, callback: () -> ()): ()
declare function describeSKIP(phrase: string, callback: () -> ()): ()

declare function it(phrase: string, callback: () -> ()): ()
declare function itFOCUS(phrase: string, callback: () -> ()): ()
declare function itSKIP(phrase: string, callback: () -> ()): ()
declare function itFIXME(phrase: string, callback: () -> ()): ()

declare function beforeAll(callback: () -> ()): ()
declare function beforeEach(callback: () -> ()): ()
declare function afterAll(callback: () -> ()): ()
declare function afterEach(callback: () -> ()): ()

declare function FOCUS(): ()
declare function SKIP(): ()
declare function FIXME(optionalMessage: string?): ()

-- expect(...)의 반환값은 to/never/be 체이닝을 무한히 허용하므로 any로 둔다.
-- 여기에 정확한 타입을 붙이려 하면 TestEZ의 동적 매처 구조와 계속 어긋난다.
declare function expect(value: any): any
