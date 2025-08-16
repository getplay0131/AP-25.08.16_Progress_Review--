// ============================================================================
// File: screens/product_content_screen.dart
// 역할(Role): 단일 상품 상세 정보 표시 + 장바구니 추가 기능 제공
// 중요도(Importance): ★★★★☆ (상품 탐색 → 구매 전환 유도 지점)
// 흐름(Flow): arguments 로 상품 수신 -> UI 렌더 -> 장바구니 상태(Consumer)로 배지/버튼 동기화
// 설계 메모:
//   - 장바구니 추가 시 이미 존재하면 재추가 차단 (중복 방지)
//   - CartItem.fromProduct 이용해 스냅샷 생성 (원본 product 변경 영향 최소화)
//   - 향후: 이미지/리뷰/재고 체크/옵션 선택 확장 가능
// ============================================================================
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:review_project2_shopping/models/product.dart';
import 'package:review_project2_shopping/models/cartItem.dart';
import 'package:review_project2_shopping/models/cart_provider.dart';

class ProductContentScreen extends StatelessWidget {
  const ProductContentScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // ------------------ Arguments 파싱 ------------------
    final args = ModalRoute.of(context)?.settings.arguments as Map?;
    final product? item = args?['product'] as product?; // 전달된 상품

    if (item == null) {
      return const Scaffold(body: Center(child: Text('상품 정보가 없습니다.')));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('상품 상세'),
        actions: [
          // 주문 내역 아이콘은 메인 화면으로 이동 (이 화면에서는 장바구니만 표시)
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Consumer<CartProvider>(
              builder: (context, cart, child) {
                return Badge(
                  label: Text("${cart.itemCount}"),
                  child: IconButton(
                    icon: const Icon(Icons.shopping_cart),
                    onPressed: () => Navigator.pushNamed(context, '/cart'),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: Card(
                elevation: 4,
                margin: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    // ------------------ 상품 정보 영역 ------------------
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              item.getProductName,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(item.getDescription),
                            const SizedBox(height: 12),
                            Text('가격: ₩${item.getPrice}'),
                            Text('재고: ${item.getStock}'),
                            Text('카테고리: ${item.getCategoryType.name}'),
                          ],
                        ),
                      ),
                    ),
                    // ------------------ 장바구니 버튼 ------------------
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Consumer<CartProvider>(
                        builder: (context, cartProvider, _) {
                          final inCart = cartProvider.isInCart(
                            item.getProductId,
                          );
                          return ElevatedButton(
                            onPressed: () {
                              if (!inCart) {
                                final cartItem = CartItem.fromProduct(
                                  item,
                                  quantity: 1,
                                );
                                cartProvider.addItem(cartItem);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('장바구니에 추가되었습니다.'),
                                  ),
                                );
                              }
                            },
                            child: Text(inCart ? '장바구니에 있음' : '장바구니에 추가'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: inCart
                                  ? Colors.grey
                                  : Colors.blue,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 12,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
