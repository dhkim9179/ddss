# ddss

Luau + Rojo 기반 Roblox 게임 프로젝트.

## 요구 사항

- [Roblox Studio](https://create.roblox.com/)
- [Rokit](https://github.com/rojo-rbx/rokit) — 나머지 툴(Rojo, Wally, StyLua, selene, luau-lsp, Lune)은 Rokit이 설치한다

Rokit 설치 (Windows PowerShell):

```powershell
# https://github.com/rojo-rbx/rokit/releases 에서 최신 zip을 받아 압축 해제 후
.\rokit.exe self-install
```

macOS / Linux:

```bash
curl -fsSL https://github.com/rojo-rbx/rokit/releases/latest/download/rokit-<version>-<platform>.zip -o rokit.zip
unzip rokit.zip && ./rokit self-install
```

설치 후 새 터미널을 열어 `~/.rokit/bin`이 PATH에 잡혔는지 확인한다.

## 시작하기

```bash
# 1. 툴체인·패키지 설치 및 타입 정의 다운로드 (최초 1회)
rokit install
lune run setup

# 2. Studio 동기화 서버 시작
lune run serve
```

Studio를 열고 **Plugins → Rojo → Connect**를 누르면 파일 변경이 실시간 반영된다.
Rojo Studio 플러그인이 없으면 `rojo plugin install`로 설치한다.

## 자주 쓰는 명령

```bash
lune run check          # 커밋 전 전체 검증 (포맷·린트·타입·빌드)
lune run fmt            # 포맷 적용
lune run build          # build/ddss.rbxl 생성
lune run serve -- prod  # 프로덕션 프로젝트로 동기화
```

## 테스트

TestEZ 테스트는 Studio에서 실행한다:

1. `lune run serve` → Studio에서 Connect
2. F5 (Run) → 출력 창에서 결과 확인

## 구조

```
src/shared/    ReplicatedStorage.Shared        공용 모듈
src/server/    ServerScriptService.Server      서버 로직 (Services/)
src/client/    StarterPlayerScripts.Client     클라이언트 로직 (Controllers/)
tests/         ServerScriptService.Tests       TestEZ 스펙 (dev 빌드 전용)
```

자세한 개발 규칙은 [CLAUDE.md](CLAUDE.md)를 참고한다.
