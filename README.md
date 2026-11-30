# **CYCIRENTAL Frontend**  
학과에서 보유하고 있는 대여 물품을 모바일에서 조회하고, 대여 신청 및 반납, 자신의 대여 현황을 관리할 수 있도록 개발하는 **CYCIRENTAL 모바일 앱의 Frontend 저장소**입니다.  
Frontend는 **Flutter / Dart / Material 3**를 사용합니다.  
## **저장소**  
- **Frontend:** 현재 저장소  
- **Backend:** [CYCIRENTAL Backend](https://github.com/cycirental-team/cycirental-backend "https://github.com/cycirental-team/cycirental-backend")  
- **Web:** [CYCIRENTAL Web](https://github.com/jehyeog574/cycirental-web "https://github.com/jehyeog574/cycirental-web")  
Frontend, Backend, Web은 별도의 저장소에서 관리하며 REST API와 WebSocket을 통해 연동합니다.  
운영 웹사이트: [cycirental.kro.kr](https://cycirental.kro.kr/ "https://cycirental.kro.kr/")  
## **Frontend 담당 범위**  
이 저장소에서는 모바일 애플리케이션의 화면 및 사용자 기능을 개발합니다.  
주요 범위는 다음과 같습니다.  
- 로그인 / 회원가입  
- 사용자 인증 및 관리자 권한 분리  
- 홈 화면  
- 공지사항  
- 대여 물품 목록 및 검색  
- 물품 상세 정보  
- 대여 신청 및 취소  
- 내 대여 현황  
- 반납 요청 및 반납 완료  
- 관리자 대여 승인 및 거절  
- 관리자 물품 등록·수정·삭제  
- 관리자 공지사항 관리  
- 관리자 비밀번호 초기화 요청 처리  
- 개인 알림 및 읽음 처리  
- WebSocket 실시간 알림  
- 사용자 설정  
- Backend API 연동  
- 전체 UI / UX  
Backend API, Database 및 서버 관련 내용은 [Backend 저장소](https://github.com/cycirental-team/cycirental-backend "https://github.com/cycirental-team/cycirental-backend")에서 관리합니다.  
웹 애플리케이션은 별도의 Web 저장소에서 관리합니다.  
## **개발 환경**  
  
|  |  |  
| - | - |  
| **구분** |  **사용 기술** |  
| Framework |  Flutter |  
| Language |  Dart |  
| UI |  Material 3 |  
| IDE |  Android Studio / VS Code |  
| Target |  Android |  
| 통신 |  REST API / WebSocket |  
| 로컬 저장 |  SharedPreferences |  
  
Flutter 프로젝트는 저장소의 mobile 폴더에 있습니다.  
cycirental  
├─ mobile  
│  ├─ android  
│  ├─ lib  
│  ├─ test  
│  ├─ README.md  
│  └─ pubspec.yaml  
│  
├─ README.md  
├─ DEVELOPMENT.md  
├─ SETUP_WINDOWS.md  
├─ CONTRIBUTING.md  
└─ TEAM.md  
## **프로젝트 실행**  
### **1. 저장소 받기**  
Windows에서는 한글이나 OneDrive가 포함되지 않은 짧은 영문 경로 사용을 권장합니다.  
C:\dev\cycirentalgit clone https://github.com/jinwook0308/cycirental.git C:\dev\cycirental  
cd C:\dev\cycirental  
### **2. Flutter 패키지 설치**  
cd mobile  
flutter pub get  
### **3. 앱 실행**  
로컬 백엔드를 8080으로 실행한 뒤 Medium Phone으로 앱을 켭니다.  
아래 스크립트는 해당 에뮬레이터를 자동 선택합니다.  
flutter devices  
.\tool\run_medium_phone.cmd  
Android Studio를 사용하는 경우 저장소 전체가 아니라 다음 폴더를 Flutter 프로젝트로 엽니다.  
cycirental\mobile  
Android Studio의 Device Manager에서 Medium Phone을 켜고 상단 기기 선택을 Medium Phone으로 지정해 Run해도 됩니다.  
기본 API 주소는 http://10.0.2.2:8080이며, 다른 주소가 필요할 때만 로컬 실행 설정을 사용합니다.  
자세한 실행 방법은 [개발 안내](file:///C:/Program%20Files/ONLYOFFICE/DesktopEditors/editors/web-apps/apps/documenteditor/main/DEVELOPMENT.md#android-studio-medium-phone-%EC%8B%A4%ED%96%89 "file:///C:/Program%20Files/ONLYOFFICE/DesktopEditors/editors/web-apps/apps/documenteditor/main/DEVELOPMENT.md#android-studio-medium-phone-%EC%8B%A4%ED%96%89")를 확인합니다.  
## **개발 환경 확인**  
flutter doctor -v  
flutter devices  
자세한 설정 방법은 다음 문서를 참고합니다.  
- [Windows 개발 환경 설정](file:///C:/Program%20Files/ONLYOFFICE/DesktopEditors/editors/web-apps/apps/documenteditor/main/SETUP_WINDOWS.md "file:///C:/Program%20Files/ONLYOFFICE/DesktopEditors/editors/web-apps/apps/documenteditor/main/SETUP_WINDOWS.md")  
- [Frontend 개발 안내](file:///C:/Program%20Files/ONLYOFFICE/DesktopEditors/editors/web-apps/apps/documenteditor/main/DEVELOPMENT.md "file:///C:/Program%20Files/ONLYOFFICE/DesktopEditors/editors/web-apps/apps/documenteditor/main/DEVELOPMENT.md")  
- [Git 업로드 전 준비](file:///C:/Program%20Files/ONLYOFFICE/DesktopEditors/editors/web-apps/apps/documenteditor/main/RELEASE_PREPARATION.md "file:///C:/Program%20Files/ONLYOFFICE/DesktopEditors/editors/web-apps/apps/documenteditor/main/RELEASE_PREPARATION.md")  
- [모바일 앱 실행 안내](file:///C:/Program%20Files/ONLYOFFICE/DesktopEditors/editors/web-apps/apps/documenteditor/main/mobile/README.md "file:///C:/Program%20Files/ONLYOFFICE/DesktopEditors/editors/web-apps/apps/documenteditor/main/mobile/README.md")  
## **테스트 및 확인**  
작업 후 가능한 범위에서 다음 명령으로 오류를 확인합니다.  
cd mobile  
flutter pub get  
flutter analyze --no-fatal-infos  
flutter test  
flutter build apk --debug  
Merge 전에는 최소한 수정한 기능이 실제 앱에서 정상적으로 동작하는지 확인합니다.  
Frontend와 Backend가 연결되는 기능은 실제 서버와의 API 연동까지 확인합니다.  
## **학생 화면**  
학생은 **홈 / 물품 / 내 대여 / 설정** 4개 하단 메뉴를 사용합니다.  
알림은 상단 종 버튼에서 확인합니다.  
- **홈:** 승인 대기·대여 중·반납 임박 건수와 가까운 반납일을 표시합니다.  
- **상태 카드:** 승인 대기는 신청 내역, 대여 중·반납 임박은 대여 중 내역으로 이동합니다.  
- **물품:** 이름·카테고리·보관 장소 검색, 대여 가능 필터, 검색어 지우기, 당겨 새로고침을 지원합니다.  
- **상세:** 물품 설명·수량·보관 장소·반납 예정일을 표시하고 대여 신청을 지원합니다.  
- **내 대여:** 신청·대여 중·완료 내역을 구분하고 상태에 따라 취소·반납 요청 버튼을 표시합니다.  
- **반납:** 학생이 반납을 요청하면 관리자 확인 대기 상태로 변경됩니다.  
- **공지사항:** 서버에 등록된 공지사항을 조회하고 중요 공지를 구분하여 표시합니다.  
- **개인 알림:** 서버에서 생성된 개인 알림을 조회하고 읽음 처리할 수 있습니다.  
- **설정:** 계정 정보 및 앱 설정을 관리합니다.  
학생의 대여 신청·내 대여 조회·신청 취소·반납 요청은 실제 서버에서 처리합니다.  
대여 및 반납 처리 결과는 **내 대여**에서 확인할 수 있습니다.  
## **관리자 전용 화면**  
서버의 isAdmin=true 응답으로 로그인한 관리자는 학생 홈을 거치지 않고 관리자 홈으로 진입합니다.  
임시 비밀번호 사용 중에는 권한과 관계없이 비밀번호 변경을 먼저 완료해야 합니다.  
### **관리자 홈**  
- 운영 현황  
- 최근 대기 신청  
- 승인 대기 및 반납 요청 건수  
- 비밀번호 초기화 요청 현황  
- 빠른 관리  
- 대여 현황 요약  
### **관리자 메뉴**  
관리자는 다음 5개 하단 메뉴를 사용합니다.  
- 현황  
- 물품 관리  
- 대여 승인  
- 반납 관리  
- 공지 관리  
### **대여 및 반납 관리**  
- 실제 서버 대여 목록 조회  
- 학생 이름 및 학번 표시  
- 대여 상태별 목록 및 필터  
- 대여 신청 승인  
- 거절 사유 입력 및 대여 신청 거절  
- 학생 반납 요청 조회  
- 관리자 반납 완료 처리  
- 대여·반납 상태에 따른 서버 재고 동기화  
### **물품 관리**  
- 실제 서버 물품 목록 조회  
- 물품명·카테고리·보관 장소 검색  
- 대여 가능 여부 필터  
- 물품 등록·수정·삭제  
- 전체 수량 및 대여 가능 수량 관리  
- 조회 중·조회 실패·빈 결과 구분  
### **공지 관리**  
- 공지사항 조회  
- 공지사항 등록  
- 공지사항 수정  
- 공지사항 삭제  
- 중요 공지 지정  
### **계정 지원**  
- 비밀번호 초기화 요청 조회  
- 초기화 요청 승인 및 거절  
- 임시 비밀번호 발급  
- 발급된 비밀번호 복사  
- 관리자 정보 확인 및 로그아웃  
관리자 대여 목록, 승인·거절, 반납 처리, 물품 관리 및 공지 관리는 실제 백엔드 API를 사용합니다.  
## **개인 알림**  
개인 알림은 로그인한 계정을 기준으로 서버에서 조회합니다.  
### **알림 기능**  
- 개인 알림 목록 조회  
- 읽지 않은 알림 개수 표시  
- 개별 알림 읽음 처리  
- 전체 알림 읽음 처리  
- 개별 알림 숨김  
- 읽은 알림 일괄 숨김  
- 계정별 알림 숨김 기록 저장  
알림 숨김 기록은 SharedPreferences를 사용하여 기기 내부에 계정별로 저장합니다.  
알림 숨김은 서버의 알림 데이터를 삭제하는 기능이 아닙니다.  
### **WebSocket 실시간 알림**  
- Bearer Token 기반 연결 인증  
- 서버의 ready 및 changed 메시지 처리  
- 알림 변경 이벤트 수신 시 목록 자동 갱신  
- 미확인 알림 개수 자동 갱신  
- 연결 실패 및 종료 시 자동 재연결  
- 연결 타임아웃 처리  
- 로그아웃 및 상태 객체 종료 시 연결 자원 해제  
앱이 실행 중일 때 서버의 알림 변경 이벤트를 수신합니다.  
앱이 종료된 상태에서의 푸시 알림 및 서버 기반 알림 수신 설정은 현재 지원하지 않습니다.  
## **Backend 연동**  
Backend는 별도 저장소에서 개발합니다.  
- [CYCIRENTAL Backend](https://github.com/cycirental-team/cycirental-backend "https://github.com/cycirental-team/cycirental-backend")  
로컬 Backend의 기본 개발 포트는 8080입니다.  
Android Emulator에서 개발 PC에서 실행 중인 Backend에 접근할 경우:  
http://10.0.2.2:8080  
을 사용합니다.  
Android Emulator에서 127.0.0.1 또는 localhost는 개발 PC가 아닌 Emulator 자신을 가리킵니다.  
기본 주소는 에뮬레이터용 http://10.0.2.2:8080입니다.  
팀 서버 주소는 Git에서 제외한 로컬 설정 파일로 전달합니다.  
다른 서버를 사용하려면 실행할 때 Backend 기본 주소를 전달합니다.  
flutter run --dart-define=API_BASE_URL=http://서버주소:포트  
### **대여 및 반납 API**  
  
|  |  |  |  
| - | - | - |  
| **메서드** |  **경로** |  **기능** |  
| POST |  /api/rentals |  대여 신청 |  
| GET |  /api/rentals/me |  내 대여 내역 조회 |  
| POST |  /api/rentals/{id}/cancel |  대여 신청 취소 |  
| POST |  /api/rentals/{id}/return-request |  학생 반납 요청 |  
| GET |  /api/admin/rentals |  관리자 대여 목록 조회 |  
| POST |  /api/admin/rentals/{id}/approve |  대여 승인 |  
| POST |  /api/admin/rentals/{id}/reject |  대여 거절 |  
| POST |  /api/admin/rentals/{id}/return |  반납 완료 |  
  
### **물품 관리 API**  
  
|  |  |  |  
| - | - | - |  
| **메서드** |  **경로** |  **기능** |  
| GET |  /api/items |  물품 목록 조회 |  
| POST |  /api/admin/items |  물품 등록 |  
| PUT |  /api/admin/items/{id} |  물품 수정 |  
| DELETE |  /api/admin/items/{id} |  물품 삭제 |  
  
### **공지사항 API**  
  
|  |  |  |  
| - | - | - |  
| **메서드** |  **경로** |  **기능** |  
| GET |  /api/notices |  공지사항 목록 조회 |  
| GET |  /api/notices/{id} |  공지사항 상세 조회 |  
| POST |  /api/admin/notices |  공지사항 등록 |  
| PUT |  /api/admin/notices/{id} |  공지사항 수정 |  
| DELETE |  /api/admin/notices/{id} |  공지사항 삭제 |  
  
### **개인 알림 API**  
  
|  |  |  |  
| - | - | - |  
| **메서드** |  **경로** |  **기능** |  
| GET |  /api/notifications |  개인 알림 조회 |  
| PATCH |  /api/notifications/{id}/read |  알림 읽음 처리 |  
| WebSocket |  /ws/notifications |  실시간 알림 변경 이벤트 |  
  
전체 읽음 처리는 개별 알림 읽음 API를 이용합니다.  
### **실폰 테스트**  
Android Studio 실폰 테스트 시 mobile 프로젝트의 Run 설정 → Additional run args에 다음 값을 지정합니다.  
\--dart-define-from-file=config/local-api.json  
로컬 설정 파일 형식과 전체 절차는 [DEVELOPMENT.md](file:///C:/Program%20Files/ONLYOFFICE/DesktopEditors/editors/web-apps/apps/documenteditor/main/DEVELOPMENT.md#android-studio-%EC%8B%A4%ED%8F%B0-%ED%85%8C%EC%8A%A4%ED%8A%B8 "file:///C:/Program%20Files/ONLYOFFICE/DesktopEditors/editors/web-apps/apps/documenteditor/main/DEVELOPMENT.md#android-studio-%EC%8B%A4%ED%8F%B0-%ED%85%8C%EC%8A%A4%ED%8A%B8")를 확인합니다.  
APK 별도 설치 없이 휴대폰을 선택하고 Run으로 실행할 수 있습니다.  
실제 서버 및 Backend 실행 방법은 Backend 저장소의 README를 기준으로 합니다.  
## **Web 연동**  
모바일 앱과 웹 애플리케이션은 동일한 백엔드 API를 사용합니다.  
- 운영 웹사이트: [cycirental.kro.kr](https://cycirental.kro.kr/ "https://cycirental.kro.kr/")  
- 웹 저장소: [cycirental-web](https://github.com/jehyeog574/cycirental-web "https://github.com/jehyeog574/cycirental-web")  
웹 애플리케이션은 모바일 앱과 별도로 관리하며, 다음 기능의 서버 데이터를 공유합니다.  
- 사용자 인증  
- 대여 신청 및 승인·거절  
- 반납 요청 및 반납 완료  
- 물품 목록 및 재고  
- 공지사항  
- 개인 알림 및 읽음 상태  
웹에서 대여를 승인하면 모바일 앱에서 WebSocket 이벤트를 수신하여 개인 알림을 갱신합니다.  
기기 내부에 저장되는 알림 숨김 기록은 웹과 공유하지 않습니다.  
## **통합 검증 현황**  
### **확인 완료**  
- Flutter Analyze 및 Test 실행  
- 실제 백엔드 API 연동  
- 관리자 웹 대여 승인  
- 모바일 앱 WebSocket 이벤트 수신  
- 모바일 앱 개인 알림 자동 갱신  
- 모바일 앱 반납 요청  
- 관리자 웹 반납 완료  
- 반납 완료 후 재고 동기화  
### **추가 확인 사항**  
- 서로 다른 계정 간 알림 숨김 기록 분리  
- 네트워크 연결 해제 후 WebSocket 자동 재연결  
- 연결 자원 해제 수정 후 실제 환경 재검증  
- 다른 개발 환경에서의 실행 및 통합 검증  
# **GitHub 작업 흐름**  
Frontend는 다음 브랜치 흐름을 사용합니다.  
front/\*  
   ↓  
front-dev  
   ↓  
main  
### **main**  
실행 및 제출 기준이 되는 안정화 브랜치입니다.  
- 직접 기능 개발하지 않습니다.  
- 검토 및 통합이 완료된 front-dev만 반영합니다.  
### **front-dev**  
Frontend 통합 브랜치입니다.  
- Frontend 기능을 통합합니다.  
- Frontend 기능 브랜치는 front-dev를 기준으로 생성합니다.  
- 기능 간 연결 및 충돌 여부를 확인합니다.  
### **front/\***  
Frontend 기능 및 작업용 브랜치입니다.  
예시:  
front/auth  
front/home  
front/items  
front/rental  
front/settings  
front/docs-refactor  
Commit, Pull Request, Code Review, Merge 등 자세한 공통 규칙은 [협업 규칙](file:///C:/Program%20Files/ONLYOFFICE/DesktopEditors/editors/web-apps/apps/documenteditor/main/CONTRIBUTING.md "file:///C:/Program%20Files/ONLYOFFICE/DesktopEditors/editors/web-apps/apps/documenteditor/main/CONTRIBUTING.md")을 기준으로 합니다.  
## **관련 문서**  
- [모바일 앱 실행 안내](file:///C:/Program%20Files/ONLYOFFICE/DesktopEditors/editors/web-apps/apps/documenteditor/main/mobile/README.md "file:///C:/Program%20Files/ONLYOFFICE/DesktopEditors/editors/web-apps/apps/documenteditor/main/mobile/README.md")  
- [Windows 개발 환경 설정](file:///C:/Program%20Files/ONLYOFFICE/DesktopEditors/editors/web-apps/apps/documenteditor/main/SETUP_WINDOWS.md "file:///C:/Program%20Files/ONLYOFFICE/DesktopEditors/editors/web-apps/apps/documenteditor/main/SETUP_WINDOWS.md")  
- [Frontend 개발 안내](file:///C:/Program%20Files/ONLYOFFICE/DesktopEditors/editors/web-apps/apps/documenteditor/main/DEVELOPMENT.md "file:///C:/Program%20Files/ONLYOFFICE/DesktopEditors/editors/web-apps/apps/documenteditor/main/DEVELOPMENT.md")  
- [Frontend API 연동 계약](file:///C:/Program%20Files/ONLYOFFICE/DesktopEditors/editors/web-apps/apps/documenteditor/main/FRONTEND_API_HANDOFF.md "file:///C:/Program%20Files/ONLYOFFICE/DesktopEditors/editors/web-apps/apps/documenteditor/main/FRONTEND_API_HANDOFF.md")  
- [공통 협업 규칙](file:///C:/Program%20Files/ONLYOFFICE/DesktopEditors/editors/web-apps/apps/documenteditor/main/CONTRIBUTING.md "file:///C:/Program%20Files/ONLYOFFICE/DesktopEditors/editors/web-apps/apps/documenteditor/main/CONTRIBUTING.md")  
- [팀원 역할 및 담당](file:///C:/Program%20Files/ONLYOFFICE/DesktopEditors/editors/web-apps/apps/documenteditor/main/TEAM.md "file:///C:/Program%20Files/ONLYOFFICE/DesktopEditors/editors/web-apps/apps/documenteditor/main/TEAM.md")  
- [Backend 저장소](https://github.com/cycirental-team/cycirental-backend "https://github.com/cycirental-team/cycirental-backend")  
- [Web 저장소](https://github.com/jehyeog574/cycirental-web "https://github.com/jehyeog574/cycirental-web")  
## **문서 관리**  
프로젝트 구조 또는 작업 방식이 변경된 경우 관련 문서도 함께 수정합니다.  
- Frontend 사용 및 구조 → README.md  
- Frontend 개발 세부 내용 → DEVELOPMENT.md  
- 모바일 앱 실행 및 구현 범위 → mobile/README.md  
- Windows 개발 환경 → SETUP_WINDOWS.md  
- Git / GitHub 협업 규칙 → CONTRIBUTING.md  
- 팀원 역할 및 담당 → TEAM.md  
- Backend / Database / 서버 / 배포 → Backend 저장소  
- 웹 애플리케이션 개발 및 배포 → Web 저장소  
Frontend와 관련 없는 Backend 및 Web 운영 내용을 이 README에 중복 작성하지 않습니다.  
## **확인 기록**  
- 2026-09-30 김명숙 - CYCIRENTAL Frontend 셋업 검사 완료  
- 2026-12-01 문제혁 - 대여·반납·물품·공지사항·개인 알림 API 연동 및 웹·모바일 통합 검증  
   
