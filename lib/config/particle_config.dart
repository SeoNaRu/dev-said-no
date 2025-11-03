/// 파티클/텍스트 렌더링을 손쉽게 튜닝하기 위한 전역 설정값.
///
/// - step(샘플 간격)은 값이 작을수록 점이 촘촘해집니다(=개수 증가).
/// - sizeFactor는 점 반경 스케일로, 최종 점 크기 = step × sizeFactor 입니다.
/// - oversample은 텍스트를 오프스크린에서 더 높은 해상도로 그려 좌표를 뽑는 배율입니다.
///   값이 클수록 더 선명하지만 연산 비용이 늘어납니다.
class ParticleConfig {
  // 화면 폭이 작은/중간/큰 경우에 사용할 샘플 간격(px).
  // 권장 범위: 2.0(아주 촘촘) ~ 12.0(성긴 느낌)
  static double smallStep = 2.0;   // 모바일 세로 등 좁은 화면에서의 간격
  static double mediumStep = 4.0;  // 태블릿·작은 데스크톱
  static double largeStep = 6.0;   // 넓은 데스크톱

  // 점 크기 스케일. 최종 점 크기 = step × sizeFactor
  // 권장 범위: 0.4 ~ 1.2 (작을수록 얇은 느낌, 클수록 두꺼운 느낌)
  static double sizeFactor = 0.5;

  // 텍스트 라스터 선명도(오버샘플 배율). 값이 클수록 더 선명(계산량 증가)
  // 작은 화면일수록 계단현상 방지를 위해 다소 큰 값을 권장합니다.
  static double smallOversample = 3.5; // 모바일 등 작은 화면
  static double mediumOversample = 2.5; // 중간 화면
  static double largeOversample = 2.0; // 큰 화면

  // 파티클이 모였다가 재조립할 때 사용할 문구들.
  // textA: 초기 조립 텍스트, textB: 재조립 텍스트(탭 후 3초 경과)
  static String textA = 'DEV SAID NO';
  static String textB = 'WORKS';
}


