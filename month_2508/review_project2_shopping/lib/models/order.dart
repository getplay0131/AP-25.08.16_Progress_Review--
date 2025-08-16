// ============================================================================
// File: models/order.dart
// 역할(Role): 주문 엔티티 정의 (구매자 정보, 아이템 목록, 가격 계산 요소, 상태)
// 중요도(Importance): ★★★★★ (결제/내역/등급 산정 핵심 데이터)
// 흐름(Flow): 필드 -> 생성자 -> 계산 헬퍼(calculate) -> 상태 전환(markPaid) -> 직렬화/역직렬화 -> 저장/로드
// 설계 메모:
//   - 할인/배송/최종금액 저장하여 과거 정책 변경에도 기록 무결성 유지
//   - calculate 헬퍼로 UI/Provider 중복 계산 방지
//   - JSON 역호환(신규 필드 누락시 fallbackSubtotal 사용)
// ============================================================================
import 'package:review_project2_shopping/models/order_item.dart';
import 'package:review_project2_shopping/utils/shared_prefs_util.dart';
import 'dart:convert';

// 주문 상태 열거형 (간단 확장 가능)
enum OrderStatus { pending, paid, cancelled } // 주문 상태 (간단 FSM)

class Order {
  // ------------------------------------------------------------------------
  // 기본 주문 메타 데이터
  // ------------------------------------------------------------------------
  final String orderId; // 고유 ID (timestamp 기반 등)
  String buyerName; // 구매자 이름
  String buyerPhone; // 구매자 연락처
  String buyerAddress; // 배송지 주소
  final DateTime createdAt; // 생성 시각
  OrderStatus status; // 주문 상태
  final List<OrderItem> items; // 라인 아이템 목록

  // ------------------------------------------------------------------------
  // 금액 관련(스냅샷) - 정책 변경과 무관하게 기록 유지
  // ------------------------------------------------------------------------
  final int subtotal; // 상품 총합 (할인 전)
  final double discountRate; // 적용 할인율 (0~1)
  final int shippingFee; // 배송비
  final int finalAmount; // 최종 결제 금액

  Order({
    required this.orderId,
    required this.buyerName,
    required this.buyerPhone,
    required this.buyerAddress,
    required this.items,
    this.status = OrderStatus.pending,
    DateTime? createdAt,
    required this.subtotal,
    required this.discountRate,
    required this.shippingFee,
    required this.finalAmount,
  }) : createdAt = createdAt ?? DateTime.now();

  // 레거시 호환 getter (subtotal 반환)
  int get totalAmount => subtotal;

  // ------------------------------------------------------------------------
  // 계산 헬퍼: 라인아이템 + 할인율 + 배송비 -> subtotal/discount/final 산출
  // ------------------------------------------------------------------------
  static Map<String, dynamic> calculate({
    required List<OrderItem> items,
    required double discountRate,
    required int shippingFee,
  }) {
    final subtotal = items.fold<int>(0, (s, e) => s + e.lineTotal);
    final discountValue = (subtotal * discountRate).floor();
    final finalAmount = (subtotal - discountValue) + shippingFee;
    return {
      'subtotal': subtotal,
      'discountValue': discountValue,
      'finalAmount': finalAmount,
    };
  }

  // 상태 전환: 결제 완료 처리
  void markPaid() {
    status = OrderStatus.paid;
  }

  // 직렬화: 영속화/네트워크 대비
  Map<String, dynamic> toJson() => {
    'orderId': orderId,
    'buyerName': buyerName,
    'buyerPhone': buyerPhone,
    'buyerAddress': buyerAddress,
    'createdAt': createdAt.toIso8601String(),
    'status': status.index,
    'items': items.map((e) => e.toJson()).toList(),
    'subtotal': subtotal,
    'discountRate': discountRate,
    'shippingFee': shippingFee,
    'finalAmount': finalAmount,
  };

  // 역직렬화: 누락 필드 대비 역호환 처리
  factory Order.fromJson(Map<String, dynamic> json) {
    final items = (json['items'] as List<dynamic>)
        .map((e) => OrderItem.fromJson(e))
        .toList();
    final fallbackSubtotal = items.fold<int>(0, (s, e) => s + e.lineTotal);
    final discountRate = (json['discountRate'] ?? 0).toDouble();
    final shippingFee = json['shippingFee'] ?? 0;
    final finalAmount = json['finalAmount'] ?? fallbackSubtotal + shippingFee;
    return Order(
      orderId: json['orderId'],
      buyerName: json['buyerName'],
      buyerPhone: json['buyerPhone'],
      buyerAddress: json['buyerAddress'],
      createdAt: DateTime.parse(json['createdAt']),
      status: OrderStatus.values[json['status']],
      items: items,
      subtotal: json['subtotal'] ?? fallbackSubtotal,
      discountRate: discountRate,
      shippingFee: shippingFee,
      finalAmount: finalAmount,
    );
  }

  // ------------------------------------------------------------------------
  // 영속화 API (배치 단위 저장/로드) - OrderProvider 에서 활용
  // ------------------------------------------------------------------------
  static Future<void> saveOrders(List<Order> orders) async {
    final encoded = jsonEncode(orders.map((e) => e.toJson()).toList());
    await SharedPrefsUtil.saveString('orders', encoded);
  }

  static Future<List<Order>> loadOrders() async {
    final str = await SharedPrefsUtil.loadString('orders');
    final decoded = SharedPrefsUtil.decodeJson(str);
    if (decoded is List) {
      return decoded.map((e) => Order.fromJson(e)).toList();
    }
    return [];
  }
}
