// ============================================================================
// File: models/product.dart
// 역할(Role): 상품 도메인 모델 정의 (재고/가격/카테고리/정보 갱신 로직 포함)
// 중요도(Importance): ★★★★☆ (주요 비즈니스 엔티티 - 다른 CartItem/OrderItem 변환 근간)
// 흐름(Flow):
//   - 필드 정의 -> 안전 Getter -> 비즈니스 메서드(계산/검증/변경) -> 비교/도우미
// 설계 메모(Design Notes):
//   - 필드 nullable: 외부/JSON 미완 데이터 수용, Getter 로 null-safe 접근 통일
//   - updateProductInfo / deleteProduct 로 상태 변경 허용 (Immutable 필요 시 copyWith 도입 고려)
//   - enum category 로 카테고리 안정적 표현
// ============================================================================
// enum: 상품 카테고리 분류 (UI 필터/검색/표시 사용)
enum category { ELECTRONICS, CLOTHING, HOME, BEAUTY, SPORTS, TOYS }

class product {
  // ------------------------------------------------------------------------
  // 원시 필드 (nullable) : 외부 데이터 소스의 결측 가능성 반영
  // ------------------------------------------------------------------------
  String? productId; // 고유 식별자
  String? productName; // 상품명
  String? imageUrl; // 대표 이미지 경로/URL
  int? price; // 단가
  int? stock; // 재고 수량
  String? description; // 설명
  category? categoryType; // 카테고리

  // ------------------------------------------------------------------------
  // 생성자: 모든 핵심 속성 필수(required)로 받음 (imageUrl 선택)
  // ------------------------------------------------------------------------
  product({
    required this.productId,
    required this.productName,
    required this.price,
    required this.stock,
    required this.description,
    required this.categoryType,
    this.imageUrl,
  });

  // ------------------------------------------------------------------------
  // Null-Safe Getter: UI/로직에서 직접 필드 접근 대신 사용 권장
  //   * 일관된 기본값 제공 -> 분기/NullCheck 제거
  // ------------------------------------------------------------------------
  String get getProductId => productId ?? '';
  String get getProductName => productName ?? '';
  int get getPrice => price ?? 0;
  int get getStock => stock ?? 0;
  String get getDescription => description ?? '';
  String get getImageUrl => imageUrl ?? '';
  category get getCategoryType => categoryType ?? category.ELECTRONICS;

  // ------------------------------------------------------------------------
  // 비즈니스 로직: 금액 계산 / 재고 확인 / 재고 감소
  // ------------------------------------------------------------------------
  int calculateTotalPrice(int quantity) => (price ?? 0) * quantity; // 수량 * 단가

  bool isInStock(int quantity) => (stock ?? 0) >= quantity; // 재고 충분 여부

  void reduceStock(int quantity) {
    if (isInStock(quantity)) {
      stock = (stock ?? 0) - quantity; // 재고 차감
    } else {
      throw Exception('재고가 부족합니다.');
    }
  }

  // ------------------------------------------------------------------------
  // 정보 출력 (디버깅/로그용)
  // ------------------------------------------------------------------------
  String displayProductInfo() =>
      '상품ID: ${getProductId}, 상품명: ${getProductName}, 가격: ${getPrice}, 재고: ${getStock}, 설명: ${getDescription}, 카테고리: ${getCategoryType.name}, 이미지URL: ${getImageUrl}';

  // ------------------------------------------------------------------------
  // 부분 갱신 (선택적 파라미터) : Null 전달 항목은 유지
  // ------------------------------------------------------------------------
  void updateProductInfo({
    String? newId,
    String? newName,
    int? newPrice,
    int? newStock,
    String? newDescription,
    String? newImageUrl,
    category? newCategoryType,
  }) {
    if (newId != null) productId = newId;
    if (newName != null) productName = newName;
    if (newPrice != null) price = newPrice;
    if (newStock != null) stock = newStock;
    if (newDescription != null) description = newDescription;
    if (newImageUrl != null) imageUrl = newImageUrl;
    if (newCategoryType != null) categoryType = newCategoryType;
  }

  // ------------------------------------------------------------------------
  // 소프트 삭제 개념: 내부 필드 초기화 (실제 삭제 대신 비활성화 용도로 사용 가능)
  // ------------------------------------------------------------------------
  void deleteProduct() {
    productId = null;
    productName = null;
    price = null;
    stock = null;
    description = null;
    imageUrl = null;
    categoryType = null;
  }

  // ------------------------------------------------------------------------
  // 동등성 비교 (모든 속성 vs ID만 비교) : 캐싱/동기화 판단에 활용
  // ------------------------------------------------------------------------
  bool isEqual(product other) =>
      getProductId == other.getProductId &&
      getProductName == other.getProductName &&
      getPrice == other.getPrice &&
      getStock == other.getStock &&
      getDescription == other.getDescription &&
      getImageUrl == other.getImageUrl &&
      getCategoryType == other.getCategoryType;

  bool isSameId(product other) => getProductId == other.getProductId;

  // 카테고리 단일 변경 (명시적 의도 표현)
  void setCategory(category cat) {
    categoryType = cat;
  }
}
