# Supabase CLI 원클릭 키트 (One-Click Kit)

**한국어** | [English](README.en.md)

Windows에서 **Supabase CLI**를 **설치, 실행, 사용, 제거**하는 일을 더블클릭과 버튼으로 할 수 있게 만든 도우미입니다.
명령어를 몰라도 시작할 수 있습니다.

![처음 실행했을 때의 화면. 위에 설치, 로그인, 프로젝트, Docker 상태가 보이고 가운데에 파란 설치하기 버튼이 있다.](docs/images/01-home-first.png)

> 이 키트는 **비공식 도우미**입니다. Supabase, Inc.와 제휴, 후원, 보증 관계가 없습니다.
> 화면 사진은 예시 값(가짜 데이터)으로 찍었습니다. 창의 글자는 한국어입니다.

## 목차

**처음 쓰는 분**

1. [프로젝트 소개](#1-프로젝트-소개)
2. [주요 기능](#2-주요-기능)
3. [사전 준비물](#3-사전-준비물)
4. [필요 프로그램](#4-필요-프로그램)
5. [다운로드 방법](#5-다운로드-방법)
6. [설치 방법](#6-설치-방법)
7. [빠른 시작](#7-빠른-시작)
8. [실행 방법](#8-실행-방법)
9. [설정 방법](#9-설정-방법)
10. [사용 방법](#10-사용-방법)
11. [작동 방법](#11-작동-방법)
12. [명령어](#12-명령어)
13. [워크플로우](#13-워크플로우)
14. [아키텍처](#14-아키텍처)
15. [보안과 데이터 흐름](#15-보안과-데이터-흐름)
16. [문제와 오류 대처](#16-문제와-오류-대처)
17. [자주 묻는 질문](#17-자주-묻는-질문)

**개발자와 관리자**

18. [테스트, 빌드, 배포](#18-테스트-빌드-배포)
19. [파일과 문서 위치](#19-파일과-문서-위치)
20. [업데이트 내용 요약](#20-업데이트-내용-요약)
21. [법률, 저작권, 라이선스, 상업적 사용](#21-법률-저작권-라이선스-상업적-사용)

---

## 1. 프로젝트 소개

**Supabase(수파베이스)** 는 웹사이트나 앱에 필요한 데이터베이스, 로그인 기능, 파일 저장소를 인터넷에서 빌려주는 서비스입니다.
**Supabase CLI** 는 그 서비스를 내 컴퓨터에서 다루는 명령 프로그램입니다.
**이 키트** 는 CLI를 대신 설치해 주고, 명령어를 버튼과 번호로 바꿔 줍니다.

### 알아 두면 좋은 말

| 말 | 뜻 |
|---|---|
| CLI | 글자를 입력해서 쓰는 프로그램 |
| 창(대시보드) | 더블클릭하면 뜨는, 버튼이 있는 화면 |
| 검은 창 | 글자를 입력하는 Windows 명령 창 |
| 로컬 | 내 컴퓨터 안 |
| 온라인(원격) | 인터넷의 Supabase 서버 |
| 프로젝트 | Supabase에서 데이터베이스 하나를 담는 단위 |
| Docker Desktop | 로컬에서 Supabase를 돌릴 때 필요한 별도 프로그램 |
| Scoop | Windows용 프로그램 설치 도우미 |
| 마이그레이션 | 데이터베이스 구조를 바꾼 기록 파일 |
| Edge Functions(함수) | Supabase 서버에서 실행되는 작은 프로그램 |

## 2. 주요 기능

| 기능 | 설명 |
|---|---|
| 창에서 바로 하기 | 설치, 새 프로젝트, 온라인 연결, 로컬 켜기, 끄기, 상태 보기, 데이터 삭제, 제거 |
| 41개 메뉴 | 계정, 버전, 데이터베이스, 마이그레이션, 함수, 비밀값, 저장소, 타입 생성 등 |
| 다음 할 일 안내 | 설치, 로그인, 프로젝트 상태를 확인해 큰 파란 버튼 하나를 보여 줍니다 |
| Docker 자동 켜기 | [로컬 켜기]를 누르면 꺼진 Docker Desktop을 켜고 최대 3분 기다립니다 |
| 위험 작업 확인 | 창에서 **주의** 항목을 누르면 확인창이 뜹니다. 검은 창 메뉴는 [일부만 다시 묻습니다](#10-4-전체-기능-41개) |
| 문제 해결 화면 | 상태를 항목별로 점검하고, 다운로드 차단을 풉니다 |
| 안전한 제거 | 함께 지울 것(로컬 데이터, 로그인 정보, npx 캐시)을 직접 고릅니다 |
| 검은 창 대체 | Edge와 Chrome이 없거나 창을 못 띄우면 검은 창 메뉴가 대신 열립니다 |

![설치를 마치고 로그인과 프로젝트까지 준비된 화면. 큰 버튼이 로컬 켜기로 바뀌어 있다.](docs/images/03-home-ready.png)

## 3. 사전 준비물

### 컴퓨터

| 항목 | 내용 |
|---|---|
| 운영체제 | **Windows 10 또는 11** 전용. macOS와 Linux는 지원하지 않습니다 |
| PowerShell | Windows에 들어 있는 5.1 이상 |
| 인터넷 | 설치와 온라인 기능에 필요합니다 |
| 관리자 권한 | 키트의 설치와 제거에는 필요 없습니다. Docker Desktop(WSL)을 처음 설치할 때는 요구할 수 있습니다 |
| 직접 확인한 환경 | Windows 11 Home, Windows PowerShell 5.1, Supabase CLI 3.4.0. 다른 환경은 시험하지 않았습니다 |

### 로컬 기능(Docker)을 쓸 때만 필요한 하드웨어

아래는 [Docker Desktop 공식 설치 안내](https://docs.docker.com/desktop/setup/install/windows-install/)의 조건입니다(2026-12-25 확인).

| 항목 | 조건 |
|---|---|
| CPU | 64비트, SLAT 지원, BIOS에서 가상화 켜기 |
| 메모리 | 8GB 이상 |
| Windows 버전 | 공식 목록: Windows 10 Pro, Enterprise, Education 22H2(19045), Windows 11 Pro, Enterprise, Education 23H2(22631) 이상 |
| Home 판 | 공식 목록에는 없고, Home과 Education에서는 Linux 컨테이너만 된다는 안내가 있습니다. 설치 전에 공식 안내를 확인하세요 |
| WSL | 2.1.5 이상 (`wsl --version` 으로 확인) |

### 계정

| 항목 | 꼭 필요한가 | 비용 |
|---|---|---|
| Supabase 계정과 프로젝트 | **온라인 기능을 쓸 때만** 필요. 로컬만 쓰면 없어도 됩니다 | 무료 플랜 있음 |

무료 플랜의 대표 제한은 데이터베이스 500MB, 파일 저장 1GB, 업로드 파일 하나 50MB, 활성 프로젝트 2개, 1주일 동안 쓰지 않으면 일시 중지입니다.
조건은 바뀔 수 있으니 [공식 요금 페이지](https://supabase.com/pricing)를 확인하세요(2026-12-25 확인).

**가입하는 법**

1. [supabase.com](https://supabase.com)에 접속해 **Start your project** 를 누릅니다.
2. **New Project** 로 프로젝트를 만듭니다. 이때 정한 **데이터베이스 비밀번호**는 따로 적어 두세요.
3. **Project ID(Reference ID)** 는 프로젝트 설정의 General 화면에 있습니다. 영어 소문자 20글자입니다. 창에서 연결할 때는 목록에서 고르면 되므로 외울 필요가 없습니다.

## 4. 필요 프로그램

### 필수 (없으면 키트가 설치합니다)

| 프로그램 | 역할 | 설치 위치 | 공식 주소 |
|---|---|---|---|
| Scoop | 설치 도우미 | `%USERPROFILE%\scoop` | [scoop.sh](https://scoop.sh) |
| Git | Scoop이 목록을 받을 때 사용 | Scoop 폴더 안 | [git-scm.com](https://git-scm.com/downloads/win) |
| Supabase CLI | 핵심 도구 | Scoop 폴더 안 | [공식 안내](https://supabase.com/docs/guides/local-development/cli/getting-started) |

`%USERPROFILE%` 은 내 사용자 폴더(`C:\Users\내이름`)를 뜻합니다.

### 선택

| 프로그램 | 언제 필요한가 | 받는 곳 |
|---|---|---|
| Docker Desktop | 로컬에서 Supabase를 돌릴 때 (직접 설치) | [docker.com](https://www.docker.com/products/docker-desktop/) |
| Microsoft Edge 또는 Google Chrome | 창(대시보드)을 띄울 때. 없으면 검은 창으로 동작합니다 | Edge는 Windows에 기본 포함, [Chrome](https://www.google.com/chrome/) |
| Node.js 20 이상 | Scoop 설치가 안 되어 `npx supabase` 를 직접 쓸 때만 | [nodejs.org](https://nodejs.org/en/download) |

> 정상적인 설치에는 **Node.js가 필요 없습니다.**

## 5. 다운로드 방법

> 창(대시보드) 기능은 **v1.2.0부터** 들어 있습니다. 사용 파일만 간추린 `.7z` 는 [최신 릴리스](https://github.com/sodam-ai/Supabase-CLI_One-Click_Kit/releases/latest)에서 받을 수 있습니다(7-Zip 같은 압축 해제 프로그램이 필요할 수 있습니다).
> 처음이라면 Windows만으로 풀 수 있는 아래 **방법 1**이 쉽습니다.

**방법 1: 압축 파일(처음 쓰는 분께 권장)**

1. [저장소 페이지](https://github.com/sodam-ai/Supabase-CLI_One-Click_Kit)를 엽니다.
2. 초록색 **Code** 버튼을 누르고 **Download ZIP** 을 누릅니다. ([바로 받기](https://github.com/sodam-ai/Supabase-CLI_One-Click_Kit/archive/refs/heads/main.zip))
3. 받은 파일을 마우스 오른쪽 버튼으로 눌러 **압축 풀기** 를 합니다.
4. 풀린 폴더를 통째로 원하는 곳(예: 문서 폴더)에 둡니다.

**방법 2: Git (개발자)**

```bat
git clone https://github.com/sodam-ai/Supabase-CLI_One-Click_Kit.git
```

**폴더 주의**

- 파일 하나만 따로 꺼내지 마세요. `lib` 폴더가 함께 있어야 합니다.
- 압축을 풀지 않고 ZIP 안에서 실행하면 동작하지 않습니다.
- 폴더 이름에 `%`, `!` 기호를 넣지 마세요. 한글, 공백, 괄호는 괜찮습니다.
- 이 폴더가 **내 프로젝트 폴더**가 됩니다. [새 프로젝트]를 누르면 `supabase` 폴더가 여기에 생깁니다.

## 6. 설치 방법

| 단계 | 할 일 | 정상이면 | 안 되면 |
|:--:|---|---|---|
| 1 | 폴더에서 **`시작하기.bat`** 을 더블클릭 | "Supabase 시작하기" 창이 뜹니다 | 파란 경고가 뜨면 **추가 정보**, **실행** 순으로 누릅니다 |
| 2 | 파란 **[설치하기]** 버튼 누르기 | 설치할 것 3가지가 보입니다 | [16번](#16-문제와-오류-대처) 참고 |
| 3 | 내용을 읽고 **[설치 시작]** 누르기 | 진행 내용이 글로 올라옵니다 | 인터넷 연결 확인 |
| 4 | 기다리기 | "설치를 마쳤어요"와 "성공했어요." | 진행 내용의 마지막 부분을 확인합니다 |
| 5 | **[처음 화면]** 누르기 | 위쪽에 "설치 됨 (버전)" | 창을 닫고 다시 더블클릭 |

![설치 화면. Scoop, Git, Supabase CLI 세 가지와 설치 시작 버튼이 있다.](docs/images/02-install.png)

**[설치 시작]을 누르면 일어나는 일** (누르는 것이 동의입니다)

1. Scoop이 없으면, 내 계정의 PowerShell 실행 정책을 `RemoteSigned` 로 바꾸고 `get.scoop.sh` 에서 설치 프로그램을 내려받아 실행합니다.
2. Git이 없으면 `scoop install git` 을 실행합니다.
3. `scoop update` 후 Supabase 목록(`https://github.com/supabase/scoop-bucket.git`)을 추가합니다.
4. `scoop install supabase` 를 실행하고 `supabase --version` 으로 확인합니다.

관리자 권한으로 실행하면 경고가 나오고 버튼이 [그래도 설치]로 바뀝니다. 창을 닫고 그냥 더블클릭하는 편이 좋습니다.

**설치를 직접 확인하기** (개발자): 새 명령 창에서 `supabase --version` 을 입력해 버전 숫자가 나오면 정상입니다.

## 7. 빠른 시작

창의 **큰 파란 버튼**만 차례로 누르면 됩니다. 버튼 글자는 상태에 따라 바뀝니다.

| 순서 | 버튼 | 하는 일 |
|:--:|---|---|
| 1 | 설치하기 | 필요한 프로그램 설치 |
| 2 | 로그인 하기 | 검은 창에서 Enter 한 번, 브라우저에 나온 확인 코드를 붙여 넣기 |
| 3 | 새 프로젝트 만들기 | 이 폴더에 설정 파일 만들기 |
| 4 | 로컬 켜기 | Docker를 켜고 내 컴퓨터에서 Supabase 실행 (Docker Desktop 필요) |

**Docker 없이 온라인만 쓰려면:** 설치, 로그인 뒤에 **[온라인 연결]** 을 눌러 프로젝트를 고르면 됩니다.

## 8. 실행 방법

**파일 탐색기에서 키트 폴더를 열고 더블클릭합니다.** 명령을 입력할 필요가 없습니다.

| 파일 | 처음 열리는 화면 | 창을 못 띄울 때 |
|---|---|---|
| `시작하기.bat` (권장) | 처음 화면 | 한국어 번호 메뉴(0~9) |
| `INSTALL.bat` | 설치 화면 | 검은 창에서 설치 |
| `RUN.bat` | 전체 기능 화면 | 검은 창 41개 메뉴 |
| `UNINSTALL.bat` | 제거 화면 | 검은 창에서 제거 |

**검은 창을 바로 쓰고 싶을 때** (키트 폴더의 주소창에 `cmd` 를 입력하고 Enter를 누른 뒤)

```bat
시작하기.bat --classic
RUN.bat --classic
INSTALL.bat --classic
UNINSTALL.bat --classic
```

창을 닫으면 창을 돕던 프로그램도 함께 끝납니다. 작업이 진행 중이면 작업은 끝까지 이어집니다. 다만 다시 연 창에서는 그 진행 내용을 볼 수 없습니다. 다른 작업을 누르면 "진행 중인 작업이 있어요"라고 알려 줍니다. **[작업 중지]를 누르면 하던 작업이 중간에 끊기므로**, 급하지 않으면 잠시 기다린 뒤 다시 누르세요.

## 9. 설정 방법

대부분의 사용자는 바꿀 설정이 없습니다.

| 설정 | 어디서 | 내용 |
|---|---|---|
| 로컬 Supabase 설정 | `supabase\config.jsonc` (새 프로젝트를 만든 뒤) | 포트, 로그인 방식 등. 바꾼 뒤에는 로컬을 껐다가 켭니다 |
| 항상 검은 창 쓰기 | 환경 변수 `KIT_CLASSIC=1` | 창을 띄우지 않습니다 |
| CLI 사용 통계 끄기 | 명령 `supabase telemetry disable` 또는 환경 변수 `SUPABASE_TELEMETRY_DISABLED=1` | Supabase CLI는 기본으로 사용 통계를 보냅니다 |
| CLI 새 버전 알림 끄기 | 환경 변수 `SUPABASE_NO_UPDATE_NOTIFIER=1` | 알림 문구만 끕니다 |

**환경 변수**는 Windows 프로그램에 전달하는 설정 값입니다. 계속 적용하려면 검은 창에서 아래처럼 입력하고 **창을 새로 엽니다.**

```bat
setx SUPABASE_TELEMETRY_DISABLED 1
```

되돌리려면 Windows 검색에서 "계정의 환경 변수 편집"을 열어 그 항목을 삭제합니다.

예전 `supabase/config.toml` 에 `[inbucket]` 항목이 있으면 CLI 3.x에서 시작과 DB 명령이 실패합니다. 이름을 `[local_smtp]` 로 바꾸세요.
([3.x 변경 안내](https://supabase.com/docs/guides/local-development/cli/migrating-to-v3))

## 10. 사용 방법

### 10-1. 로그인

1. **[로그인 ⧉]** 을 누릅니다. ⧉ 표시는 검은 창이 열린다는 뜻입니다.
2. 검은 창에서 Enter를 누르면 브라우저가 열립니다.
3. 브라우저에 나온 확인 코드를 검은 창에 붙여 넣고 Enter를 누릅니다.
4. 정상이면 창으로 돌아왔을 때 "로그인 됨"이 보입니다.

### 10-2. 온라인 프로젝트 연결

1. **[온라인 연결]** 을 누릅니다.
2. 목록에서 프로젝트를 한 번 누릅니다.
3. 정상이면 "연결했어요"가 나옵니다. 비밀번호를 묻는 프로젝트라 실패하면 **[검은 창에서 연결하기 ⧉]** 를 누릅니다.

![내 프로젝트 목록 화면. 프로젝트 이름과 지역이 카드로 보인다(예시 값).](docs/images/05-link.png)

### 10-3. 내 컴퓨터에서 돌리기 (Docker 필요)

| 버튼 | 하는 일 | 데이터 |
|---|---|---|
| 새 프로젝트 | 이 폴더에 `supabase` 설정 만들기 | 기존 파일은 그대로 |
| 로컬 켜기 | 로컬 Supabase 시작. 처음에는 몇 분 걸립니다 | 유지 |
| 상태 보기 | 접속 주소와 키 확인 | 유지 |
| 로컬 끄기 | 종료 | **유지** |
| 데이터까지 삭제 | 종료하고 로컬 DB 비우기 | **삭제, 되돌릴 수 없음** |

켜지면 진행 내용에 **Studio**(로컬 관리 화면) 주소가 나옵니다. 기본값은 `http://localhost:54323` 입니다.

![상태 확인을 마친 화면. 성공 안내 아래에 진행 내용이 보인다(예시 출력).](docs/images/06-result.png)

### 10-4. 전체 기능 41개

**[41개 모두 보기]** 를 누릅니다. "이 창" 표시는 창에서 실행하고, ⧉ 표시는 검은 창이 그 번호로 열립니다.

![전체 기능 화면. 41개 항목이 분류별로 나열되고 위험한 항목에는 주의 표시가 있다.](docs/images/04-all-41.png)

**주의** 표시가 있는 항목은 창에서 누르면 확인창이 뜨고, **[진행]** 을 눌러야 실행됩니다. 누르기 전에 연결된 프로젝트가 맞는지 확인하세요.

> ⚠️ **검은 창 메뉴를 직접 쓸 때는 다릅니다.** 키트가 다시 묻는 것은 13번, 14번, 26번, 10번의 데이터 삭제, 그리고 41번에서 `delete`, `reset`, `unlink`, `destroy`, `push`, `deploy`, `unset` 이 들어간 명령뿐입니다.
> **12, 21, 24, 31, 32, 39번은 번호와 필요한 값을 입력하면 키트의 확인 없이 실행됩니다**(CLI가 스스로 물을 수는 있습니다).
> **35번(저장소에 올리기)은 창과 검은 창 어디서도 확인을 묻지 않습니다.**

![온라인에 반영을 눌렀을 때의 확인창. 온라인 데이터베이스 구조가 바뀐다는 안내와 취소, 진행 버튼이 있다.](docs/images/09-confirm.png)

### 10-5. 업데이트

| 대상 | 방법 |
|---|---|
| Supabase CLI | 전체 기능의 **4. 최신으로 업데이트** (`scoop update supabase`) |
| 이 키트 | 새 ZIP을 받아 새 폴더에 풀고, **예전 폴더의 `supabase` 폴더와 직접 만든 파일(`.env`, 내 코드 등)을 새 폴더로 복사**합니다. 확인 전에는 예전 폴더를 지우지 마세요 |

### 10-6. 제거

1. **[제거]** 를 누릅니다.
2. 함께 지울 것을 고릅니다. 아무것도 고르지 않아도 로컬 Supabase를 끄고 CLI와 Supabase 목록을 지웁니다. npm으로 전역 설치한 supabase가 있으면 그것도 지웁니다.
3. **[제거 시작]** 을 누릅니다. 정상이면 "제거를 마쳤어요"가 나옵니다.

![제거 화면. 로컬 DB 데이터 삭제, 로그인 정보 삭제, npx 캐시 정리 선택 칸이 모두 꺼져 있다.](docs/images/07-uninstall.png)

| 항목 | 창에서 제거 | 검은 창에서 제거 |
|---|---|---|
| Supabase CLI와 Supabase 목록 | 삭제 | 삭제 |
| 이 폴더 프로젝트의 로컬 Supabase | 종료 | 종료 |
| npm으로 전역 설치한 supabase | 삭제 | 삭제 |
| 이 폴더 프로젝트의 로컬 DB 데이터 | **기본은 유지**, 선택하면 삭제 | **삭제**. 단, Docker가 꺼져 있으면 알리지 않고 남습니다 |
| 로그인 정보와 `%USERPROFILE%\.supabase` | 선택하면 로그아웃하고 폴더 삭제 | 폴더만 질문에 따라 삭제. **자격 증명 관리자의 로그인 정보는 남습니다** |
| Scoop, Git, Docker, 내 프로젝트 파일 | 유지 | 유지 |
| 온라인 데이터베이스 | 건드리지 않음 | 건드리지 않음 |

> ⚠️ **검은 창에서 제거한다면 먼저 2번(로그아웃)을 실행하고 Docker를 켜 두세요.** 남에게 넘기거나 함께 쓰는 PC라면 특히 중요합니다.
> 다른 폴더에서 켠 로컬 Supabase는 꺼지지 않으니, 그 폴더에서 먼저 끄세요.

## 11. 작동 방법

1. `.bat` 파일을 더블클릭하면 PowerShell이 `lib\dash_launch.ps1` 을 실행합니다.
2. Edge(없으면 Chrome)를 찾습니다. 둘 다 없으면 검은 창으로 넘어갑니다.
3. 내 컴퓨터 안에서만 접속되는 작은 서버(`127.0.0.1`, 임의의 포트)를 켭니다.
4. 임시 프로필을 쓰는 앱 모양의 브라우저 창이 열립니다.
5. 버튼을 누르면 서버가 `supabase` 명령이나 `.bat` 파일을 실행하고, 결과를 창에 보여 줍니다.
6. 창을 닫으면 서버가 끝나고 임시 폴더를 지웁니다. 작업 중이면 작업이 끝난 뒤에 지웁니다.

창은 **작업을 한 번에 하나씩** 실행합니다. 이미 작업이 있으면 중지할지 묻습니다.
설치 여부는 `supabase --version`, 로그인 여부는 Windows 자격 증명 관리자와 `.supabase\access-token` 파일, 프로젝트 여부는 `supabase\config.*` 파일로 판단합니다.
이 판단은 **표시용 추정**입니다. 예를 들어 로그인 토큰이 만료되어도 "로그인 됨"으로 보일 수 있습니다.

## 12. 명령어

"어디서"의 **창**은 창 안에서, **검은 창**은 새 검은 창에서 실행됩니다. 직접 입력할 필요는 없습니다.

| 번호 | 메뉴 | 실행 명령 | 어디서 | 주의 |
|:--:|---|---|:--:|:--:|
| 1 | 로그인 | `supabase login` | 검은 창 | |
| 2 | 로그아웃 | `supabase logout --yes` | 검은 창 | |
| 3 | 버전 보기 | `supabase --version` | 검은 창 | |
| 4 | 최신으로 업데이트 | `scoop update supabase` | 검은 창 | |
| 5 | 전체 서비스 버전 | `supabase services` | 검은 창 | |
| 6 | 새 프로젝트 | `supabase init` | 창 | |
| 7 | 온라인 프로젝트 연결 | `supabase link --project-ref <ID>` | 창 | |
| 8 | 템플릿으로 시작 | `supabase bootstrap` | 검은 창 | |
| 9 | 로컬 켜기 | `supabase start` | 창 | |
| 10 | 로컬 끄기 | `supabase stop` (검은 창에서는 `--no-backup` 도 선택 가능) | 창 | |
| 11 | 로컬 상태 | `supabase status` | 창 | |
| 12 | 온라인에서 가져오기 | `supabase db pull --remote` | 검은 창 | ⚠️ |
| 13 | 온라인에 반영 | `supabase db push --remote` | 검은 창 | ⚠️ |
| 14 | 로컬 DB 초기화 | `supabase db reset` | 검은 창 | ⚠️ |
| 15 | 바뀐 점 보기 | `supabase db diff` (이름을 넣으면 `-f <이름>`) | 검은 창 | |
| 16 | 구조 내보내기 | `supabase db dump --remote` (데이터만: `--data-only`). 화면에 출력 | 검은 창 | |
| 17 | 문제 점검 | `supabase db lint` | 검은 창 | |
| 18 | 마이그레이션 새로 | `supabase migration new <이름>` | 검은 창 | |
| 19 | 마이그레이션 목록 | `supabase migration list --remote` | 검은 창 | |
| 20 | 대기분 적용 | `supabase migration up` | 검은 창 | |
| 21 | 마이그레이션 합치기 | `supabase migration squash` | 검은 창 | ⚠️ |
| 22 | 새 함수 | `supabase functions new <이름>` | 검은 창 | |
| 23 | 함수 내 컴퓨터에서 실행 | `supabase functions serve` | 검은 창 | |
| 24 | 함수 온라인 배포 | `supabase functions deploy [이름]` | 검은 창 | ⚠️ |
| 25 | 함수 목록 | `supabase functions list` | 검은 창 | |
| 26 | 함수 삭제 | `supabase functions delete <이름>` | 검은 창 | ⚠️ |
| 27 | 프로젝트 목록 | `supabase projects list` | 검은 창 | |
| 28 | 조직 목록 | `supabase orgs list` | 검은 창 | |
| 29 | API 키 보기 | `supabase projects api-keys --remote=<ID>` | 검은 창 | |
| 30 | 비밀값 목록 | `supabase secrets list` | 검은 창 | |
| 31 | 비밀값 설정 | `supabase secrets set 이름=값` | 검은 창 | ⚠️ |
| 32 | 비밀값 삭제 | `supabase secrets unset <이름>` | 검은 창 | ⚠️ |
| 33 | 타입 만들기 | `supabase gen types typescript` (온라인: `--remote=<ID>`). 화면에 출력 | 검은 창 | |
| 34 | 저장소 파일 목록 | `supabase storage ls <경로> --remote --experimental` | 검은 창 | |
| 35 | 저장소에 올리기 | `supabase storage cp <파일> <경로> --remote --experimental` | 검은 창 | |
| 36 | 저장소에서 내려받기 | `supabase storage cp <경로> <파일> --remote --experimental` | 검은 창 | |
| 37 | 통계 보고서 | `supabase inspect report --remote` | 검은 창 | |
| 38 | SSO 관리 | `supabase sso list`, `supabase sso info` | 검은 창 | |
| 39 | 도메인 관리 | `supabase domains get`, `create`, `activate` | 검은 창 | ⚠️ |
| 40 | 전체 도움말 | `supabase --help` | 검은 창 | |
| 41 | 직접 명령 입력 | `supabase <입력한 내용>` | 검은 창 | 직접 책임 |

- CLI 3.x에서 `db`, `storage` 명령은 대상을 적지 않으면 **내 컴퓨터**에서 실행됩니다. 키트의 온라인 메뉴는 `--remote` 를 붙여 줍니다. 41번에서는 직접 붙여야 합니다.
- ⚠️ 는 창에서 확인창이 뜨는 항목입니다. 검은 창에서 묻는지는 [10-4](#10-4-전체-기능-41개)를 보세요.
- `<ID>` 는 Project ID, `<이름>` 은 직접 정하는 이름입니다. `< >` 기호는 입력하지 않습니다.
- 일부 온라인 기능(SSO, 사용자 도메인 등)은 Supabase 유료 플랜이 필요할 수 있습니다.

## 13. 워크플로우

### 설치와 실행 흐름

파일을 받아 처음 창이 뜨기까지의 순서입니다.

```mermaid
flowchart TD
    A["ZIP 받기"] --> B["압축 풀기"]
    B --> C["시작하기.bat 더블클릭"]
    C --> D{"Edge 또는 Chrome이 있나"}
    D -->|"있음"| E["창(대시보드) 열림"]
    D -->|"없음"| F["검은 창 메뉴 열림"]
    E --> G["설치하기"]
    F --> G
```

| 순서 | 내용 |
|:--:|---|
| 1 | ZIP을 받아 압축을 풉니다 |
| 2 | `시작하기.bat` 을 더블클릭합니다 |
| 3 | Edge나 Chrome이 있으면 창, 없으면 검은 창 메뉴가 열립니다 |
| 4 | 어느 쪽이든 설치부터 합니다 |

### 작업 순서

설치한 뒤에 일하는 순서입니다. 온라인만 쓰는 길과 로컬에서 만드는 길이 있습니다.

```mermaid
flowchart TD
    INSTALL["설치"] --> LOGIN["로그인"]
    LOGIN --> CHOICE{"어디서 작업하나"}
    CHOICE -->|"온라인 프로젝트"| LINK["온라인 연결"]
    CHOICE -->|"내 컴퓨터"| INIT["새 프로젝트"]
    INIT --> START["로컬 켜기, Docker 필요"]
    START --> BUILD["만들고 시험하기"]
    LINK --> WORK["전체 기능 사용"]
    BUILD --> CONFIRM{"온라인에 반영할까"}
    WORK --> CONFIRM
    CONFIRM -->|"확인 후 진행"| PUSH["반영 또는 배포"]
    CONFIRM -->|"아직"| STOP["로컬 끄기"]
```

| 길 | 순서 |
|---|---|
| 온라인 프로젝트 | 설치, 로그인, 온라인 연결, 전체 기능 |
| 내 컴퓨터 | 설치, 로그인, 새 프로젝트, 로컬 켜기, 만들고 시험하기 |
| 마무리 | 확인한 뒤 온라인에 반영(13번)하거나 배포(24번). 아직이면 로컬 끄기 |

로컬만 쓴다면 로그인을 건너뛰고 [새 프로젝트], [로컬 켜기]를 눌러도 됩니다. 온라인에 반영하려면 먼저 온라인 연결이 필요합니다.

> **그림이 코드 글자로 보인다면:** Mermaid 그림을 지원하지 않는 보기 프로그램입니다. GitHub 웹에서 이 파일을 열면
> [GitHub 공식 안내](https://docs.github.com/en/get-started/writing-on-github/working-with-advanced-formatting/creating-diagrams)에 따라 그림으로 보입니다.
> 각 그림 아래의 표에도 같은 내용이 있습니다.

## 14. 아키텍처

키트의 구성 요소가 어떻게 이어지는지 보여 줍니다. 서버는 내 컴퓨터 안에서만 동작합니다.

```mermaid
flowchart TB
    USER["사용자"]
    subgraph KIT["키트 폴더"]
        BAT["bat 파일 4개"]
        LAUNCH["dash_launch.ps1"]
        SERVER["dash_server.ps1"]
        SCRIPTS["INSTALL, RUN, UNINSTALL"]
    end
    subgraph PC["내 컴퓨터의 도구"]
        WINDOW["Edge 또는 Chrome 창"]
        CLI["Supabase CLI"]
        DOCKER["Docker Desktop"]
    end
    subgraph NET["인터넷"]
        CLOUD["Supabase 서버"]
        SOURCE["Scoop과 GitHub"]
    end
    USER --> BAT
    BAT --> LAUNCH
    LAUNCH --> SERVER
    SERVER --> WINDOW
    USER --> WINDOW
    WINDOW --> SERVER
    SERVER --> CLI
    SERVER --> SCRIPTS
    SCRIPTS --> CLI
    SCRIPTS --> SOURCE
    CLI --> DOCKER
    CLI --> CLOUD
```

| 부분 | 파일 | 역할 |
|---|---|---|
| 입구 | `시작하기.bat`, `INSTALL.bat`, `RUN.bat`, `UNINSTALL.bat` | 더블클릭하는 파일 |
| 창 시작 | `lib\dash_launch.ps1` | 브라우저를 찾고 서버를 켭니다 |
| 서버 | `lib\dash_server.ps1`, `lib\dash_core.ps1` | 버튼 요청을 받아 실행합니다 |
| 화면 | `lib\dashboard.html` | 창에 보이는 화면(프로그램의 일부) |
| 검은 창 메뉴 | `lib\start.ps1` | 한국어 번호 메뉴 |
| 도구 | Supabase CLI, Docker Desktop | 실제 일을 하는 프로그램 |

### 버튼을 눌렀을 때

[로컬 켜기]를 눌렀을 때 주고받는 순서입니다.

```mermaid
sequenceDiagram
    participant U as 사용자
    participant W as 창
    participant S as 서버
    participant D as Docker
    participant C as Supabase CLI
    U->>W: 로컬 켜기 누름
    W->>S: Docker 상태 확인 요청
    S->>D: docker info
    D-->>S: 켜짐 또는 꺼짐
    opt 꺼져 있을 때
        W->>S: Docker 켜기 요청
        S->>D: Docker Desktop 실행
    end
    W->>S: 실행 요청
    S->>C: supabase start
    loop 끝날 때까지
        W->>S: 진행 내용 요청
        S-->>W: 새 진행 내용
    end
    C-->>S: 종료 결과
    W-->>U: 성공 또는 실패 안내
```

| 순서 | 내용 |
|:--:|---|
| 1 | 창이 서버에 Docker 상태를 묻습니다 |
| 2 | 꺼져 있으면 서버가 Docker Desktop을 실행하고, 창은 켜질 때까지 최대 3분 확인합니다 |
| 3 | 서버가 `supabase start` 를 실행합니다 |
| 4 | 창이 진행 내용을 반복해서 받아 보여 줍니다 |
| 5 | 끝나면 성공 또는 실패를 알려 줍니다 |

## 15. 보안과 데이터 흐름

어떤 정보가 어디에 저장되고 어디로 가는지 보여 줍니다.

```mermaid
flowchart LR
    YOU["사용자 입력"] --> KITWIN["키트 창과 검은 창"]
    KITWIN --> CLIT["Supabase CLI"]
    CLIT --> TOKEN["로그인 토큰: 내 컴퓨터에 저장"]
    CLIT --> REMOTE["Supabase 서버"]
    CLIT --> LOCALDB["로컬 DB: Docker"]
    KITWIN --> TEMP["진행 기록: 임시 폴더"]
```

| 정보 | 저장 위치 | 어디로 전송되나 | 지우는 법 |
|---|---|---|---|
| 로그인 토큰 | Windows 자격 증명 관리자 또는 `%USERPROFILE%\.supabase` | Supabase 서버 | 2번 로그아웃, 또는 **창에서** 제거할 때 [로그인 정보 삭제] |
| Edge Functions 비밀값 | 키트는 저장하지 않음 | Supabase 서버 | 32번 |
| 데이터베이스 비밀번호 | 키트는 저장하지 않음 | 검은 창에서 CLI에 입력 | CLI 저장 여부는 CLI를 따릅니다 |
| 로컬 DB 데이터 | Docker 볼륨 | 반영(13번)할 때 구조가 전송됨 | [데이터까지 삭제] |
| 창의 진행 기록 | `%TEMP%\sodam-supabase-kit-…` | 전송하지 않음 | 창을 닫으면 삭제(작업 중이면 끝난 뒤) |

### 키트에 넣은 보호 장치

- 서버는 `127.0.0.1` (내 컴퓨터 안)에서만 받습니다. 포트는 실행할 때마다 임의로 정합니다.
- 실행할 때마다 새 비밀 토큰을 만들어, 토큰이 없는 요청은 거절합니다. 접속 주소(Host)도 확인합니다.
- 화면에는 외부 내용을 불러오지 못하게 하는 규칙(CSP)을 적용합니다.
- 다운로드 차단 해제는 **키트 파일에만** 적용하며, 창이나 `시작하기.bat` 메뉴를 열 때 자동으로 실행됩니다.
- 창에서 **주의** 항목은 확인창을 거칩니다. 검은 창 메뉴와 35번은 [10-4의 예외](#10-4-전체-기능-41개)를 보세요.
- 키트 코드는 개발자에게 정보를 보내지 않습니다. 단, Supabase CLI의 사용 통계와 브라우저 자체의 통신은 각 회사의 정책을 따릅니다.

### 사용자가 조심할 것

- **화면 공유 주의:** [로컬 켜기], [상태 보기], 29번(API 키)은 키를 화면에 보여 줍니다. 31번은 입력하는 비밀값이 그대로 보입니다.
- `service_role` 키와 secret 키는 비밀번호처럼 다루세요. 웹페이지 코드나 채팅에 붙여 넣지 마세요.
- `.env` 파일과 `supabase` 폴더는 이 키트의 `.gitignore` 에서 제외되어 있습니다. 직접 만든 저장소에 올릴 때도 비밀값을 확인하세요.
- 온라인에 반영하기 전에 **연결된 프로젝트가 맞는지** 확인하고, 중요한 데이터는 백업하세요.
- 이 보호 장치가 모든 위험을 막아 주지는 않습니다. 별도의 보안 감사를 받지 않았습니다.

## 16. 문제와 오류 대처

먼저 창의 **[문제 해결]** 을 눌러 보세요. 검은 창이라면 `시작하기.bat` 의 **9번**입니다.

![문제 해결 화면. Scoop, Supabase CLI, 로그인, Docker, 프로젝트가 항목별로 정상 표시되어 있다.](docs/images/08-help.png)

| 이런 일이 생기면 | 이유 | 이렇게 하세요 |
|---|---|---|
| "Windows의 PC 보호" 파란 경고 | 인터넷에서 받은 파일 | **추가 정보**, **실행** 순으로 누릅니다. 공식 저장소에서 받은 파일인지 먼저 확인하세요 |
| 창 대신 검은 창이 열림 | Edge, Chrome이 없거나 창 시작 실패 | 그대로 써도 됩니다. 창을 원하면 Edge나 Chrome을 설치하세요 |
| "압축을 먼저 풀어 주세요" | `lib` 폴더를 못 찾음 | ZIP을 풀고 그 폴더에서 실행 |
| "연결이 끊겼어요" | 창을 돕는 서버가 끝남 | 창을 닫고 다시 더블클릭 |
| "진행 중인 작업이 있어요" | 이전 작업이 아직 실행 중 | 기다리거나 [작업 중지] |
| 설치했는데 "설치 안 됨" | 새 설치 위치를 아직 못 읽음 | 창을 닫고 다시 실행 |
| "Docker가 아직 준비되지 않았어요" | 3분 안에 켜지지 않음 | Docker Desktop 창의 안내를 확인하고 다시 누릅니다 |
| `Cannot connect to the Docker daemon` | Docker가 꺼짐 | Docker Desktop을 켭니다. 온라인만 쓰면 Docker는 필요 없습니다 |
| `Cannot find project ref` | 온라인 연결이 안 됨 | [온라인 연결] 먼저 |
| 연결에 실패 | 데이터베이스 비밀번호가 필요할 수 있음 | [검은 창에서 연결하기 ⧉] |
| `port is already allocated` | 다른 프로그램이나 다른 프로젝트가 같은 포트 사용 | 다른 로컬 Supabase를 끄거나 `config.jsonc` 의 포트를 바꿉니다 |
| `network`, `timeout`, `dial tcp` | 인터넷이나 방화벽 문제 | 연결 확인. 회사망은 관리자에게 문의하세요 |
| 업데이트해도 버전이 그대로 | 이미 최신이거나 업데이트 실패 | 아래 "업데이트가 안 될 때" |
| "로그아웃하지 못했어요" | 토큰 삭제 실패 | Windows 자격 증명 관리자에서 `supabase` 항목을 확인합니다 |
| 창에서 제거할 때 "로컬 DB 데이터를 지우지 못해 제거를 멈췄어요" | Docker가 꺼져 있음 | Docker를 켜고 다시 하거나, 데이터 삭제를 빼고 제거 |
| 제거 때 "Supabase CLI가 아직 남아 있어요" | 실행 중이라 지우지 못했거나 다른 방법으로도 설치함 | Supabase를 쓰는 창을 모두 닫고 다시 제거. 그래도 남으면 설치했던 방법으로 제거 |

백신이나 방화벽을 끄는 것은 권하지 않습니다. 필요하면 관리자에게 예외 등록을 요청하세요.

### 업데이트가 안 될 때

1. **`Your local changes to the following files would be overwritten by merge` 가 보임**: Scoop 목록 폴더의 수정된 파일 때문에 새 목록을 받지 못합니다. 이때 옛 버전을 "최신"이라고 할 수 있습니다. 아래 두 줄을 차례로 실행한 뒤 다시 업데이트하세요. `stash` 는 수정 내용을 지우지 않고 보관합니다. 메시지의 폴더가 `main` 이 아니면 그 이름으로 바꿉니다.
   ```bat
   git -C "%USERPROFILE%\scoop\buckets\main" stash
   scoop update
   ```
2. **`scoop list` 에 supabase가 없음**: `%USERPROFILE%\.config\scoop\config.json` 의 `root_path` 가 실제 Scoop 폴더를 가리키는지 확인합니다. 고치기 전에 파일을 복사해 두세요.
3. **다른 창에서 Supabase 실행 중**: 모두 닫고 다시 시도합니다.

그래도 안 되면 [Issues](https://github.com/sodam-ai/Supabase-CLI_One-Click_Kit/issues)에 알려 주세요. **키, 토큰, 비밀번호, Project ID는 지우고** 올려 주세요.

## 17. 자주 묻는 질문

<details>
<summary>돈이 드나요?</summary>

키트는 무료(Apache-2.0)입니다. Supabase 서비스는 무료 플랜이 있고 그 이상은 유료입니다. Docker Desktop은 회사 규모와 종류에 따라 유료일 수 있습니다([21번](#21-법률-저작권-라이선스-상업적-사용)).

</details>

<details>
<summary>Docker 없이 쓸 수 있나요?</summary>

네. 온라인 프로젝트 연결과 온라인 작업은 대부분 Docker 없이 됩니다. 로컬 켜기처럼 내 컴퓨터에서 돌리는 기능은 Docker가 필요합니다. DB 가져오기, 비교, 내보내기 명령도 Docker가 필요할 수 있습니다.

</details>

<details>
<summary>Mac이나 Linux에서도 되나요?</summary>

아니요. Windows 전용입니다. 다른 운영체제는 [Supabase 공식 안내](https://supabase.com/docs/guides/local-development/cli/getting-started)를 따르세요.

</details>

<details>
<summary>창을 닫으면 로컬 Supabase도 꺼지나요?</summary>

아니요. 켜 둔 로컬 Supabase는 Docker에서 계속 실행됩니다. 끄려면 [로컬 끄기]를 누릅니다.

</details>

<details>
<summary>키트 폴더를 지우면 제거가 되나요?</summary>

아니요. Supabase CLI와 로그인 정보는 남습니다. 먼저 [제거]를 실행하세요. 로그인 정보까지 지우려면 [로그인 정보 삭제]를 선택해야 합니다. 폴더 안의 `supabase` 폴더, `.env`, 직접 만든 파일은 내 작업물이니 지우기 전에 옮겨 두세요.

</details>

<details>
<summary>프로젝트를 여러 개 쓰려면?</summary>

키트 폴더 하나가 프로젝트 하나입니다. 키트를 **다른 이름의 폴더**에 복사해서 쓰되, **`supabase` 폴더는 빼고** 복사하세요. 설정까지 복사하면 두 폴더가 같은 로컬 데이터를 함께 쓸 수 있습니다. 로컬을 동시에 두 개 켜려면 포트를 다르게 설정해야 합니다.

</details>

<details>
<summary>창의 언어를 영어로 바꿀 수 있나요?</summary>

아직 없습니다. 창은 한국어이고, 검은 창의 `INSTALL`, `RUN`, `UNINSTALL` 은 영어와 한국어를 함께 보여 줍니다.

</details>

<details>
<summary>인터넷이 없어도 되나요?</summary>

설치, 업데이트, 로그인, 온라인 작업에는 인터넷이 필요합니다. 로컬 Supabase는 필요한 이미지를 한 번 받은 뒤에는 오프라인에서 켤 수 있는 경우가 있지만, 이 키트에서 시험하지는 않았습니다.

</details>

---

## 18. 테스트, 빌드, 배포

이 절은 **개발자와 관리자용**입니다. 일반 사용자는 필요 없습니다.

### 빌드

빌드 과정이 없습니다. 파일을 그대로 실행합니다. 패키지 파일(`package.json`)과 CI 설정도 없습니다.

### 테스트

키트 폴더에서 실행합니다. 시험은 임시 폴더와 **가짜 `supabase`, `docker`** 를 쓰므로 실제 계정이나 온라인 데이터에 접속하지 않습니다.

```bat
powershell -NoProfile -ExecutionPolicy Bypass -File tasks\tests\core.tests.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File tasks\tests\bat.tests.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File tasks\tests\server.tests.ps1
```

| 시험 | 확인하는 것 | 2026-12-25 결과 |
|---|---|---|
| `core.tests.ps1` | 상태 판단, 메뉴 목록 | 60개 통과 |
| `bat.tests.ps1` | bat 파일의 동작 | 100개 통과 |
| `server.tests.ps1` | 창 서버의 요청과 차단 | 55개 통과 |
| `ui-server.ps1` + `ui-check.js` | 화면 동작 (Playwright 필요) | 45개 통과 |

화면 시험은 `tasks\tests\ui-server.ps1 -UrlFile <파일>` 로 서버를 켜고, 그 파일에 적힌 주소를 Playwright로 연 뒤 `tasks\tests\ui-check.js` 를 실행합니다.

**시험하지 않은 것:** 실제 Docker 로컬 DB, 실제 계정의 로그인, 연결, 반영, 배포, 새 PC의 첫 설치, SmartScreen과 백신의 반응.

### 배포

| 무엇 | 방법 |
|---|---|
| 내 앱의 DB 구조 반영 | 13번 (`supabase db push --remote`) |
| 내 앱의 함수 배포 | 24번 (`supabase functions deploy`) |
| 키트 자체 배포 | GitHub 저장소의 소스 ZIP. 별도 설치 파일은 없습니다 |

### 파일을 고칠 때 (기여자)

| 파일 | 인코딩과 줄바꿈 |
|---|---|
| `INSTALL.bat`, `RUN.bat`, `UNINSTALL.bat` | CP949, CRLF |
| `시작하기.bat` | UTF-8(BOM 없음), CRLF |
| `.ps1` | UTF-8(BOM), CRLF |
| `.md` | UTF-8, LF |

`generate_supabase_bat.py` 는 첫 버전의 생성 스크립트입니다. 현재 `.bat` 파일의 원본이 아니며 사용하지 않습니다.

## 19. 파일과 문서 위치

```text
Supabase-CLI_One-Click_Kit/
├─ 시작하기.bat          여기서 시작
├─ INSTALL.bat
├─ RUN.bat
├─ UNINSTALL.bat
├─ lib/                  창과 검은 창의 코드
│  ├─ dash_launch.ps1
│  ├─ dash_server.ps1
│  ├─ dash_core.ps1
│  ├─ dashboard.html
│  └─ start.ps1
├─ docs/
│  ├─ images/            README의 화면 사진
│  └─ superpowers/       설계와 계획 문서(개발용)
├─ tasks/tests/          자동 시험
├─ supabase/             [새 프로젝트]를 누르면 생김 (내 작업물)
├─ README.md, README.en.md
├─ 왕초보가이드.md, GUIDE.en.md
└─ LICENSE, NOTICE
```

| 문서 | 내용 | 비고 |
|---|---|---|
| [README.md](README.md) | 전체 설명서(한국어) | 이 문서 |
| [README.en.md](README.en.md) | 전체 설명서(영어) | 같은 내용 |
| [왕초보가이드.md](왕초보가이드.md) | 따라 하기 설명서(한국어) | 처음 쓰는 분용. 창의 [설명서] 버튼이 이 파일을 엽니다 |
| [GUIDE.en.md](GUIDE.en.md) | 따라 하기 설명서(영어) | 처음 쓰는 분용 |
| [LICENSE](LICENSE), [NOTICE](NOTICE) | 라이선스와 고지 | |

> 저장소의 PDF 파일 4개는 위 설명서 4개를 인쇄용으로 바꾼 것입니다(2026-12-25). 내용이 서로 다르면 Markdown 파일이 기준입니다.

## 20. 업데이트 내용 요약

Git 기록을 바탕으로 정리했습니다. 제목을 누르면 펼쳐집니다.

<details>
<summary><b>v1.2.0</b> (2026-12-25)</summary>

- `.bat` 파일을 더블클릭하면 창(대시보드)이 열립니다
- 글자를 입력해 확인하던 절차를 줄이고 버튼 확인으로 바꿨습니다
- 창용 자동 시험과 설계 문서를 추가했습니다
- 점검에서 찾은 문제를 고쳤습니다
  - 입력한 값의 따옴표 처리, 너무 긴 비밀값은 저장하지 않음
  - 로그아웃 실패와 설정 폴더 삭제 실패를 알림
  - 제거 안내에 로컬 DB 데이터 항목을 정확히 표시
  - 다운로드 차단 해제를 키트 파일에만 적용
  - 버튼 두 번 누름과 연결 실패 처리
  - `supabase` 폴더와 `.env` 파일을 Git에서 제외
- README와 왕초보 가이드를 창 기준으로 새로 쓰고, 화면 사진과 그림을 추가하고, PDF를 다시 만들었습니다

</details>

<details>
<summary><b>v1.1.0</b> (2026-11-30)</summary>

- Supabase CLI 3.x 대응: 온라인 메뉴에 `--remote` 추가, API 키, 타입 생성, 통계 명령 변경
- 업데이트 메뉴가 버전 변화를 확인한 뒤에만 완료를 표시
- Scoop이 없는 PC에서 설치가 중단되던 문제, 설치 성공이 실패로 끝나던 문제 수정
- 입력이 필요한 메뉴 16곳이 실행되지 않던 문제 수정
- 한국어 시작 화면 `시작하기.bat` 추가 (2026-06-19)
- `db push` 에 확인 절차 추가, 로그아웃을 공식 명령으로 변경 (2026-06-19)
- 왕초보 가이드, PDF, `NOTICE` 추가 (2026-06-19)
- **라이선스를 MIT에서 Apache-2.0으로 변경** (2026-06-19)

</details>

<details>
<summary><b>v1.0.0</b> (2026-04-25)</summary>

- 첫 공개: 설치, 기능 메뉴, 제거 `.bat` 파일
- 당시 라이선스 파일은 MIT였습니다

</details>

## 21. 법률, 저작권, 라이선스, 상업적 사용

> 이 절은 **참고용 정리**이며 법률 자문이 아니고 법적 효력을 보장하지 않습니다. 사용에 대한 책임은 사용자에게 있습니다.
> 회사나 공공기관에서 쓰거나 다시 배포할 때는 원문을 확인하고 필요하면 변호사에게 확인하세요.

### 이 키트의 라이선스

- **[Apache License 2.0](LICENSE)**, Copyright 2026 **SoDam AI Studio**
- 적용 범위: 이 저장소의 코드, 문서, 화면 사진. 아래 제3자 도구는 포함하지 않습니다.
- 할 수 있는 것: 개인과 상업 목적의 사용, 수정, 재배포
- 지켜야 하는 것: 라이선스 사본과 저작권 고지 유지, [NOTICE](NOTICE) 내용 포함, 수정한 파일 표시
- 상표 사용 권한은 주지 않습니다. 보증 없이 "있는 그대로" 제공합니다

### 제3자 도구와 서비스

키트는 아래 프로그램을 **담아 배포하지 않습니다.** 공식 출처에서 사용자의 컴퓨터로 받거나, 이미 설치된 것을 사용합니다. 각자의 조건이 따로 적용됩니다.

| 대상 | 라이선스 또는 조건 | 상업적 사용 |
|---|---|---|
| [Supabase CLI](https://github.com/supabase/cli) (© Supabase, Inc. and contributors) | MIT | 가능 |
| [Scoop](https://github.com/ScoopInstaller/Scoop) | Unlicense 또는 MIT | 가능 |
| [Git](https://git-scm.com) | GPL-2.0 | 도구로 사용 가능. 재배포할 때는 GPL 의무가 있습니다 |
| [Docker Desktop](https://docs.docker.com/subscription/desktop-license/) | Docker 구독 계약 (오픈소스 아님) | **조건 있음, 아래 참고** |
| [Node.js](https://github.com/nodejs/node/blob/main/LICENSE) (선택) | MIT 계열, 포함 구성요소별 라이선스 | 가능 |
| Microsoft Edge | Microsoft의 사용 조건 (이 문서에서 원문을 확인하지 않았습니다) | 원문 확인 필요 |
| [Google Chrome](https://www.google.com/chrome/terms/) | Google의 서비스 약관 | 원문 확인 필요 |
| [Supabase 서비스](https://supabase.com/terms) | 서비스 약관과 요금제 | 플랜과 약관에 따름 |

### Docker Desktop 상업적 사용

Docker Desktop은 개인 사용, 교육, 비상업 오픈소스, 그리고 **직원 250명 미만이면서 연매출 1,000만 달러 미만**인 소규모 사업체에 무료입니다.
**그보다 큰 조직(직원 250명 이상 또는 연매출 1,000만 달러 이상)과 정부 기관은 유료 구독**이 필요합니다.
최신 조건은 [공식 약관](https://docs.docker.com/subscription/desktop-license/)을 확인하세요(2026-12-25 확인). Docker는 선택 사항이라, 로컬 기능을 쓰지 않으면 해당하지 않습니다.

### 개인정보

- 키트는 사용자 정보를 수집하는 서버를 두지 않습니다.
- Supabase에 저장하는 데이터에는 [Supabase 개인정보 처리방침](https://supabase.com/privacy)이 적용됩니다.
- 데이터베이스에 다른 사람의 개인정보를 넣는다면, 개인정보 보호법 등 관련 법을 지키는 것은 사용자의 책임입니다.

### 상표와 비공식 고지

- "Supabase"는 Supabase, Inc.의 상표이고 "Docker"는 Docker, Inc.의 상표입니다. 그 밖의 이름도 각 권리자의 것입니다.
- 이 키트는 **비공식 도우미**이며 위 회사들과 제휴, 후원, 보증 관계가 없습니다.

### 책임 범위

반영, 초기화, 삭제 같은 작업은 되돌릴 수 없고 데이터 손실이나 요금이 생길 수 있습니다. 실행 전에 대상을 확인하고 백업하세요.
