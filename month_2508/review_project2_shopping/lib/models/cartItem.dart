// ============================================================================
// File: models/cartItem.dart
// 역할(Role): 장바구니에 담긴 개별 상품 스냅샷 표현 (수량/가격 합 계산, 증감 로직)
// 중요도(Importance): ★★★★☆ (OrderItem 변환 및 CartProvider 핵심 구성 단위)
// 흐름(Flow): 필드 정의 -> fromProduct 변환 팩토리 -> 수량 및 계산 로직 -> JSON 직렬화/역직렬화
// 설계 메모:
//   - product 원본과 분리된 스냅샷 (가격/이름 변경 시 장바구니 내부 일관성 유지)
//   - 수량 증감 메서드에서 최소값(1) 보장 -> UI 레벨에서 검증 단순화
// ============================================================================
import 'package:review_project2_shopping/models/product.dart';

class CartItem {
  // ------------------------------------------------------------------------
  // 필드: 장바구니 표시 및 가격 계산에 필요한 최소 정보 집약
  // ------------------------------------------------------------------------
  final String productId; // 원본 product 식별자
  final String productName; // 표시용 상품명 (스냅샷)
  final int price; // 단가 (담을 당시 가격 고정)
  int quantity; // 선택 수량 (변경 가능)
  final String? imageUrl; // 대표 이미지 (선택)
  final String? description; // 간단 설명 (선택)
  final category categoryType; // 카테고리 (필터/표시용)

  CartItem({
    required this.productId,
    required this.productName,
    required this.price,
    required this.quantity,
    required this.categoryType,
    this.imageUrl,
    this.description,
  });

  // ------------------------------------------------------------------------
  // Factory: product -> CartItem 변환 (필수 속성 복사 / 수량 기본 1)
  // ------------------------------------------------------------------------
  factory CartItem.fromProduct(product p, {int quantity = 1}) => CartItem(
    productId: p.getProductId,
    productName: p.getProductName,
    price: p.getPrice,
    quantity: quantity,
    categoryType: p.getCategoryType,
    imageUrl: p.getImageUrl,
    description: p.getDescription,
  );

  // ------------------------------------------------------------------------
  // 계산 속성: 라인 총액 (단가 * 수량)
  // ------------------------------------------------------------------------
  int get totalPrice => price * quantity;

  // 수량 증가 (상한 없음 - 재고 체크는 상위 레이어에서 검증 가능)
  void increment() => quantity += 1;

  // 수량 감소 (최소 1 유지) : 1 아래로 내릴 경우 UI에서 제거 처리 연계
  void decrement() {
    if (quantity > 1) quantity -= 1;
  }

  // ------------------------------------------------------------------------
  // JSON 직렬화/역직렬화: 로컬 영속(SharedPreferences) 저장 목적
  // ------------------------------------------------------------------------
  Map<String, dynamic> toJson() => {
    'productId': productId,
    'productName': productName,
    'price': price,
    'quantity': quantity,
    'imageUrl': imageUrl,
    'description': description,
    'categoryType': categoryType.index,
  };

  factory CartItem.fromJson(Map<String, dynamic> json) => CartItem(
    productId: json['productId'],
    productName: json['productName'],
    price: json['price'],
    quantity: json['quantity'],
    imageUrl: json['imageUrl'],
    description: json['description'],
    categoryType: category.values[json['categoryType']],
  );
}
