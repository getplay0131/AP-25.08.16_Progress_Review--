// ============================================================================
// File: models/favorite_provider.dart
// 역할(Role): 상품 좋아요(즐겨찾기) 상태 전역 관리 및 영속화
// 중요도(Importance): ★★☆☆☆ (개인화 편의 기능, 핵심 구매 로직 보조)
// 흐름(Flow): 생성자 -> _loadFavorites -> toggleFavorite -> _saveFavorites -> notify
// 설계 메모:
//   - Set<String> 으로 중복 방지 / 빠른 포함 검사
//   - SharedPreferences 통한 간단 문자열 리스트 영속화
//   - isFavorite / toggleFavorite 로 UI 단순화
// ============================================================================
import 'package:flutter/material.dart';
import 'package:review_project2_shopping/utils/shared_prefs_util.dart';

class FavoriteProvider extends ChangeNotifier {
  final Set<String> _favoriteProductIds = {}; // 좋아요한 상품 ID 집합

  FavoriteProvider() {
    _loadFavorites(); // 초기 로드
  }

  // 읽기 전용 뷰
  Set<String> get favoriteProductIds => _favoriteProductIds;

  // 포함 여부 검사 (O(1))
  bool isFavorite(String productId) => _favoriteProductIds.contains(productId);

  // ------------------------------------------------------------------------
  // 좋아요 토글: 존재 시 제거 / 없으면 추가 -> 저장 -> 알림
  // ------------------------------------------------------------------------
  void toggleFavorite(String productId) {
    if (_favoriteProductIds.contains(productId)) {
      _favoriteProductIds.remove(productId);
    } else {
      _favoriteProductIds.add(productId);
    }
    _saveFavorites();
    notifyListeners();
  }

  // ------------------------------------------------------------------------
  // 영속화: Set -> List 변환 후 저장
  // ------------------------------------------------------------------------
  Future<void> _saveFavorites() async {
    await SharedPrefsUtil.saveStringList(
      'favorite_products',
      _favoriteProductIds.toList(),
    );
  }

  // 초기 로드: 저장값 불러와 Set 재구성
  Future<void> _loadFavorites() async {
    final list = await SharedPrefsUtil.loadStringList('favorite_products');
    _favoriteProductIds.clear();
    _favoriteProductIds.addAll(list);
    notifyListeners();
  }
}
