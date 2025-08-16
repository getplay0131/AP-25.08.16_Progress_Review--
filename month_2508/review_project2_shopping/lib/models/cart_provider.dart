// ============================================================================
// File: models/cart_provider.dart
// 역할(Role): 장바구니 상태 전역 관리 (아이템 CRUD, 수량 조정, 총액 계산, 영속화)
// 중요도(Importance): ★★★★☆ (주문 생성의 입력 원천 / 다수 화면 공유 상태)
// 흐름(Flow): 생성자 -> 로컬로드(reloadCart) -> find/add/update/remove -> save+notify
// 설계 메모:
//   - 내부 리스트 _cartItems 직접 노출 방지 (불변 List 반환)
//   - _saveAndNotify 로 저장 + 알림 결합하여 중복 최소화
//   - SharedPreferences 직렬화 단순 JSON (성능/충돌 단순 요구)
// ============================================================================
import 'package:flutter/material.dart';
import 'package:review_project2_shopping/models/cartItem.dart';
import 'dart:convert';
import 'package:review_project2_shopping/utils/shared_prefs_util.dart';

class CartProvider extends ChangeNotifier {
  CartProvider({required this.object}) {
    reloadCart(); // 최초 구동 시 저장된 장바구니 로드
  }

  final dynamic object; // (예약 필드) 확장/DI 목적 - 현재 비즈니스 로직 비의존

  List<CartItem> _cartItems = []; // 내부 보관 리스트 (직접 수정 차단)
  bool _isLoading = true; // 비동기 로드 상태 표시 (스켈레톤/UI 구분용)

  // ------------------------------------------------------------------------
  // 조회 유틸: 상품 ID로 CartItem 탐색 (없으면 null)
  // ------------------------------------------------------------------------
  CartItem? findItem(String productId) {
    try {
      return _cartItems.firstWhere((e) => e.productId == productId);
    } catch (_) {
      return null;
    }
  }

  // ------------------------------------------------------------------------
  // 추가: 존재 시 수량 증가 / 미존재 시 신규 삽입
  // ------------------------------------------------------------------------
  void addItem(CartItem item) {
    final existing = findItem(item.productId);
    if (existing != null) {
      existing.increment(); // 수량만 증가
    } else {
      _cartItems.add(item);
    }
    _saveAndNotify();
  }

  // 증감 편의 메서드 (UI에서 수량 연산 로직 제거 -> 단순 호출)
  void incrementQuantity(String productId) {
    final item = findItem(productId);
    if (item == null) return;
    item.increment();
    _saveAndNotify();
  }

  void decrementQuantity(String productId) {
    final item = findItem(productId);
    if (item == null) return;
    if (item.quantity > 1) {
      item.decrement();
      _saveAndNotify();
    } else {
      removeItem(productId); // 1 -> 0 은 제거로 해석
    }
  }

  // 제거: ID 매칭 아이템 삭제
  void removeItem(String productId) {
    _cartItems.removeWhere((cartItem) => cartItem.productId == productId);
    _saveAndNotify();
  }

  // 직접 수량 설정 (0 이하 -> 제거)
  void updateItemQuantity(String productId, int quantity) {
    final item = findItem(productId);
    if (item == null) return;
    if (quantity > 0) {
      item.quantity = quantity;
      _saveAndNotify();
    } else {
      removeItem(productId);
    }
  }

  // 주문 완료 등 전체 초기화
  void clearCart() {
    _cartItems.clear();
    _saveAndNotify();
  }

  // ------------------------------------------------------------------------
  // 파생 상태 (외부 제공용 Getter)
  // ------------------------------------------------------------------------
  List<CartItem> get cartItems => List.unmodifiable(_cartItems); // 불변 뷰
  int get totalAmount => _cartItems.fold(0, (t, i) => t + i.totalPrice); // 총 금액
  int get itemCount => _cartItems.length; // 아이템 종류 수
  bool containsItem(String productId) =>
      _cartItems.any((cartItem) => cartItem.productId == productId);
  bool isInCart(String productId) => containsItem(productId); // 별칭 (가독성)
  bool get isLoading => _isLoading;

  // ------------------------------------------------------------------------
  // 내부 공용: 저장 + notify 묶음
  // ------------------------------------------------------------------------
  Future<void> _saveAndNotify() async {
    await _saveCart();
    notifyListeners();
  }

  // 직렬화 저장
  Future<void> _saveCart() async {
    final cartJson = jsonEncode(_cartItems.map((e) => e.toJson()).toList());
    await SharedPrefsUtil.saveString('cart_items', cartJson);
  }

  // 역직렬화 로드 (예외 발생 시 빈 배열 대체)
  Future<void> _loadCart() async {
    _isLoading = true;
    notifyListeners();
    final cartJson = await SharedPrefsUtil.loadString('cart_items');
    final decoded = SharedPrefsUtil.decodeJson(cartJson);
    if (decoded is List) {
      try {
        _cartItems = decoded.map((e) => CartItem.fromJson(e)).toList();
      } catch (_) {
        _cartItems = [];
      }
    } else {
      _cartItems = [];
    }
    _isLoading = false;
    notifyListeners();
  }

  // 외부 강제 리로드 API
  Future<void> reloadCart() async => _loadCart();
}
