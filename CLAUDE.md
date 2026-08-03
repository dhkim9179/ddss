# ddss — Roblox 게임 프로젝트

Luau + Rojo 기반 Roblox 게임. 코드는 파일시스템에서 편집하고 Rojo가 Studio로 동기화한다.
**Studio에서 직접 스크립트를 편집하지 않는다** — 저장소가 유일한 원본(source of truth)이다.

## 명령어

모든 태스크는 Lune 스크립트로 실행한다. 툴은 Rokit이 관리하므로 별도 전역 설치가 필요 없다.

| 명령 | 하는 일 |
|------|---------|
| `lune run setup` | 툴체인 + 패키지 설치, 타입 정의 다운로드, sourcemap 생성 (클론 직후 1회) |
| `lune run serve` | Rojo 동기화 서버 시작 (dev — 테스트 포함). Studio에서 Connect |
| `lune run serve -- prod` | 프로덕션 프로젝트로 동기화 (테스트 제외) |
| `lune run check` | **커밋 전 필수.** 포맷 → 린트 → 타입 체크 → 빌드 검증 |
| `lune run fmt` | StyLua 포맷 적용 |
| `lune run build` | `build/ddss.rbxl` 생성 (프로덕션) |
| `lune run build -- dev` | `build/ddss-dev.rbxl` 생성 (테스트 포함) |

`lune`이 PATH에 없으면 `~/.rokit/bin`을 PATH에 추가한다.

## 테스트 실행

TestEZ는 Roblox 런타임이 필요해서 CLI로 돌릴 수 없다. Studio에서 실행한다:

1. `lune run serve` (dev 프로젝트)
2. Studio에서 Rojo 플러그인 → Connect
3. F5 (Run) — 출력 창에 TestEZ 결과가 찍힌다

테스트 러너는 `RunService:IsStudio()` 가드가 있어 라이브 서버에서는 실행되지 않는다.
`default.project.json`(프로덕션)에는 `tests/`가 아예 포함되지 않는다.

## 구조

```
src/
├─ shared/          → ReplicatedStorage.Shared (클라이언트·서버 공용)
│  ├─ Config        전역 설정 상수. frozen
│  ├─ Logger        레벨 기반 로거. print/warn 직접 호출 금지
│  ├─ Net           리모트 생성·조회 래퍼
│  ├─ ModuleLoader  Init/Start 2단계 라이프사이클 로더
│  └─ util/         순수 함수 유틸 (테스트하기 가장 쉬운 계층)
├─ server/          → ServerScriptService.Server
│  ├─ init.server   부트스트랩만. 로직 없음
│  └─ Services/     서버 로직. 파일 하나당 서비스 하나
└─ client/          → StarterPlayer.StarterPlayerScripts.Client
   ├─ init.client   부트스트랩만
   └─ Controllers/  클라이언트 로직

tests/              → dev 빌드에서만 ServerScriptService.Tests
types/              → luau-lsp 전용 .d.luau 정의
.lune/              → 태스크 스크립트
```

## 서비스/컨트롤러 작성 규칙

모듈은 아래 형태를 반환한다. `Services/`와 `Controllers/` 아래 파일은 자동으로 로드된다.

```lua
local MyService = { Name = "MyService" }

function MyService.Init(self)  -- 상태 준비만. yield 금지, 다른 서비스 호출 금지
end

function MyService.Start(self) -- 이벤트 연결, 루프. 별도 스레드에서 실행됨
end

return MyService
```

`Init`은 전부 순차 실행된 뒤 `Start`가 시작된다. 이 순서 덕분에 서비스 간 초기화 순서에
의존할 필요가 없다. 한 모듈이 실패해도 나머지는 계속 로드된다.

`ExampleService.luau` / `ExampleController.luau`는 패턴 참고용이다. 실제 기능을 만든 뒤 지운다.

## 코드 규칙

- **모든 파일은 `--!strict`.** 테스트만 `--!nonstrict` 허용.
- **불변성**: 상태를 제자리에서 수정하지 않는다. `TableUtil.merge` / `copy` / `without`을 쓴다.
- **파일 크기**: 200–400줄 권장, 800줄 초과 금지. 넘으면 모듈을 쪼갠다.
- **함수 크기**: 50줄 이하.
- **중첩**: 4단계 초과 금지. 이른 반환(`continue`, early `return`)을 쓴다.
- **로깅**: `Logger.new("Scope")`로 만든 로거만 사용. `print`/`warn` 직접 호출 금지.
- **매직 넘버 금지**: 상수는 `Config` 또는 모듈 상단의 `UPPER_SNAKE_CASE`에.
- **에러를 삼키지 않는다**: `pcall` 결과를 무시하지 말고 반드시 로깅한다.

