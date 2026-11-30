# **CYCIRENTAL Frontend 개발 안내**  
Flutter 프로젝트는 mobile/입니다. 기본 실행 기기는 Android Studio의 **Medium Phone** 에뮬레이터입니다.  
Windows 도구 설치는 [SETUP_WINDOWS.md](file:///C:/Program%20Files/ONLYOFFICE/DesktopEditors/editors/web-apps/apps/documenteditor/main/SETUP_WINDOWS.md "file:///C:/Program%20Files/ONLYOFFICE/DesktopEditors/editors/web-apps/apps/documenteditor/main/SETUP_WINDOWS.md"), 공통 협업 규칙은 [CONTRIBUTING.md](file:///C:/Program%20Files/ONLYOFFICE/DesktopEditors/editors/web-apps/apps/documenteditor/main/CONTRIBUTING.md "file:///C:/Program%20Files/ONLYOFFICE/DesktopEditors/editors/web-apps/apps/documenteditor/main/CONTRIBUTING.md")를 확인합니다.  
백엔드와 DB 운영은 [백엔드 저장소](https://github.com/cycirental-team/cycirental-backend "https://github.com/cycirental-team/cycirental-backend")의 문서를 기준으로 합니다.  
## **현재 구현 범위**  
  
|  |  |  
| - | - |  
| **기능** |  **구현 상태** |  
| 물품 목록·수량 조회 |  실제 서버 API 연동 |  
| 가입·학번 로그인·로그아웃 |  실제 인증 API 연동 |  
| 관리자 권한 |  로그인 응답 isAdmin 기준 권한 분리 |  
| 비밀번호 초기화 |  관리자 확인·임시 비밀번호·변경 강제 |  
| 대여·승인·거절·취소 |  실제 서버 API 연동 |  
| 반납 요청·반납 완료 |  실제 서버 API 연동 |  
| 관리자 물품 등록·수정·삭제 |  실제 서버 API 연동 |  
| 공지 작성·수정·삭제·중요 지정 |  실제 서버 API 연동 |  
| 개인 알림 |  조회·읽음 처리 API 연동 |  
| 알림 숨김 |  SharedPreferences 계정별 로컬 저장 |  
| 실시간 알림 |  WebSocket 연결 및 자동 갱신 |  
| 관리자 웹 |  별도 저장소에서 구현 및 배포 |  
  
상세 API 계약은 [FRONTEND_API_HANDOFF.md](file:///C:/Program%20Files/ONLYOFFICE/DesktopEditors/editors/web-apps/apps/documenteditor/main/FRONTEND_API_HANDOFF.md "file:///C:/Program%20Files/ONLYOFFICE/DesktopEditors/editors/web-apps/apps/documenteditor/main/FRONTEND_API_HANDOFF.md")를 확인합니다.  
## **Android Studio Medium Phone 실행**  
1. IntelliJ에서 백엔드를 실행합니다. 기본 주소는 http://127.0.0.1:8080이며 /api/health가 응답하는지 확인합니다.  
2. Android Studio에서 저장소의 mobile 폴더를 엽니다.  
3. Device Manager에서 **Medium Phone**을 켭니다.  
4. 상단 Flutter 기기 선택에서도 Medium Phone을 선택하고 lib/main.dart를 Run합니다.  
5. 기본 테스트에서는 Additional run args의 이전 API_BASE_URL 또는 --dart-define-from-file 설정을 비워둡니다.  
공용 기본값은 http://10.0.2.2:8080입니다.  
Windows나 Chrome 선택은 Android 에뮬레이터 실행이 아닙니다. 10.0.2.2는 에뮬레이터가 개발 PC에 접근하는 주소이며, 다른 PC의 배포 서버를 의미하지 않습니다.  
기기 선택을 자동으로 고정하려면 Android Studio의 Terminal에서 mobile 기준으로 실행합니다.  
.\tool\run_medium_phone.cmd  
스크립트는 medium_phone AVD를 켜고 부팅을 기다린 뒤 해당 에뮬레이터의 기기 ID로 Flutter를 실행합니다.  
Medium Phone을 찾지 못하면 오류를 표시하며 Windows나 웹을 자동 선택하지 않습니다.  
AVD ID가 다른 팀원은 flutter emulators로 확인한 뒤 -EmulatorId 실제ID를 전달합니다.  
CMD 진입점은 이 실행 프로세스에만 PowerShell 실행 정책을 적용하므로 PC의 전역 정책을 바꾸지 않습니다.  
다른 서버를 일시 시험할 때는 다음 명령을 사용합니다.  
.\tool\run_medium_phone.cmd -ApiBaseUrl http://서버주소:포트  
Missing system image 또는 Cannot find AVD system path가 나오면 Device Manager에서 Medium Phone의 시스템 이미지를 설치된 Android 이미지로 맞춥니다.  
시스템 이미지가 없으면 SDK Manager에서 먼저 다운로드합니다.  
## **필요한 경우에만 로컬 주소 변경 / 실폰 테스트**  
6. 저장소의 mobile 폴더를 Flutter 프로젝트로 엽니다.  
7. mobile/config/local-api.json을 생성합니다.  
8. 실제 서버 주소는 이 로컬 파일에만 기록합니다.  
{"API_BASE_URL":"http://your-server-host:8081"}  
9. Run → Edit Configurations에서 Dart entrypoint를 lib/main.dart로 지정합니다.  
10. Additional run args에 다음 값을 넣습니다.  
\--dart-define-from-file=config/local-api.json  
11. 연결된 휴대폰을 선택하고 Run으로 실행합니다.  
주소 설정을 변경한 경우 Stop 후 다시 Run합니다. Hot reload만으로 빌드 설정을 바꾸지는 않습니다.  
터미널에서 같은 설정으로 실행할 때는 다음 명령을 사용합니다.  
flutter run --dart-define-from-file=config/local-api.json  
공용 기본 주소는 Android 에뮬레이터용 http://10.0.2.2:8080입니다.  
실제 휴대폰에는 접근 가능한 서버 주소를 지정해야 합니다.  
config/local-api.json은 Git 제외 파일입니다. 실제 IP·DB 비밀번호·DB 백업 파일은 코드 및 예시 문서에 넣지 않습니다.  
빌드된 앱에는 연결을 위해 서버 주소가 포함됩니다.  
## **로그인·회원가입·초기화**  
회원가입은 이름 / 학번 / 비밀번호 / 비밀번호 확인 / 전화번호 순으로 입력합니다. 요청에는 확인용 비밀번호를 보내지 않습니다.  
- 이름: 2\~30자  
- 일반 학번: 숫자 6\~12자리  
- 비밀번호: 8\~64자  
- 전화번호: 숫자 10\~11자리  
학번과 전화번호는 앞자리 0을 보존하는 문자열입니다.  
학번을 로그인 아이디로 사용하며 별도 아이디·이메일 입력과 아이디 찾기는 제거했습니다.  
새 계정은 학생 권한으로만 생성됩니다.  
예약 관리자 학번 001은 로그인·초기화 요청에서만 예외로 허용합니다. 일반 회원가입으로 만들 수 없으며 DB의 관리자 계정과 서버 인증 성공 응답이 필요합니다.  
앱에 고정 로그인 우회는 없습니다.  
### **비밀번호 초기화**  
초기화는 이름·학번으로 요청한 뒤 관리자가 학생증 등으로 본인을 확인해 처리합니다.  
이름·학번·전화번호 입력만으로 본인 인증을 완료한 것으로 보지 않습니다.  
계정이 없거나 정보가 달라도 요청 응답은 같은 202이며, 동일 계정의 대기 요청은 중복 생성하지 않습니다.  
관리자 승인 시 서버가 무작위 임시 비밀번호를 만들고 해시만 저장합니다.  
임시 비밀번호는 24시간 유효하며 관리자 화면에 한 번 표시하므로 본인에게 별도로 전달합니다.  
문자 발송·전화번호 인증은 연결하지 않았습니다.  
초기화 시 기존 세션을 폐기합니다.  
mustChangePassword=true로 로그인하면 홈 진입 전에 새 비밀번호 설정을 완료해야 합니다.  
변경 완료 시 기존 세션을 폐기하고 새 토큰을 발급합니다.  
일반 로그인 토큰은 7일 유효합니다.  
기존 토큰 방식의 POST /api/auth/password-reset은 410, /api/auth/find-id는 제거 상태입니다.  
### **인증 상태 관리**  
로그인 토큰은 현재 앱 메모리에 보관하므로 앱 재시작 시 다시 로그인합니다.  
기존 인증 처리에서는 보호 API의 401 응답을 확인하여 해당 토큰의 로그인 상태를 해제합니다.  
로그인 실패 401에는 이 동작을 적용하지 않습니다.  
서버 로그아웃 응답이 늦어도 앱은 즉시 로그아웃하며, 이전 토큰의 늦은 401은 새 로그인을 해제하지 않습니다.  
고정 학생·관리자 계정, 데모 체험 버튼, 자동 샘플 신청 생성은 제거했습니다.  
## **대여·반납 흐름**  
학생 대여 신청  
    ↓  
승인 대기  
    ↓  
관리자 승인  
    ↓  
대여 중  
    ↓  
학생 반납 요청  
    ↓  
관리자 실물 확인  
    ↓  
반납 완료  
- 거절은 1\~300자의 사유가 필요합니다.  
- 본인의 승인 대기 신청만 취소할 수 있습니다.  
- 동일 사용자의 동일 물품 중복 대기 신청을 제한합니다.  
- 승인 전에는 재고를 차감하지 않습니다.  
- 승인 시 서버에서 재고를 확인하고 차감합니다.  
- 반납 요청만으로 재고가 복구되지 않습니다.  
- 관리자 반납 완료 시 재고를 복구합니다.  
- 반납 예정일은 신청일 다음 날부터 최대 14일 이내입니다.  
- 승인되지 않은 신청의 만료는 서버 상태를 기준으로 확인합니다.  
학생과 관리자 모두 실제 서버 대여 API를 사용합니다.  
앱과 웹은 동일한 서버 데이터를 사용하며 조회 및 갱신 시 변경 결과를 확인할 수 있습니다.  
서버의 재고와 대여 상태를 기준으로 표시하고 임시 메모리 데이터로 서버 재고를 대체하지 않습니다.  
## **물품 관리**  
물품 목록 및 재고는 서버 API를 통해 조회합니다.  
관리자는 물품을 등록·수정·삭제할 수 있습니다.  
물품 등록 및 수정 시 물품명, 카테고리, 설명, 전체 수량 및 대여 가능 수량을 전달합니다.  
물품 변경 후 서버 응답을 반영합니다.  
대여 이력으로 인해 삭제가 제한된 물품은 서버 오류를 표시합니다.  
## **홈·공지·설정**  
학생 홈에서는 공지사항, 대여 현황, 내 대여 일정 및 물품 목록을 확인할 수 있습니다.  
중요 공지를 우선하여 표시합니다.  
공지사항은 서버에서 조회하며 관리자는 실제 API를 통해 등록·수정·삭제 및 중요 공지 지정 작업을 수행합니다.  
프로필과 설정에서는 사용자 정보, 앱 정보, 공지, 이용 안내 및 로그아웃 기능을 제공합니다.  
관리자 메뉴는 관리자 권한이 있는 계정에 표시됩니다.  
서버 기반 알림 수신 설정과 앱 종료 상태의 푸시 알림은 현재 지원하지 않습니다.  
## **개인 알림 및 WebSocket**  
### **개인 알림**  
- 개인 알림 조회  
- 개별 읽음 처리  
- 전체 읽음 처리  
- 미확인 알림 개수 표시  
- 개별 알림 숨김  
- 읽은 알림 일괄 숨김  
알림 읽음 상태는 서버에 반영합니다.  
알림 숨김 기록은 SharedPreferences를 사용하여 계정별로 기기에 저장합니다.  
알림 숨김은 서버 데이터 삭제를 의미하지 않습니다.  
### **WebSocket 연결**  
백엔드 주소에 따라 ws 또는 wss를 사용합니다.  
연결 경로는 /ws/notifications입니다.  
연결 시 Bearer Token을 인증 헤더에 포함합니다.  
서버에서 ready 또는 changed 메시지를 받으면 개인 알림 목록을 다시 조회합니다.  
연결에 실패하거나 종료되면 2초, 4초, 8초, 16초, 최대 30초 간격으로 재연결합니다.  
연결 타임아웃은 10초이며 WebSocket ping 간격은 20초입니다.  
로그아웃 및 상태 객체 종료 시 연결 타이머, 재연결 타이머, 스트림 구독 및 WebSocket을 정리합니다.  
이전 로그인 세션의 이벤트는 현재 세션에 반영하지 않습니다.  
## **검증**  
mobile 폴더에서 실행합니다.  
flutter pub get  
flutter analyze --no-fatal-infos  
flutter test  
필요한 경우 테스트를 순차 실행할 수 있습니다.  
flutter test --concurrency=1  
### **Medium Phone + 실제 로컬 백엔드 통합 검사**  
이 검사는 실제 앱 화면에서 가입·학번 로그인·물품 조회·로그아웃을 확인합니다.  
시험 계정을 생성하므로 원격 MariaDB 대신 별도의 일회용 H2 서버를 사용합니다.  
백엔드 폴더의 별도 Terminal에서 실행합니다.  
.\mvnw.cmd spring-boot:run '-Dspring-boot.run.arguments=--spring.profiles.active=default --server.port=18080 --spring.datasource.url=jdbc:h2:mem:emulator_test;MODE=MariaDB;DB_CLOSE_DELAY=-1'  
Medium Phone을 켜고 flutter devices의 실제 에뮬레이터 ID를 사용합니다.  
아래 ID는 예시입니다.  
flutter test integration_test/auth_backend_test.dart -d emulator-5554 --dart-define=API_BASE_URL=http://10.0.2.2:18080 --dart-define=RUN_BACKEND_INTEGRATION_TESTS=true  
시험용 주소는 이 명령의 빌드에만 적용되며 공용 기본값은 8080입니다.  
검사는 명시적으로 활성화하지 않으면 건너뛰고, 다른 호스트·포트이면 실패합니다.  
H2 서버를 종료하면 시험 계정이 사라집니다.  
별도 빌드 검사가 필요한 경우:  
flutter build apk --debug --dart-define-from-file=config/local-api.json  
### **웹·모바일 통합 검사**  
운영 웹사이트: [https://cycirental.kro.kr](https://cycirental.kro.kr/ "https://cycirental.kro.kr/")  
1. 학생 계정으로 모바일 앱에 로그인합니다.  
2. WebSocket 연결 및 ready 메시지를 확인합니다.  
3. 학생이 물품 대여를 신청합니다.  
4. 관리자 웹에서 대여 신청을 승인합니다.  
5. 앱의 changed 메시지 수신 및 알림 자동 갱신을 확인합니다.  
6. 학생이 앱에서 반납을 요청합니다.  
7. 관리자 웹에서 반납을 완료합니다.  
8. 앱의 알림, 대여 상태 및 서버 재고를 확인합니다.  
### **검증 기록**  
- 2026-11-03: Flutter 정적 검사 및 전체 테스트 43개 통과, Android 디버그 APK 빌드 성공.  
- 2026-11-04: Flutter 정적 검사 및 전체 테스트 45개 통과, Medium Phone과 H2 백엔드의 인증 통합 검사 및 Android 디버그 빌드 확인.  
- 2026-12-01: 실제 백엔드 API 연동, 웹 관리자 대여 승인, 모바일 WebSocket 알림 수신, 반납 요청·완료 및 재고 동기화 확인.  
### **추가 검증**  
- 서로 다른 계정 간 알림 숨김 기록 분리  
- 네트워크 연결 종료 후 자동 재연결  
- WebSocket 자원 해제 수정 후 실제 환경 재검증  
- 다른 개발 환경에서의 실행 및 통합 검증  
## **Git과 배포 구분**  
Frontend는 front/\* → front-dev → main 흐름을 사용합니다.  
Backend는 별도 저장소의 back/\* → back-dev → main 흐름을 사용합니다.  
Frontend의 main 병합은 앱 설치 및 배포를 대신하지 않습니다.  
웹 배포는 별도 [Web 저장소](https://github.com/jehyeog574/cycirental-web "https://github.com/jehyeog574/cycirental-web")에서 관리합니다.  
Git 업로드 및 병합은 [CONTRIBUTING.md](file:///C:/Program%20Files/ONLYOFFICE/DesktopEditors/editors/web-apps/apps/documenteditor/main/CONTRIBUTING.md "file:///C:/Program%20Files/ONLYOFFICE/DesktopEditors/editors/web-apps/apps/documenteditor/main/CONTRIBUTING.md")와 [RELEASE_PREPARATION.md](file:///C:/Program%20Files/ONLYOFFICE/DesktopEditors/editors/web-apps/apps/documenteditor/main/RELEASE_PREPARATION.md "file:///C:/Program%20Files/ONLYOFFICE/DesktopEditors/editors/web-apps/apps/documenteditor/main/RELEASE_PREPARATION.md")를 확인합니다.  
   
