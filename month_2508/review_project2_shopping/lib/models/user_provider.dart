// ============================================================================
// File: models/user_provider.dart
// 역할(Role): 사용자 프로필(UserProfile) 상태 전역 관리 (로드/갱신/누적금액 반영)
// 중요도(Importance): ★★★★☆ (주문 시 구매자 정보/할인/배송비 계산 근거)
// 흐름(Flow): load(1회) -> updateProfile / addSpent -> 저장(UserProfile.save) -> notify
// 설계 메모:
//   - 누적 금액 증가(addSpent) 후 즉시 등급/할인/배송비 재계산 (getter 기반 자동 반영)
//   - 장차 비동기 서버 동기화 필요 시 optimistic 업데이트 패턴 도입 고려
// ============================================================================
import 'package:flutter/material.dart';
import 'user_profile.dart';

class UserProvider extends ChangeNotifier {
  UserProfile _profile = UserProfile(); // 내부 프로필 인스턴스
  bool _loaded = false; // 1회 로드 플래그

  UserProfile get profile => _profile; // 읽기 전용 프로필
  bool get isLoaded => _loaded; // 로딩 여부

  // 최초 1회 로드 (중복 호출 방지)
  Future<void> load() async {
    if (_loaded) return;
    _profile = await UserProfile.load();
    _loaded = true;
    notifyListeners();
  }

  // 프로필 정보 갱신 (이름/전화/주소)
  Future<void> updateProfile({
    required String name,
    required String phone,
    required String address,
  }) async {
    _profile
      ..name = name
      ..phone = phone
      ..address = address;
    await UserProfile.save(_profile);
    notifyListeners();
  }

  // 누적 결제 금액 증가 -> 등급/할인/배송비는 getter 로 자동 변경
  Future<void> addSpent(int amount) async {
    _profile.cumulativeSpent += amount;
    await UserProfile.save(_profile);
    notifyListeners();
  }

  // 전체 초기화 (개발/테스트용)
  void resetProfile() {
    _profile = UserProfile();
    UserProfile.save(_profile);
    notifyListeners();
  }
}