### 네이밍

| 대상 | 규칙 |
|------|------|
| 모듈/서비스/컨트롤러 | `PascalCase` |
| 변수/함수 | `camelCase` |
| 상수 | `UPPER_SNAKE_CASE` |
| private 필드 | `_leadingUnderscore` |
| 불리언 | `is` / `has` / `should` / `can` 접두 |

## Roblox 특유의 필수 주의사항

### 1. 클라이언트 입력은 전부 검증한다

익스플로잇 클라이언트는 리모트에 임의의 값을 보낼 수 있다. `OnServerEvent` 핸들러는
**항상** 타입·범위·권한을 검사한다.

```lua
remote.OnServerEvent:Connect(function(player: Player, amount: unknown)
	if type(amount) ~= "number" or amount ~= amount or amount < 0 or amount > MAX_AMOUNT then
		return -- NaN, 음수, 초과값 모두 차단
	end
end)
```

서버가 보유한 상태(잔액, 쿨다운, 소유권)는 절대 클라이언트 값을 신뢰해 계산하지 않는다.

### 2. 메모리 누수를 만들지 않는다

- `PlayerRemoving`에서 플레이어를 키로 쓰는 테이블 엔트리를 반드시 `nil`로 지운다.
- 수명이 짧은 `Connection`은 `Disconnect()` 한다.
- 삭제할 인스턴스는 `Destroy()`로 지운다 (`:Remove()` 아님).

### 3. 리모트 사용

- `Net.event` (RemoteEvent)를 기본으로 쓴다.
- `Net.func` (RemoteFunction)은 상대가 yield/에러를 내면 호출자가 영구히 멈출 수 있어 피한다.
- 위치 동기화처럼 유실돼도 되는 고빈도 데이터는 `Net.unreliableEvent`.
- 매 프레임 리모트를 쏘지 않는다. 배치하거나 스로틀한다.

### 4. 성능

- `RunService.Heartbeat`/`RenderStepped` 안에서 인스턴스 생성·`FindFirstChild` 반복 금지.
  참조는 미리 캐시한다.
- 대량 인스턴스 조작은 `task.wait()`로 프레임을 나눠 처리한다.
- `wait()` 대신 `task.wait()`, `spawn()` 대신 `task.spawn()`, `delay()` 대신 `task.delay()`.

### 5. 데이터 저장

DataStore를 쓰게 되면 직접 호출하지 말고 세션 락과 재시도를 처리하는 라이브러리를
`wally.toml`의 `[server-dependencies]`에 추가한다 (예: ProfileStore). 직접 구현하면
데이터 유실이 거의 확실하다.

## 의존성 추가

```bash
# wally.toml의 해당 섹션에 추가한 뒤
wally install
```

- `[dependencies]` → `ReplicatedStorage.Packages` (클라이언트에 복제됨)
- `[server-dependencies]` → `ServerStorage.ServerPackages` (서버 전용)
- `[dev-dependencies]` → dev 빌드에만 포함

새 유틸을 직접 짜기 전에 Wally 레지스트리를 먼저 확인한다.

## 커밋 전 체크리스트

- [ ] `lune run check` 통과
- [ ] 새 로직에 테스트 추가 (`tests/` 아래 `*.spec.luau`)
- [ ] 클라이언트에서 오는 값에 검증 추가
- [ ] `PlayerRemoving` 정리 로직 확인
- [ ] 하드코딩된 값 없음
- [ ] `print`/`warn` 직접 호출 없음

## 커밋 메시지

```
<type>: <설명>
```

type: `feat`, `fix`, `refactor`, `docs`, `test`, `chore`, `perf`, `ci`

## 생성물 (커밋하지 않음)

`sourcemap.json`, `globalTypes.d.luau`, `roblox.yml`, `Packages/`, `DevPackages/`,
`ServerPackages/`, `build/` — 전부 `lune run setup`으로 재생성된다.
`wally.lock`과 `rokit.toml`은 커밋한다.
