// ============================================================================
// File: models/order_item.dart
// 역할(Role): 주문 확정 시 장바구니 CartItem 을 스냅샷으로 고정한 라인 아이템
// 중요도(Importance): ★★★★☆ (주문 금액 계산/주문 내역 표시 기본 단위)
// 흐름(Flow): CartItem 변환 -> 불변 필드 보관 -> lineTotal 계산 -> JSON 직렬화/역직렬화
// 설계 메모:
//   - quantity/price 등 주문 시점 값 고정 (추후 상품 가격 변경 영향 차단)
//   - categoryType 으로 주문 내역 카테고리 필터/통계 확장 가능
// ============================================================================
import 'package:review_project2_shopping/models/cartItem.dart';
import 'package:review_project2_shopping/models/product.dart';

class OrderItem {
  // 고정 스냅샷 필드
  final String productId; // 상품 ID
  final String productName; // 주문 당시 상품명
  final int price; // 단가 (주문 시점)
  final int quantity; // 수량 (주문 후 변경 불가)
  final category categoryType; // 카테고리
  final String? imageUrl; // 이미지 (선택)

  const OrderItem({
    required this.productId,
    required this.productName,
    required this.price,
    required this.quantity,
    required this.categoryType,
    this.imageUrl,
  });

  // 장바구니 아이템 -> 주문 아이템 변환 (스냅샷 고정)
  factory OrderItem.fromCartItem(CartItem c) => OrderItem(
    productId: c.productId,
    productName: c.productName,
    price: c.price,
    quantity: c.quantity,
    categoryType: c.categoryType,
    imageUrl: c.imageUrl,
  );

  // 라인 단위 총액
  int get lineTotal => price * quantity;

  // 직렬화
  Map<String, dynamic> toJson() => {
    'productId': productId,
    'productName': productName,
    'price': price,
    'quantity': quantity,
    'categoryType': categoryType.index,
    'imageUrl': imageUrl,
  };

  // 역직렬화
  factory OrderItem.fromJson(Map<String, dynamic> json) => OrderItem(
    productId: json['productId'],
    productName: json['productName'],
    price: json['price'],
    quantity: json['quantity'],
    categoryType: category.values[json['categoryType']],
    imageUrl: json['imageUrl'],
  );
}
