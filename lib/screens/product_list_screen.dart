import 'dart:async';

import 'package:flutter/material.dart';

import '../models/product.dart';
import '../services/product_service.dart';
import '../storage/wishlist_store.dart';
import '../widgets/product_card.dart';
import '../widgets/search_filter_panel.dart';
import 'product_detail_screen.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  final ProductService _service = ProductService();
  final WishlistStore _wishlistStore = WishlistStore();
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  final int _pageSize = 20;
  final List<Product> _products = [];
  final List<String> _categories = ['All'];
  Set<int> _wishlistIds = {};

  String _selectedCategory = 'All';
  RangeValues _priceRange = const RangeValues(0, 2000);
  Timer? _debounce;
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _hasMore = true;
  bool _showWishlistOnly = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    await _loadWishlist();
    await _loadCategories();
    await _fetchFirstPage();
  }

  Future<void> _loadWishlist() async {
    final ids = await _wishlistStore.load();
    setState(() => _wishlistIds = ids);
  }

  Future<void> _loadCategories() async {
    final categories = await _service.fetchCategories();
    setState(() {
      _categories
        ..clear()
        ..addAll(categories);
    });
  }

  Future<void> _fetchFirstPage() async {
    setState(() {
      _isLoading = true;
      _hasMore = true;
      _errorMessage = null;
    });

    try {
      final response = await _service.fetchProducts(
        skip: 0,
        limit: _pageSize,
        search: _searchController.text,
        category: _selectedCategory,
      );

      setState(() {
        _products
          ..clear()
          ..addAll(response.products);
        _hasMore = response.products.length == _pageSize &&
            response.products.length < response.total;
      });
    } catch (_) {
      final cachedProducts = await _service.getCachedProducts();
      setState(() {
        _products
          ..clear()
          ..addAll(cachedProducts);
        _hasMore = false;
        _errorMessage = cachedProducts.isEmpty
            ? 'Products could not be loaded. Please check your connection.'
            : 'Showing saved products because you are offline.';
      });
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _loadMore() async {
    if (_isLoadingMore || !_hasMore || _showWishlistOnly) return;

    setState(() => _isLoadingMore = true);
    try {
      final response = await _service.fetchProducts(
        skip: _products.length,
        limit: _pageSize,
        search: _searchController.text,
        category: _selectedCategory,
      );

      setState(() {
        _products.addAll(response.products);
        _hasMore = _products.length < response.total;
      });
    } catch (_) {
      setState(() => _errorMessage = 'More products could not be loaded.');
    } finally {
      setState(() => _isLoadingMore = false);
    }
  }

  void _onScroll() {
    final position = _scrollController.position;
    if (position.pixels > position.maxScrollExtent - 300) {
      _loadMore();
    }
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 450), _fetchFirstPage);
  }

  Future<void> _toggleWishlist(Product product) async {
    final updated = Set<int>.from(_wishlistIds);
    if (updated.contains(product.id)) {
      updated.remove(product.id);
    } else {
      updated.add(product.id);
    }

    setState(() => _wishlistIds = updated);
    await _wishlistStore.save(updated);
  }

  List<Product> get _visibleProducts {
    return _products.where((product) {
      final matchesPrice =
          product.price >= _priceRange.start && product.price <= _priceRange.end;
      final matchesWishlist =
          !_showWishlistOnly || _wishlistIds.contains(product.id);
      return matchesPrice && matchesWishlist;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final visibleProducts = _visibleProducts;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Product Catalog'),
        centerTitle: false,
        actions: [
          IconButton(
            tooltip: _showWishlistOnly ? 'Show all products' : 'Show wishlist',
            onPressed: () {
              setState(() => _showWishlistOnly = !_showWishlistOnly);
            },
            icon: Icon(
              _showWishlistOnly ? Icons.favorite : Icons.favorite_border,
              color: _showWishlistOnly ? Colors.redAccent : null,
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _fetchFirstPage,
        child: CustomScrollView(
          controller: _scrollController,
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SearchFilterPanel(
                      searchController: _searchController,
                      categories: _categories,
                      selectedCategory: _selectedCategory,
                      priceRange: _priceRange,
                      onSearchChanged: _onSearchChanged,
                      onCategoryChanged: (category) {
                        setState(() => _selectedCategory = category);
                        _fetchFirstPage();
                      },
                      onPriceChanged: (range) {
                        setState(() => _priceRange = range);
                      },
                    ),
                    if (_errorMessage != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        _errorMessage!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            if (_isLoading)
              const SliverFillRemaining(
                child: Center(child: CircularProgressIndicator()),
              )
            else if (visibleProducts.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: Text('No products found')),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                sliver: SliverGrid.builder(
                  itemCount: visibleProducts.length,
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 260,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                    childAspectRatio: 0.72,
                  ),
                  itemBuilder: (context, index) {
                    final product = visibleProducts[index];
                    return ProductCard(
                      product: product,
                      isWishlisted: _wishlistIds.contains(product.id),
                      onWishlistTap: () => _toggleWishlist(product),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => ProductDetailScreen(
                              product: product,
                              isWishlisted: _wishlistIds.contains(product.id),
                              onWishlistTap: () => _toggleWishlist(product),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            SliverToBoxAdapter(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: _isLoadingMore
                    ? const Padding(
                        padding: EdgeInsets.only(bottom: 24),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    : const SizedBox(height: 8),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
