// ============================================================================
// File: models/user_profile.dart
// 역할(Role): 사용자 프로필 + 누적 결제 금액 기반 등급/할인/배송비 정책 데이터
// 중요도(Importance): ★★★★☆ (주문 결제 금액 계산/등급 정책 핵심)
// 흐름(Flow): 필드 -> tier/discount/shipping 계산 -> 직렬화 -> load/save
// 설계 메모:
//   - 등급 임계값/할인율/배송비 하드코딩 (추후 원격 설정/서버 연동 가능)
//   - isComplete 로 주문 시 필수 정보 검증 단순화
// ============================================================================
import 'dart:convert';
import 'package:review_project2_shopping/utils/shared_prefs_util.dart';

enum UserTier { bronze, silver, gold }

class UserProfile {
  String? name; // 사용자 이름
  String? phone; // 연락처
  String? address; // 기본 배송지
  int cumulativeSpent; // 누적 결제 금액

  UserProfile({this.name, this.phone, this.address, this.cumulativeSpent = 0});

  // 필수 필드 충족 여부
  bool get isComplete =>
      (name != null && name!.trim().isNotEmpty) &&
      (phone != null && phone!.trim().isNotEmpty) &&
      (address != null && address!.trim().isNotEmpty);

  // 등급 산정 (임계값)
  UserTier get tier {
    if (cumulativeSpent >= 300000) return UserTier.gold;
    if (cumulativeSpent >= 100000) return UserTier.silver;
    return UserTier.bronze;
  }

  // 등급별 할인율
  double get discountRate {
    switch (tier) {
      case UserTier.gold:
        return 0.10; // 10%
      case UserTier.silver:
        return 0.05; // 5%
      case UserTier.bronze:
      default:
        return 0.0; // 0%
    }
  }

  // 등급별 배송비
  int get shippingFee {
    switch (tier) {
      case UserTier.gold:
        return 0;
      case UserTier.silver:
        return 2000;
      case UserTier.bronze:
      default:
        return 3000;
    }
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'phone': phone,
    'address': address,
    'cumulativeSpent': cumulativeSpent,
  };

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
    name: json['name'],
    phone: json['phone'],
    address: json['address'],
    cumulativeSpent: json['cumulativeSpent'] ?? 0,
  );

  static const _storageKey = 'user_profile';

  // 저장된 프로필 로드 (없으면 기본 인스턴스)
  static Future<UserProfile> load() async {
    final str = await SharedPrefsUtil.loadString(_storageKey);
    final decoded = SharedPrefsUtil.decodeJson(str);
    if (decoded is Map<String, dynamic>) {
      return UserProfile.fromJson(decoded);
    }
    return UserProfile();
  }

  // 프로필 저장
  static Future<void> save(UserProfile profile) async {
    final encoded = jsonEncode(profile.toJson());
    await SharedPrefsUtil.saveString(_storageKey, encoded);
  }
}
