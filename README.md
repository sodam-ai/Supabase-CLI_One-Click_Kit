# Supabase CLI - 원클릭 키트 (Windows)

> 코딩을 전혀 몰라도 OK! 더블클릭 한 번으로 Supabase CLI를 설치하고 사용할 수 있는 Windows 전용 키트입니다.

**제작:** SoDam AI Studio  
**버전:** v1.0.0  
**대상:** Windows 10 / 11 사용자

---

## Supabase가 뭔가요?

Supabase는 앱이나 웹사이트의 **데이터베이스(정보 저장소)** 를 쉽게 만들고 관리할 수 있는 서비스입니다.
회원가입, 게시글, 파일 저장 등 거의 모든 기능을 무료로 사용할 수 있습니다.

이 키트는 Supabase를 **명령줄(터미널)** 로 관리할 수 있는 도구(CLI)를 Windows에서 쉽게 설치하고 사용하도록 도와줍니다.

---

## 주요 기능

| 파일 | 역할 |
|------|------|
| `INSTALL.bat` | Supabase CLI 자동 설치 (Scoop, Git 포함) |
| `RUN.bat` | 41가지 기능을 메뉴로 선택해서 사용 |
| `UNINSTALL.bat` | Supabase CLI 안전하게 제거 |

### RUN.bat 메뉴 기능 목록 (41가지)

- **계정**: 로그인 / 로그아웃
- **버전**: 버전 확인, 업데이트, 서비스 버전 확인
- **프로젝트 설정**: 새 프로젝트 시작, 원격 연결, 템플릿으로 시작
- **로컬 개발**: 로컬 Supabase 시작/중지/상태 확인 (Docker 필요)
- **데이터베이스**: 가져오기/내보내기/초기화/변경 확인/스키마 추출/점검
- **마이그레이션**: 생성/목록/적용/압축
- **엣지 함수**: 생성/로컬 실행/배포/목록/삭제
- **프로젝트/조직**: 프로젝트 목록, 조직 목록, API 키 확인
- **시크릿**: 조회/설정/삭제
- **코드 생성**: TypeScript 타입 자동 생성
- **스토리지**: 파일 목록/업로드/다운로드
- **통계**: DB 성능 리포트
- **SSO/도메인**: SSO 제공자 관리, 커스텀 도메인 관리
- **기타**: 전체 도움말, 직접 명령 실행

---

## 설치 방법 (초보자 가이드)

### 1단계: 이 키트 다운로드

GitHub 오른쪽 상단의 **`Code` → `Download ZIP`** 을 클릭해서 내려받고, 원하는 폴더에 압축을 풉니다.

또는 Releases 탭에서 `Supabase-CLI_One-Click_Kit.7z` 파일을 다운로드해도 됩니다.

### 2단계: INSTALL.bat 실행

1. 압축을 푼 폴더 안에서 **`INSTALL.bat`** 파일을 찾습니다.
2. 파일을 **더블클릭** 합니다.
3. 검은 창(명령 프롬프트)이 뜨면, 화면의 안내를 따라 `Y` 또는 `N`을 입력합니다.
4. 설치가 완료되면 `INSTALL COMPLETE!` 메시지가 나타납니다.

> **처음 실행 시** Scoop(패키지 관리자)과 Git이 함께 설치됩니다. 인터넷 연결이 필요합니다.

### 3단계: RUN.bat으로 사용

1. **`RUN.bat`** 파일을 더블클릭합니다.
2. 번호가 적힌 메뉴가 나타납니다.
3. 원하는 기능의 번호를 입력하고 Enter를 누릅니다.
4. `1`번을 눌러 먼저 Supabase 계정에 로그인하세요.

---

## 환경 변수 설정

이 키트는 별도의 환경 변수 설정이 필요하지 않습니다.  
Supabase 계정 로그인은 `RUN.bat → 1. Login` 메뉴에서 진행합니다.  
(브라우저가 자동으로 열리거나, 토큰을 붙여넣어 로그인합니다.)

---

## 로컬 개발 환경 (선택 사항)

`RUN.bat → 9. Start Local Supabase` 기능을 사용하려면 **Docker Desktop**이 필요합니다.

- 다운로드: [https://www.docker.com/products/docker-desktop/](https://www.docker.com/products/docker-desktop/)
- Docker 설치 후 실행 중인 상태에서 Start Local Supabase를 사용하세요.

---

## 폴더 구조

```
Supabase-CLI/
├── INSTALL.bat              # 설치 스크립트
├── RUN.bat                  # 메인 실행 메뉴 (41가지 기능)
├── UNINSTALL.bat            # 제거 스크립트
├── generate_supabase_bat.py # bat 파일 생성기 (소스 코드)
├── .gitignore
├── LICENSE
├── README.md                # 이 파일 (한국어)
└── README.en.md             # 영문 문서
```

---

## 제거 방법

1. **`UNINSTALL.bat`** 파일을 더블클릭합니다.
2. `Y`를 입력하면 Supabase CLI만 안전하게 제거됩니다.
3. Scoop, Git, Docker, 본인의 프로젝트 파일은 삭제되지 않습니다.

---

## 운영 시 주의사항

- **관리자 권한 불필요**: 이 키트는 관리자(Administrator) 권한 없이 동작합니다.
- **인터넷 연결 필요**: 설치 및 Supabase CLI 업데이트 시 인터넷이 필요합니다.
- **토큰 보안**: Supabase 액세스 토큰은 `%USERPROFILE%\.supabase\access-token`에 저장됩니다. 이 파일을 다른 사람과 공유하지 마세요.
- **DB Push 주의**: `13. DB Push`는 원격 데이터베이스에 변경을 적용합니다. 실수로 실행하지 않도록 주의하세요.
- **DB Reset 주의**: `14. DB Reset`은 로컬 데이터베이스를 초기화합니다. 로컬 데이터가 모두 삭제됩니다.
- **Docker 필요 기능**: 로컬 개발 기능(9~11번)은 Docker Desktop이 실행 중이어야 합니다.

---

## 자주 묻는 질문

**Q: 설치 중 오류가 나요.**  
A: 창을 닫고 다시 `INSTALL.bat`을 실행해보세요. Scoop 설치 후 새 터미널이 필요한 경우가 있습니다.

**Q: `supabase` 명령을 찾을 수 없다고 해요.**  
A: `INSTALL.bat`을 먼저 실행한 뒤 새 창에서 `RUN.bat`을 실행하세요.

**Q: 로컬 Supabase가 시작이 안 돼요.**  
A: Docker Desktop이 설치되어 있고 실행 중인지 확인하세요.

---

## 라이선스

MIT License — 자세한 내용은 [LICENSE](LICENSE) 파일을 확인하세요.  
Copyright © 2026 SoDam AI Studio
