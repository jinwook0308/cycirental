# CYCIRENTAL 모바일 앱

Flutter / Material 3 기반 Android 앱입니다. 학과 보유 물품의 조회, 대여 신청, 반납 및 관리자 운영 기능을 제공합니다.

## 실행 설정

Android Studio에서 `mobile` 폴더를 열고 Medium Phone 에뮬레이터로 실행합니다.

기본 실행에서는 로컬 백엔드를 8080 포트로 실행합니다. 기본 API 주소는 `http://10.0.2.2:8080`입니다.

Android Studio Terminal에서 Medium Phone을 자동 선택하려면:

```powershell
.\tool\run_medium_phone.cmd
```

회원가입은 이름·학번·비밀번호·비밀번호 확인·전화번호, 로그인은 학번·비밀번호를 입력합니다. 별도 아이디 및 이메일은 사용하지 않습니다.

### 다른 서버가 필요할 때

`config/local-api.json`을 로컬에 생성합니다. 해당 파일은 Git에서 제외됩니다.

```json
{"API_BASE_URL":"http://your-server-host:8081"}
```

Run → Edit Configurations → Additional run args:

```text
--dart-define-from-file=config/local-api.json
```

주소 변경 후에는 실행을 종료하고 다시 Run합니다.

## 연결 범위

| 기능 | 구현 상태 |
| --- | --- |
| 회원가입·로그인·로그아웃 | 실제 인증 API 연동 |
| 관리자 권한 | 로그인 응답의 isAdmin 기준 권한 분리 |
| 비밀번호 초기화 | 초기화 요청·관리자 처리·임시 비밀번호 변경 연동 |
| 물품 조회 | 실제 서버 물품 목록 및 재고 조회 |
| 학생 대여 | 신청·조회·취소 API 연동 |
| 관리자 대여 | 대여 목록 조회·승인·거절 API 연동 |
| 반납 | 학생 반납 요청·관리자 반납 완료 API 연동 |
| 재고 관리 | 대여·반납 상태에 따른 서버 재고 동기화 |
| 관리자 물품 관리 | 등록·수정·삭제 API 연동 |
| 공지사항 | 조회·등록·수정·삭제·중요 공지 지정 API 연동 |
| 개인 알림 | 조회·개별 읽음·전체 읽음 처리 |
| 알림 숨김 | SharedPreferences 기반 계정별 로컬 저장 |
| 실시간 알림 | WebSocket 이벤트 기반 알림 자동 갱신 |
| 관리자 웹 | 별도 웹 저장소에서 구현 및 백엔드 연동 |

## 실시간 알림

- Bearer Token 기반 WebSocket 인증
- `/ws/notifications` 연결
- 서버의 알림 변경 이벤트 수신 시 알림 목록 갱신
- 연결 종료 시 자동 재연결
- 로그아웃 및 상태 객체 종료 시 연결 자원 해제
- 읽지 않은 알림 개수 표시
- 계정별 알림 숨김 기록 유지

알림 숨김은 기기 내부에서 처리하며 서버의 알림 데이터를 삭제하지 않습니다.

앱이 종료된 상태에서의 푸시 알림 및 서버 기반 알림 수신 설정은 현재 지원하지 않습니다.

## 웹 연동

모바일 앱과 웹은 동일한 백엔드 API를 사용합니다.

- 웹: [CYCIRENTAL Web](https://cycirental.kro.kr)
- 웹 저장소: [cycirental-web](https://github.com/jehyeog574/cycirental-web)
- 백엔드 저장소: [cycirental-backend](https://github.com/cycirental-team/cycirental-backend)

웹과 앱에서 처리한 대여·반납 및 재고 변경은 서버에 반영됩니다.

## 테스트 및 검증

```powershell
flutter pub get
flutter analyze --no-fatal-infos
flutter test
```

### 확인 완료

- Flutter Analyze 및 Test
- 실제 백엔드 API 연결
- 웹 관리자 대여 승인 및 앱 실시간 알림 수신
- 앱 반납 요청 및 웹 관리자 반납 완료
- 반납 완료 후 재고 동기화

### 추가 확인 사항

- 서로 다른 계정 간 알림 숨김 기록 분리
- 네트워크 연결 해제 후 WebSocket 자동 재연결
- 다른 개발 환경에서의 실행 및 통합 검증

## 관련 문서

- [Frontend 개발 안내](../DEVELOPMENT.md)
- [Frontend API 연동 계약](../FRONTEND_API_HANDOFF.md)
- [공통 협업 규칙](../CONTRIBUTING.md)