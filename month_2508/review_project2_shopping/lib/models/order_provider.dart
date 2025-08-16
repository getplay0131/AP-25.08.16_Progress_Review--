// ============================================================================
// File: models/order_provider.dart
// 역할(Role): 주문 목록 상태 전역 관리 (로드, 추가, 저장, 초기화)
// 중요도(Importance): ★★★★☆ (주문 내역 화면 / 등급 산정 누적 금액 근거 데이터 공급)
// 흐름(Flow): load(초기 1회) -> addOrder -> 내부 리스트 변경 -> _persist -> notify
// 설계 메모:
//   - 메모리 내 리스트와 SharedPreferences 동기화 (간단 로컬 캐시)
//   - 중복 주문 ID 검증 로직 필요 시 추가 가능
//   - 대량 데이터/페이지네이션 필요하면 DB/Isolate 이전 고려
// ============================================================================
import 'package:flutter/material.dart';
import 'order.dart';

// 주문 상태 관리 Provider
class OrderProvider extends ChangeNotifier {
  final List<Order> _orders = []; // 내부 주문 목록 캐시
  bool _loaded = false; // 1회 로드 플래그

  List<Order> get orders => List.unmodifiable(_orders); // 불변 뷰
  bool get isLoaded => _loaded; // 초기화 여부

  // 최초 1회 로드 (재호출 방지)
  Future<void> load() async {
    if (_loaded) return;
    final loaded = await Order.loadOrders();
    _orders
      ..clear()
      ..addAll(loaded);
    _loaded = true;
    notifyListeners();
  }

  // 새 주문 추가 후 즉시 영속화
  Future<void> addOrder(Order order) async {
    _orders.add(order);
    await _persist();
    notifyListeners();
  }

  // 내부 저장 동기화
  Future<void> _persist() async => Order.saveOrders(_orders);

  // 전체 초기화 (개발/테스트용)
  void clearAll() {
    _orders.clear();
    Order.saveOrders(_orders);
    notifyListeners();
  }
}
