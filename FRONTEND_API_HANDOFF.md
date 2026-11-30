# **Frontend API 연결 현황과 계약**  
2026-12-01 기준 Flutter Frontend API 연결 현황입니다.  
인증, 물품, 대여·반납, 공지사항, 개인 알림 및 WebSocket을 실제 백엔드 API와 연결합니다.  
Backend API의 최종 기준은 [CYCIRENTAL Backend 저장소](https://github.com/cycirental-team/cycirental-backend "https://github.com/cycirental-team/cycirental-backend")의 Controller 및 DTO입니다.  
## **인증 API**  
  
|  |  |  |  
| - | - | - |  
| **작업** |  **API** |  **요청 / 응답** |  
| 가입 |  POST /api/auth/signup |  displayName, studentNumber, phoneNumber, password → 201 |  
| 로그인 |  POST /api/auth/login |  studentNumber, password → 사용자·토큰 → 200 |  
| 로그아웃 |  POST /api/auth/logout |  Bearer 토큰 → 204 |  
| 초기화 요청 |  POST /api/auth/password-reset/requests |  displayName, studentNumber → 202 |  
| 관리자 대기 목록 |  GET /api/admin/password-reset-requests |  Bearer 토큰 → 오래된 순 최대 100건 |  
| 관리자 초기화 |  POST /api/admin/password-reset-requests/{id}/approve |  identityConfirmed:true → temporaryPassword, expiresAt |  
| 관리자 거절 |  POST /api/admin/password-reset-requests/{id}/reject |  Bearer 토큰 → 200 |  
| 비밀번호 변경 |  POST /api/auth/password/change |  currentPassword, newPassword → 새 사용자·토큰 → 200 |  
  
### **인증 정책**  
- 이름은 2\~30자입니다.  
- 일반 학번은 숫자 6\~12자리입니다.  
- 비밀번호는 8\~64자입니다.  
- 전화번호는 숫자 10\~11자리입니다.  
- 학번과 전화번호는 문자열로 전달합니다.  
- 확인용 비밀번호는 요청에 포함하지 않습니다.  
- 새 계정은 학생 권한으로 생성합니다.  
- 학번을 로그인 아이디로 사용합니다.  
- 별도 아이디와 이메일은 사용하지 않습니다.  
예약 관리자 학번 001은 로그인·초기화 요청에서만 예외로 허용합니다.  
일반 회원가입으로 만들 수 없으며 실제 DB 관리자 계정 및 서버 인증이 필요합니다.  
비밀번호 초기화는 관리자 본인 확인 후 처리합니다.  
동일 계정의 대기 요청은 중복 생성하지 않으며 계정 존재 여부에 관계없이 초기화 요청 응답은 202입니다.  
임시 비밀번호는 24시간 유효합니다.  
초기화 시 기존 세션을 폐기하고 비밀번호 변경을 강제합니다.  
비밀번호 변경 완료 시 새 토큰을 발급합니다.  
일반 로그인 토큰은 7일 유효합니다.  
로그인 및 비밀번호 변경 응답 필드:  
- userId  
- loginId  
- displayName  
- accessToken  
- tokenType  
- isAdmin  
- studentNumber  
- mustChangePassword  
관리자 메뉴는 isAdmin을 기준으로 표시하며, 실제 권한 검증은 서버에서 수행합니다.  
전화번호는 가입 요청에 포함되지만 현재 로그인 응답에는 포함되지 않습니다.  
번호 인증·문자 발송·전화번호 수정 API는 미구현입니다.  
displayName은 API 필드명이며 기존 DB의 users.user_name에 대응합니다.  
### **연결 지점**  
- mobile/lib/auth_api.dart  
- mobile/lib/account_screens.dart  
- mobile/lib/recovery_screens.dart  
- mobile/lib/main.dart  
## **물품 API**  
  
|  |  |  |  |  
| - | - | - | - |  
| **작업** |  **메서드** |  **경로** |  **성공 응답** |  
| 목록 조회 |  GET |  /api/items |  200 |  
| 등록 |  POST |  /api/admin/items |  201 |  
| 수정 |  PUT |  /api/admin/items/{id} |  200 |  
| 삭제 |  DELETE |  /api/admin/items/{id} |  204 |  
  
### **등록 및 수정 요청**  
{  
  "name": "모니터",  
  "category": "전자기기",  
  "description": "보관 장소 및 물품 설명",  
  "totalQuantity": 30,  
  "availableQuantity": 30  
}  
응답의 주요 필드:  
- id  
- name  
- category  
- description  
- totalQuantity  
- availableQuantity  
관리자 물품 변경 요청에는 Bearer Token을 포함합니다.  
전체 수량 및 대여 가능 수량은 서버 데이터를 기준으로 관리합니다.  
대여 이력 등으로 삭제가 제한된 물품은 409 응답을 처리합니다.  
### **연결 지점**  
- mobile/lib/item_api.dart  
- mobile/lib/item_model.dart  
- mobile/lib/item_store.dart  
## **대여·반납 API**  
### **학생 API**  
  
|  |  |  |  |  
| - | - | - | - |  
| **작업** |  **메서드** |  **경로** |  **성공 응답** |  
| 대여 신청 |  POST |  /api/rentals |  201 |  
| 내 대여 조회 |  GET |  /api/rentals/me |  200 |  
| 신청 취소 |  POST |  /api/rentals/{id}/cancel |  200 |  
| 반납 요청 |  POST |  /api/rentals/{id}/return-request |  200 |  
  
대여 신청 요청:  
{  
  "itemId": 1,  
  "dueAt": "2026-12-10"  
}  
반납 예정일은 yyyy-MM-dd 형식으로 전달합니다.  
### **관리자 API**  
  
|  |  |  |  |  
| - | - | - | - |  
| **작업** |  **메서드** |  **경로** |  **성공 응답** |  
| 대여 목록 |  GET |  /api/admin/rentals |  200 |  
| 대여 승인 |  POST |  /api/admin/rentals/{id}/approve |  200 |  
| 대여 거절 |  POST |  /api/admin/rentals/{id}/reject |  200 |  
| 반납 완료 |  POST |  /api/admin/rentals/{id}/return |  200 |  
  
관리자 대여 목록 조회는 선택적으로 status 쿼리 파라미터를 전달할 수 있습니다.  
거절 요청:  
{  
  "reason": "대여 거절 사유"  
}  
대여 거절 사유는 1\~300자입니다.  
대여·반납 API에는 Bearer Token을 포함합니다.  
### **처리 정책**  
- 승인 전에는 재고를 차감하지 않습니다.  
- 승인 시 서버가 대여 가능 재고를 확인하고 차감합니다.  
- 학생 반납 요청만으로 재고를 복구하지 않습니다.  
- 관리자 반납 완료 시 재고를 복구합니다.  
- 학생은 자신의 승인 대기 신청만 취소할 수 있습니다.  
- 실제 상태 변경 및 권한 검증은 서버에서 수행합니다.  
- 서버 응답과 최신 조회 결과를 기준으로 앱 상태를 갱신합니다.  
### **연결 지점**  
- mobile/lib/auth_api.dart  
- mobile/lib/main.dart  
- 학생 및 관리자 대여·반납 관련 화면  
## **공지사항 API**  
  
|  |  |  |  |  
| - | - | - | - |  
| **작업** |  **메서드** |  **경로** |  **성공 응답** |  
| 목록 조회 |  GET |  /api/notices |  200 |  
| 상세 조회 |  GET |  /api/notices/{id} |  200 |  
| 등록 |  POST |  /api/admin/notices |  201 |  
| 수정 |  PUT |  /api/admin/notices/{id} |  200 |  
| 삭제 |  DELETE |  /api/admin/notices/{id} |  204 |  
  
### **등록 및 수정 요청**  
{  
  "title": "학과 물품 대여 안내",  
  "content": "공지사항 내용",  
  "important": true  
}  
### **응답 예시**  
{  
  "id": 1,  
  "title": "학과 물품 대여 안내",  
  "content": "공지사항 내용",  
  "important": true,  
  "createdAt": "2026-12-01T00:00:00Z",  
  "updatedAt": "2026-12-01T00:00:00Z"  
}  
서버 입력 제한:  
- 제목: 최대 200자  
- 내용: 최대 10,000자  
- 제목과 내용은 공백만으로 구성할 수 없습니다.  
Frontend 내부 모델의 body와 isImportant는 실제 API 요청에서 각각 content, important로 변환합니다.  
등록·수정·삭제에는 관리자 인증이 필요합니다.  
공지 목록은 중요 공지를 우선 표시합니다.  
### **연결 지점**  
- mobile/lib/notice_api.dart  
- mobile/lib/notice_store.dart  
## **개인 알림 API**  
  
|  |  |  |  |  
| - | - | - | - |  
| **작업** |  **메서드** |  **경로** |  **성공 응답** |  
| 알림 목록 조회 |  GET |  /api/notifications |  200 |  
| 읽음 처리 |  PATCH |  /api/notifications/{id}/read |  200 |  
  
두 API 모두 Bearer Token을 포함합니다.  
### **응답 예시**  
{  
  "id": 1,  
  "type": "알림 유형",  
  "message": "대여 관련 알림 메시지",  
  "rentalId": 1,  
  "createdAt": "2026-12-01T00:00:00Z",  
  "readAt": null  
}  
readAt이 null이면 읽지 않은 알림입니다.  
rentalId는 관련 대여 기록이 없는 경우 null일 수 있습니다.  
createdAt과 readAt은 날짜 및 시간으로 변환하여 표시합니다.  
### **알림 처리 정책**  
- 개인 알림 조회 범위는 로그인한 계정을 기준으로 합니다.  
- 개별 읽음 처리는 실제 서버에 반영합니다.  
- 전체 읽음은 개별 읽음 API를 반복 호출합니다.  
- 개별 숨김 및 읽은 알림 일괄 숨김은 로컬에서 처리합니다.  
- 숨김 기록은 SharedPreferences에 계정별로 저장합니다.  
- 알림 숨김은 서버 삭제가 아닙니다.  
- 서버 기반 알림 삭제 API는 현재 연결하지 않습니다.  
### **연결 지점**  
- mobile/lib/notification_api.dart  
- mobile/lib/notification_store.dart  
- mobile/lib/main.dart  
## **WebSocket 실시간 알림**  
### **연결 계약**  
  
|  |  |  
| - | - |  
| **항목** |  **내용** |  
| 경로 |  /ws/notifications |  
| 프로토콜 |  ws 또는 wss |  
| 인증 |  Authorization: Bearer 토큰 |  
| 연결 완료 메시지 |  ready |  
| 알림 변경 메시지 |  changed |  
  
HTTP 서버 주소는 ws, HTTPS 서버 주소는 wss로 변환합니다.  
서버의 WebSocket 메시지는 알림 변경을 알리는 신호입니다.  
ready 또는 changed 수신 시 /api/notifications를 다시 호출하여 최신 알림 목록을 조회합니다.  
### **연결 관리**  
- 연결 타임아웃: 10초  
- Ping 간격: 20초  
- 재연결 간격: 2초 → 4초 → 8초 → 16초 → 최대 30초  
- 로그아웃 시 기존 연결 종료  
- 상태 객체 종료 시 타이머 및 스트림 구독 정리  
- 이전 세션의 이벤트 및 늦은 응답 무시  
앱 종료 상태에서 알림을 전달하는 푸시 서비스는 구현 범위에 포함하지 않습니다.  
## **공통 오류 처리**  
  
|  |  |  
| - | - |  
| **HTTP 상태** |  **의미** |  
| 400 |  잘못된 요청 또는 입력값 |  
| 401 |  인증 실패 또는 만료 |  
| 403 |  권한 부족 |  
| 404 |  대상 데이터 없음 |  
| 409 |  중복 요청 또는 상태 충돌 |  
| 500 이상 |  서버 처리 오류 |  
  
API별 응답 상태를 확인하고 사용자에게 처리 실패를 안내합니다.  
서버 성공 응답을 확인하지 않은 작업을 성공으로 처리하지 않습니다.  
## **서버 주소 설정**  
공용 기본 주소:  
http://10.0.2.2:8080  
다른 서버를 사용할 경우:  
flutter run --dart-define=API_BASE_URL=http://서버주소:포트  
또는 Git 제외 파일인 mobile/config/local-api.json을 사용합니다.  
{"API_BASE_URL":"http://your-server-host:8081"}  
실행 인자:  
\--dart-define-from-file=config/local-api.json  
## **관련 Backend PR**  
- [PR #24 — 반납 요청 및 반납 완료](https://github.com/cycirental-team/cycirental-backend/pull/24 "https://github.com/cycirental-team/cycirental-backend/pull/24")  
- [PR #25 — 공지사항 관리](https://github.com/cycirental-team/cycirental-backend/pull/25 "https://github.com/cycirental-team/cycirental-backend/pull/25")  
- [PR #26 — 개인 알림 및 WebSocket](https://github.com/cycirental-team/cycirental-backend/pull/26 "https://github.com/cycirental-team/cycirental-backend/pull/26")  
## **통합 검증**  
실제 백엔드 및 웹 애플리케이션과 다음 흐름을 확인했습니다.  
- 웹 관리자 대여 승인  
- 모바일 WebSocket 변경 이벤트 수신  
- 개인 알림 자동 갱신  
- 모바일 반납 요청  
- 웹 관리자 반납 완료  
- 재고 동기화  
추가 확인이 필요한 항목:  
- 계정별 로컬 알림 숨김 기록 분리  
- 네트워크 재연결  
- 연결 자원 해제 수정 후 실제 환경 재검증  
API 계약 변경 시 Frontend와 Backend 담당자 모두에게 공유합니다.  
   
