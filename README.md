# dev-said-no

Flutter Web 실험용 인터랙션 갤러리. 텍스트 기반 파티클 애니메이션을 시작점으로, 페이지 단위로 인터랙션을 확장합니다.

## 폴더 구조와 역할

- `lib/main.dart`
  - 앱 진입점. 최소화되어 있으며 `runApp(const App())`만 수행합니다.

- `lib/app.dart`
  - 공통 MaterialApp 설정(테마/라우팅 진입)과 홈 위젯(`HomePager`)을 제공합니다.

- `lib/pages/`
  - 화면 단위(페이지) 모음.
  - `home_pager.dart`: PageView + NavigationBar 기반의 페이징 셸. 각 페이지를 탭으로 전환.
  - `particle_text_page.dart`: 텍스트를 점 좌표로 변환해 파티클로 렌더링하고, 탭 시 흩어졌다가 재조립되는 메인 데모.

- `lib/models/`
  - 상태/데이터 모델.
  - `particle.dart`: 파티클 상태(`position`, `velocity`, `target`, `size`, `color`)와 `update()` 로직, `ParticleState` 정의.

- `lib/painters/`
  - 캔버스 렌더러.
  - `particle_painter.dart`: 파티클 리스트를 점으로 그리는 `CustomPainter`.

- `lib/utils/`
  - 범용 유틸리티/헬퍼.
  - `text_points.dart`: `TextPainter → ui.Image → ByteData` 파이프라인으로 텍스트 픽셀을 스캔해 좌표(List<Offset>)를 생성.

## 개발/실행

```bash
flutter pub get
flutter run -d chrome --web-port 8081
```

- 창 크기 변경 시 텍스트를 재계산해 항상 중앙 정렬됩니다.
- 화면을 탭하면 파티클이 흩어졌다가 3초 뒤 다른 단어로 재조립됩니다.

## 커스터마이징 포인트
- 점 밀도: `lib/pages/particle_text_page.dart` → `_prepare()`의 `step`
- 점 크기: 파티클 생성/업데이트 시 `size = step * 0.8`
- 선명도(오버샘플): `_prepare()`의 `oversample`
- 문구 교체: `_pointsA`, `_pointsB` 생성 시 텍스트 변경
