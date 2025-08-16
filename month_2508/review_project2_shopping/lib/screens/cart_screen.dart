// ============================================================================
// File: screens/cart_screen.dart
// 역할(Role): 장바구니 아이템 목록 표시 / 수량 증감 / 상품 제거 / 주문 화면 이동
// 중요도(Importance): ★★★★☆ (구매 전 단계 핵심 UI, OrderScreen 진입 경로)
// 흐름(Flow): Provider(cart) 구독 -> ListView 아이템 렌더 -> bottomBar 요약/주문 버튼
// 설계 메모:
//   - 상태 변경은 CartProvider 메서드 호출 (setState 최소화)
//   - OrderItem 변환은 주문 버튼 클릭 시 1회 스냅샷 생성
// ============================================================================
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:review_project2_shopping/models/cart_provider.dart';
import 'package:review_project2_shopping/models/cartItem.dart';
import 'package:review_project2_shopping/models/order_item.dart'; // NEW: 주문 아이템 변환용

class CartScreen extends StatefulWidget {
  const CartScreen({Key? key}) : super(key: key);

  @override
  _CartScreenState createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  @override
  Widget build(BuildContext context) {
    final cartProvider = Provider.of<CartProvider>(context); // 상태 접근
    final cartItems = cartProvider.cartItems; // 불변 리스트

    return Scaffold(
      appBar: AppBar(
        title: const Text('장바구니'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: cartItems.isEmpty
          ? const Center(child: Text('장바구니가 비어 있습니다.'))
          : ListView.builder(
              itemCount: cartItems.length,
              itemBuilder: (context, index) {
                final CartItem item = cartItems[index];
                return Card(
                  margin: const EdgeInsets.symmetric(
                    vertical: 8,
                    horizontal: 16,
                  ),
                  child: ListTile(
                    title: Text(item.productName),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('가격: ₩${item.price}'),
                        Text('수량: ${item.quantity}'),
                        Text('총액: ₩${item.totalPrice}'),
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.remove),
                          onPressed: () =>
                              cartProvider.decrementQuantity(item.productId),
                        ),
                        IconButton(
                          icon: const Icon(Icons.add),
                          onPressed: () =>
                              cartProvider.incrementQuantity(item.productId),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete),
                          onPressed: () =>
                              cartProvider.removeItem(item.productId),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        color: Colors.grey[200],
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '총 금액: ₩${cartProvider.totalAmount}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '총 상품: ${cartProvider.itemCount}개',
                  style: const TextStyle(fontSize: 16),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: cartItems.isEmpty
                  ? null
                  : () {
                      // 주문 화면으로 이동 (스냅샷 생성)
                      final orderItems = cartItems
                          .map((c) => OrderItem.fromCartItem(c))
                          .toList();
                      Navigator.pushNamed(
                        context,
                        '/order',
                        arguments: {
                          'items': orderItems,
                          'total': cartProvider.totalAmount,
                        },
                      );
                    },
              child: const Text('주문하기'),
            ),
          ],
        ),
      ),
    );
  }
}
