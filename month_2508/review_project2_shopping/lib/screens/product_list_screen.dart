// ============================================================================
// File: screens/product_list_screen.dart
// 역할(Role): 상품 리스트/검색/필터/좋아요/카테고리 기능 제공 (메인 진입 화면)
// 중요도(Importance): ★★★★★ (사용자 최초 상호작용 지점 / 탐색 → 상세/구매 전환 허브)
// 흐름(Flow): initState 초기목록 -> 검색/카테고리/좋아요 필터 -> GridView 렌더 -> 상세 이동
// 설계 메모:
//   - 검색 최소 2글자 검증 (과도한 필터 연산 방지)
//   - 좋아요/카테고리/검색 조합 필터 시 순서: 카테고리 → 검색 → 좋아요 필터
//   - 성능 확장 시 Debounce, Pagination, Memoization 고려
// ============================================================================
import 'package:flutter/material.dart';
import 'package:review_project2_shopping/models/cart_provider.dart';
import 'package:review_project2_shopping/models/product.dart';
import 'package:provider/provider.dart';
import 'package:review_project2_shopping/models/cartItem.dart';
import 'package:review_project2_shopping/screens/product_content_screen.dart';
import 'package:review_project2_shopping/models/favorite_provider.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({Key? key}) : super(key: key);

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  // ------------------------------ 카테고리 한/영 매핑 ------------------------------
  final Map<category, String> categoryKor = {
    category.ELECTRONICS: '전자제품',
    category.CLOTHING: '의류',
    category.HOME: '홈',
    category.BEAUTY: '뷰티',
    category.SPORTS: '스포츠',
    category.TOYS: '장난감',
  };

  // ------------------------------ 상태 필드 ------------------------------
  List<product> productList = []; // 전체 상품 원본
  List<product> filteredList = []; // 현재 필터된 결과
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _searchController = TextEditingController();
  String _errorMessage = ''; // 검색 에러 메시지
  category? selectedCategory; // 선택 카테고리
  bool showFavoritesOnly = false; // 좋아요 필터 여부

  // 임시 상품 (null ID 대비 안전장치)
  product tempProduct = product(
    productId: '000',
    productName: '임시 상품',
    price: 0,
    stock: 0,
    description: '임시 상품 설명',
    categoryType: category.ELECTRONICS,
  );

  // 초기 더미 상품 목록
  final List<product> initialProducts = [
    product(
      productId: '001',
      productName: '상품1',
      price: 10000,
      stock: 50,
      description: '상품1 설명',
      categoryType: category.CLOTHING,
    ),
    product(
      productId: '002',
      productName: '상품2',
      price: 20000,
      stock: 30,
      description: '상품2 설명',
      categoryType: category.ELECTRONICS,
    ),
    product(
      productId: '003',
      productName: '상품3',
      price: 30000,
      stock: 20,
      description: '상품3 설명',
      categoryType: category.BEAUTY,
    ),
  ];

  // ------------------------------ 라이프사이클 ------------------------------
  @override
  void initState() {
    super.initState();
    productList.addAll(initialProducts);
    filteredList = List.from(productList);
  }

  // ------------------------------ 검증 로직 ------------------------------
  bool validateSearch(String keyword) => keyword.trim().length >= 2;

  // ------------------------------ 검색 실행 ------------------------------
  void performSearch() {
    final keyword = _searchController.text.trim();
    final baseList = selectedCategory == null
        ? productList
        : productList.where((p) => p.categoryType == selectedCategory).toList();

    if (validateSearch(keyword)) {
      setState(() {
        _errorMessage = '';
        final kwLower = keyword.toLowerCase();
        filteredList = baseList.where((p) {
          final name = p.getProductName.toLowerCase();
          final desc = p.getDescription.toLowerCase();
          final priceStr = p.getPrice.toString();
          final categoryEng = p.getCategoryType.name.toLowerCase();
          final categoryKorStr = categoryKor[p.categoryType] ?? '';
          return name.contains(kwLower) ||
              desc.contains(kwLower) ||
              priceStr.contains(kwLower) ||
              categoryEng.contains(kwLower) ||
              categoryKorStr.contains(keyword);
        }).toList();
        if (filteredList.isEmpty) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('검색 결과가 없습니다.')));
        }
      });
    } else {
      setState(() {
        _errorMessage = '검색어를 2글자 이상 입력해주세요.';
        filteredList = baseList;
      });
    }
  }

  // ------------------------------ 카테고리 Chip 빌더 ------------------------------
  Widget buildCategoryChips() => Wrap(
    spacing: 8,
    children: [
      ...category.values.map(
        (cat) => ChoiceChip(
          label: Text(categoryKor[cat]!),
          selected: selectedCategory == cat,
          onSelected: (selected) {
            setState(() {
              selectedCategory = selected ? cat : null;
              if (_searchController.text.trim().isNotEmpty &&
                  validateSearch(_searchController.text.trim())) {
                performSearch();
              } else {
                filteredList = selectedCategory == null
                    ? List.from(productList)
                    : productList
                          .where((p) => p.categoryType == selectedCategory)
                          .toList();
              }
            });
          },
        ),
      ),
      Consumer<FavoriteProvider>(
        builder: (context, favoriteProvider, child) => ChoiceChip(
          label: const Text('❤️ 좋아요'),
          selected: showFavoritesOnly,
          onSelected: (selected) {
            setState(() {
              showFavoritesOnly = selected;
              filterByFavorites(favoriteProvider);
            });
          },
        ),
      ),
    ],
  );

  // ------------------------------ 좋아요 필터 적용 ------------------------------
  void filterByFavorites(FavoriteProvider favoriteProvider) {
    if (showFavoritesOnly) {
      filteredList = productList
          .where((p) => favoriteProvider.isFavorite(p.getProductId))
          .toList();
    } else {
      filteredList = selectedCategory == null
          ? List.from(productList)
          : productList
                .where((p) => p.categoryType == selectedCategory)
                .toList();
    }
  }

  // ------------------------------ 검색 Form ------------------------------
  Widget buildSearchForm() => Form(
    key: _formKey,
    child: Row(
      children: [
        Expanded(
          child: TextFormField(
            controller: _searchController,
            decoration: const InputDecoration(
              labelText: '상품 검색 (이름, 설명, 가격, 카테고리)',
              border: OutlineInputBorder(),
            ),
            onFieldSubmitted: (_) => performSearch(),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          height: 48,
          child: ElevatedButton(
            onPressed: performSearch,
            child: const Text('검색'),
          ),
        ),
      ],
    ),
  );

  // ------------------------------ 상세 화면 이동 ------------------------------
  void navigateToProductContentScreen(product selectedProduct) =>
      Navigator.pushNamed(
        context,
        '/productContent',
        arguments: {'product': selectedProduct},
      );

  // ------------------------------ Build ------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('상품 목록'),
        actions: [
          // 주문 내역 이동
          IconButton(
            tooltip: '주문 내역',
            icon: const Icon(Icons.receipt_long),
            onPressed: () => Navigator.pushNamed(context, '/orders'),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Consumer<CartProvider>(
              builder: (context, cart, child) => Badge(
                label: Text("${cart.itemCount}"),
                child: IconButton(
                  icon: const Icon(Icons.shopping_cart),
                  onPressed: () => Navigator.pushNamed(context, '/cart'),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Consumer<FavoriteProvider>(
        builder: (context, favoriteProvider, child) {
          final displayList = showFavoritesOnly
              ? filteredList
                    .where((p) => favoriteProvider.isFavorite(p.getProductId))
                    .toList()
              : filteredList;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    buildSearchForm(),
                    const SizedBox(height: 12),
                    buildCategoryChips(),
                    if (_errorMessage.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          _errorMessage,
                          style: const TextStyle(color: Colors.red),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: displayList.isEmpty
                    ? const Center(
                        child: Text(
                          '검색 결과가 없습니다.',
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      )
                    : GridView.builder(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 5,
                              childAspectRatio: 0.8,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                            ),
                        itemCount: displayList.length,
                        itemBuilder: (context, index) {
                          final item = displayList[index].productId == null
                              ? tempProduct
                              : displayList[index];
                          final isFav = favoriteProvider.isFavorite(
                            item.getProductId,
                          );
                          return Card(
                            margin: const EdgeInsets.all(4),
                            elevation: 2,
                            child: InkWell(
                              onTap: () => navigateToProductContentScreen(item),
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          item.getProductName,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        IconButton(
                                          icon: Icon(
                                            isFav
                                                ? Icons.favorite
                                                : Icons.favorite_border,
                                            color: isFav
                                                ? Colors.red
                                                : Colors.grey,
                                            size: 20,
                                          ),
                                          onPressed: () {
                                            favoriteProvider.toggleFavorite(
                                              item.getProductId,
                                            );
                                            if (showFavoritesOnly) {
                                              filterByFavorites(
                                                favoriteProvider,
                                              );
                                            }
                                          },
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      item.getDescription,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 12),
                                    Expanded(
                                      child: Container(
                                        width: double.infinity,
                                        color: Colors.grey[300],
                                        alignment: Alignment.center,
                                        child: const Text(
                                          '사진 추가 예정',
                                          style: TextStyle(
                                            color: Colors.black54,
                                            fontSize: 12,
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      '₩${item.getPrice}',
                                      style: const TextStyle(
                                        color: Colors.green,
                                      ),
                                    ),
                                    Text(
                                      '재고: ${item.getStock}',
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                    Text(
                                      '카테고리: ${categoryKor[item.categoryType] ?? ''}',
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                        cacheExtent: 1000,
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
