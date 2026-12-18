# 🧳 TourWish – 여행 위시리스트 웹앱

## 1. 프로젝트 주제
- **API**: 공공데이터포털 [한국관광공사_국문 관광정보 서비스_GW](https://www.data.go.kr)
- **기획 의도**: 전국 관광지·축제·음식점·숙박 정보를 지역/분류/키워드로 탐색하고, 가고 싶은 곳을 찜하여 별점·메모와 함께 관리하는 개인 여행 위시리스트.

## 2. 기능 및 구성
| 구분 | 내용 |
|---|---|
| 회원가입 | 이메일(ID) · 비밀번호 · 이름 (Firebase Auth + Firestore `users`에 이름 저장) |
| 로그인/로그아웃 | Firebase Auth, 인증 상태에 따라 화면 자동 전환 |
| 탐색·필터 | 키워드 검색, 지역(17개 시도), 분류(관광지/축제/음식점 등) |
| 즐겨찾기 | ♥ 추가/삭제 → Firestore `users/{uid}/favorites` |
| 마이페이지 | 찜 목록 조회, 별점·한줄 메모 작성/수정, 삭제 |
| 기술 | Flutter Web, firebase_auth, cloud_firestore, http, GitHub Actions → GitHub Pages |

```
lib/
 ├ main.dart            # 초기화, 인증 상태 분기
 ├ auth_page.dart       # 로그인/회원가입
 ├ home_page.dart       # 탐색 탭, 마이페이지 탭
 ├ tour_api.dart        # TourAPI 호출/모델
 └ firebase_options.dart
```

## 3. 트러블 슈팅 (실제 겪은 내용으로 보완하세요)
- **API 인증키 이중 인코딩**: 인코딩 키를 `Uri.https` queryParameters에 넣으면 `%`가 다시 인코딩되어 SERVICE_KEY 오류 → *Decoding 키*를 사용해 해결.
- **CORS**: 브라우저에서 호출 시 차단되면 (응답 헤더 확인) 프록시 사용 또는 API 버전 변경 검토.
- **GitHub Pages 빈 화면**: `--base-href "/저장소이름/"` 누락 → 빌드 명령에 추가.
- **Firebase**: Authentication > 이메일/비밀번호 사용 설정, 승인된 도메인에 `사용자명.github.io` 추가, Firestore 규칙 배포.
- **혼합 콘텐츠**: 이미지 URL이 http → https로 치환.

## 4. 회고
(배운 점 / 개선하고 싶은 점 작성: 상세 페이지, 페이지네이션, 지도 연동 등)

## 실행/배포
```bash
flutter create . --platforms web
flutterfire configure            # firebase_options.dart 생성
flutter run -d chrome --dart-define=TOUR_API_KEY=디코딩키
```
GitHub → Settings → Secrets → `TOUR_API_KEY` 등록, Pages 소스를 `gh-pages` 브랜치로 설정.
