// ============================================================================
// File: screens/order_history_screen.dart
// 역할(Role): 사용자 주문 내역 목록 및 각 주문 상세(상품/주소/금액) 확인 화면
// 중요도(Importance): ★★★★☆ (구매 후 이력 확인 / 고객 신뢰 & CS 근거 데이터 제공)
// 흐름(Flow): Provider(OrderProvider) 구독 -> 역순 주문 리스트 -> ExpansionTile 상세
// 설계 메모:
//   - 간단 확장 구조 (주문 상태 필터, 날짜 범위 필터 향후 추가 용이)
//   - 금액 계산 값은 Order 스냅샷 값 사용 (정책 변경 영향 차단)
// ============================================================================
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:review_project2_shopping/models/order_provider.dart';
import 'package:review_project2_shopping/models/order.dart';

class OrderHistoryScreen extends StatelessWidget {
  const OrderHistoryScreen({Key? key}) : super(key: key);

  String _statusText(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return '대기';
      case OrderStatus.paid:
        return '결제완료';
      case OrderStatus.cancelled:
        return '취소';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('주문 내역')),
      body: Consumer<OrderProvider>(
        builder: (context, orderProv, _) {
          final orders = orderProv.orders.reversed.toList(); // 최신 주문 우선
          if (orders.isEmpty) {
            return const Center(child: Text('주문 내역이 없습니다.'));
          }
          return ListView.separated(
            itemCount: orders.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final o = orders[index];
              return ExpansionTile(
                tilePadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                title: Text('주문번호: ${o.orderId}'),
                subtitle: Text(
                  '${o.createdAt.toLocal()}\n상태: ${_statusText(o.status)} | 최종: ₩${o.finalAmount}',
                  style: const TextStyle(fontSize: 12),
                ),
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          '상품 목록',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        ...o.items.map(
                          (it) => Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  it.productName,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Text('x${it.quantity}'),
                              Text('₩${it.lineTotal}'),
                            ],
                          ),
                        ),
                        const Divider(),
                        Text('주소: ${o.buyerAddress}'),
                        Text('수령인: ${o.buyerName} / ${o.buyerPhone}'),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('상품금액'),
                            Text('₩${o.subtotal}'),
                          ],
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '할인 (${(o.discountRate * 100).toStringAsFixed(0)}%)',
                            ),
                            Text(
                              '-₩${(o.subtotal - (o.finalAmount - o.shippingFee)).clamp(0, o.subtotal)}',
                            ),
                          ],
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('배송비'),
                            Text('₩${o.shippingFee}'),
                          ],
                        ),
                        const Divider(),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              '결제금액',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            Text(
                              '₩${o.finalAmount}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
