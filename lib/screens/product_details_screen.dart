import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/cart_item.dart';
import '../models/saved_product.dart';
import '../providers/cart_provider.dart';
import '../providers/wishlist_provider.dart';
import '../widgets/custom_button.dart';

import '../services/product_details_service.dart';
import '../models/product.dart';
import '../utils/currency_formatter.dart';
import '../utils/translations.dart';

class ProductDetailsScreen extends StatefulWidget {
  final String productId;

  const ProductDetailsScreen({super.key, required this.productId});

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  // Option state
  int selectedOptionIndex = 1; // Default selected

  final List<String> sizes = ['XS', 'S', 'M', 'L', 'XL', '2XL'];

  // RGB colour set for smart 3/4 round shape selection buttons
  final List<Color> rgbColors = [
    const Color.fromRGBO(229, 57, 53, 1), // Red
    const Color.fromRGBO(30, 136, 229, 1), // Blue
    const Color.fromRGBO(67, 160, 71, 1), // Green
    const Color.fromRGBO(253, 216, 53, 1), // Yellow
    const Color.fromRGBO(142, 36, 170, 1), // Purple
  ];

  final ProductDetailsService _detailsService = ProductDetailsService();
  bool _viewsIncremented = false;

  @override
  void initState() {
    super.initState();
    _incrementViewCountOnce();
  }

  void _incrementViewCountOnce() {
    if (!_viewsIncremented) {
      _detailsService.incrementProductViews(widget.productId);
      _viewsIncremented = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7), // Off-white app background
      body: SafeArea(
        child: StreamBuilder<Product?>(
          stream: _detailsService.getProductStream(widget.productId),
          builder: (context, snapshot) {
            // Still connecting — show spinner
            if (snapshot.connectionState == ConnectionState.waiting ||
                snapshot.connectionState == ConnectionState.none) {
              return const Center(child: CircularProgressIndicator());
            }

            // Has data — render product
            if (snapshot.hasData && snapshot.data != null) {
              final product = snapshot.data!;
              final isBag = product.category.toLowerCase() == 'bags';
              final imageUrl = product.images.isNotEmpty
                  ? product.images.first
                  : 'https://via.placeholder.com/400x300';

              return Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Padding(padding: EdgeInsets.only(top: 10.0)),
                            const SizedBox(height: 10),
                            // Image Section
                            _buildImageSection(product, imageUrl, isBag),
                            const SizedBox(height: 20),

                            // Title and Price
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        product.brand.toUpperCase(),
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w900,
                                          color: Colors.black54,
                                          letterSpacing: 1.2,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        product.name,
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          fontFamily: 'serif',
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  CurrencyFormatter.format(
                                    context,
                                    product.price,
                                  ),
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'serif',
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),

                            // Ratings
                            Row(
                              children: [
                                const Icon(
                                  Icons.star,
                                  color: Colors.black,
                                  size: 16,
                                ),
                                const Icon(
                                  Icons.star,
                                  color: Colors.black,
                                  size: 16,
                                ),
                                const Icon(
                                  Icons.star,
                                  color: Colors.black,
                                  size: 16,
                                ),
                                const Icon(
                                  Icons.star,
                                  color: Colors.black,
                                  size: 16,
                                ),
                                Icon(
                                  Icons.star,
                                  color: Colors.grey.shade400,
                                  size: 16,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  '(${AppTranslations.translate(context, 'reviews')})',
                                  style: TextStyle(
                                    color: Colors.grey,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 15),

                            // Description
                            Text(
                              product.description,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 13,
                                height: 1.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 15),

                            // Delivery Info
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade200,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Column(
                                children: [
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.local_shipping_outlined,
                                        color: Colors.black54,
                                        size: 18,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        AppTranslations.translate(
                                          context,
                                          'delivery_info',
                                        ),
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black87,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.replay_outlined,
                                        color: Colors.black54,
                                        size: 18,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        AppTranslations.translate(
                                          context,
                                          'return_info',
                                        ),
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black87,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 25),

                            // Selector Label
                            Text(
                              isBag
                                  ? AppTranslations.translate(
                                      context,
                                      'choice_color',
                                    )
                                  : AppTranslations.translate(
                                      context,
                                      'select_size',
                                    ),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.5,
                              ),
                            ),
                            const SizedBox(height: 20),

                            // Selector Grids
                            isBag
                                ? _buildColorSelector()
                                : _buildSizeSelector(),

                            const SizedBox(height: 40),

                            // Action Buttons
                            _buildActionButtons(product, isBag, imageUrl),

                            const SizedBox(height: 30),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Bottom navigation
                  _buildCustomBottomNav(),
                ],
              );
            }

            // No data at all — product truly not found
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.search_off, size: 64, color: Colors.black26),
                  const SizedBox(height: 16),
                  Text(
                    AppTranslations.translate(context, 'product_not_found'),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'ID: ${widget.productId}',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(AppTranslations.translate(context, 'go_back')),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildImageSection(Product product, String imageUrl, bool isBag) {
    return Container(
      height: 240, // Adjust as needed
      decoration: BoxDecoration(
        color: Colors.white, // Fallback background
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
        image: DecorationImage(
          image: imageUrl.startsWith('http')
              ? NetworkImage(imageUrl) as ImageProvider
              : AssetImage(imageUrl),
          fit: BoxFit.cover,
        ),
      ),
      child: Stack(
        children: [
          // Custom color overlay just in case image is missing to simulate the mockups
          if (imageUrl.contains('placeholder'))
            Container(
              decoration: BoxDecoration(
                color: isBag
                    ? Colors.grey.shade300
                    : const Color(0xFF81C784), // Simulate green bg
                borderRadius: BorderRadius.circular(16),
              ),
            ),

          // Back Button
          Positioned(
            top: 12,
            left: 12,
            child: GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 1.5),
                ),
                child: const Icon(
                  Icons.arrow_back,
                  color: Colors.white,
                  size: 16,
                ),
              ),
            ),
          ),

          // Favorite Button
          Positioned(
            top: 12,
            right: 12,
            child: Consumer<WishlistProvider>(
              builder: (context, provider, child) {
                final isSaved = provider.isProductSaved(widget.productId);
                return IconButton(
                  icon: Icon(
                    isSaved ? Icons.favorite : Icons.favorite_border,
                    color: isSaved ? Colors.red : Colors.amber,
                    size: 26,
                  ),
                  onPressed: () {
                    final savedProduct = SavedProductModel(
                      id: widget.productId,
                      name: product.name,
                      price: product.price,
                      image: imageUrl,
                      description: product.description,
                    );
                    provider.toggleFavorite(savedProduct);
                  },
                );
              },
            ),
          ),

          // Page Indicator (dots)
          Positioned(
            bottom: 12,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildDot(false),
                const SizedBox(width: 5),
                _buildDot(false),
                const SizedBox(width: 5),
                _buildDot(true), // active dot
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDot(bool active) {
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        color: active ? Colors.amber : Colors.white.withValues(alpha: 0.5),
        shape: BoxShape.circle,
      ),
    );
  }

  Widget _buildSizeSelector() {
    return Center(
      child: Wrap(
        spacing: 15,
        runSpacing: 15,
        alignment: WrapAlignment.center,
        children: List.generate(sizes.length, (index) {
          final isSelected = selectedOptionIndex == index;
          return GestureDetector(
            onTap: () {
              setState(() {
                selectedOptionIndex = index;
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 50,
              height: 40,
              decoration: BoxDecoration(
                color: isSelected ? Colors.black : Colors.white,
                borderRadius: BorderRadius.circular(8),
                boxShadow: isSelected
                    ? []
                    : [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 5,
                          offset: const Offset(0, 2),
                        ),
                      ],
              ),
              child: Center(
                child: Text(
                  sizes[index],
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildColorSelector() {
    return Center(
      child: Wrap(
        spacing: 20,
        runSpacing: 15,
        alignment: WrapAlignment.center,
        children: List.generate(rgbColors.length, (index) {
          final color = rgbColors[index];
          final isSelected = selectedOptionIndex == index;

          return GestureDetector(
            onTap: () {
              setState(() {
                selectedOptionIndex = index;
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 45,
              height: 45,
              decoration: BoxDecoration(
                color: color,
                // 3/4 round shape: Three thoroughly rounded corners, one sharp/squared corner
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                  bottomRight: Radius.circular(24),
                  bottomLeft: Radius.circular(
                    6,
                  ), // The 1/4 that makes it unique (teardrop-like)
                ),
                border: isSelected
                    ? Border.all(color: Colors.black, width: 3)
                    : Border.all(color: Colors.transparent, width: 3),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: color.withValues(alpha: 0.6),
                          blurRadius: 12,
                          offset: const Offset(0, 6),
                        ),
                      ]
                    : [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
              ),
              child: isSelected
                  ? const Icon(Icons.check, color: Colors.white, size: 22)
                  : null,
            ),
          );
        }),
      ),
    );
  }

  Widget _buildActionButtons(Product product, bool isBag, String imageUrl) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Save Button
        Consumer<WishlistProvider>(
          builder: (context, provider, child) {
            bool isSaved = provider.isProductSaved(widget.productId);
            return GestureDetector(
              onTap: () {
                final savedProduct = SavedProductModel(
                  id: widget.productId,
                  name: product.name,
                  price: product.price,
                  image: imageUrl,
                  description: product.description,
                );
                provider.toggleFavorite(savedProduct);
              },
              child: Container(
                height: 45,
                width: 120,
                decoration: BoxDecoration(
                  color: isSaved ? Colors.black : Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.black54, width: 1),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      isSaved ? Icons.favorite : Icons.favorite_border,
                      size: 20,
                      color: isSaved ? Colors.white : Colors.black54,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      AppTranslations.translate(context, 'save'),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: isSaved ? Colors.white : Colors.black,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),

        const SizedBox(width: 20),

        // Add to Cart Button
        Expanded(
          child: CustomButton(
            text: AppTranslations.translate(context, 'add_to_cart'),
            onTap: () {
              final selectedSize = isBag
                  ? 'One Size'
                  : sizes[selectedOptionIndex];

              final cartItem = CartItemModel(
                id: '${widget.productId}_$selectedSize',
                productId: widget.productId,
                name: product.name,
                selectedSize: selectedSize,
                price: product.price,
                image: imageUrl,
                quantity: 1,
              );

              Provider.of<CartProvider>(
                context,
                listen: false,
              ).addItem(cartItem);

              _showSuccessDialog(context, product.name);
            },
          ),
        ),
      ],
    );
  }

  void _showSuccessDialog(BuildContext context, String productName) {
    showDialog(
      context: context,
      barrierDismissible: false,
      useRootNavigator: true, // Ensure it's on top of everything
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.check_circle_outline,
              color: Colors.green,
              size: 60,
            ),
            const SizedBox(height: 16),
            const Text(
              'Success!',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Added to cart successfully!',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16),
            ),
          ],
        ),
        actions: [
          Center(
            child: ElevatedButton(
              onPressed: () {
                Navigator.of(ctx, rootNavigator: true).pop(); // Close dialog
                if (!mounted) return;
                // Return to home screen
                Navigator.of(context).pushNamedAndRemoveUntil(
                  '/root',
                  (route) => false,
                  arguments: {'index': 0},
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Continue Shopping'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomBottomNav() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade300, width: 1)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _BottomNavItem(
            icon: Icons.home_outlined,
            label: AppTranslations.translate(context, 'home'),
            isBlack: true,
            onTap: () {
              Navigator.of(context).pushNamedAndRemoveUntil(
                '/root',
                (route) => false,
                arguments: {'index': 0},
              );
            },
          ),
          _BottomNavItem(
            icon: Icons.shopping_cart_outlined,
            label: AppTranslations.translate(context, 'cart'),
            onTap: () {
              Navigator.of(context).pushNamedAndRemoveUntil(
                '/root',
                (route) => false,
                arguments: {'index': 1},
              );
            },
          ),
          _BottomNavItem(
            icon: Icons.favorite_border,
            label: AppTranslations.translate(context, 'saved'),
            onTap: () {
              Navigator.of(context).pushNamedAndRemoveUntil(
                '/root',
                (route) => false,
                arguments: {'index': 2},
              );
            },
          ),
          _BottomNavItem(
            icon: Icons.person_outline,
            label: AppTranslations.translate(context, 'profile'),
            onTap: () {
              Navigator.of(context).pushNamedAndRemoveUntil(
                '/root',
                (route) => false,
                arguments: {'index': 3},
              );
            },
          ),
        ],
      ),
    );
  }
}

class _BottomNavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isBlack;
  final VoidCallback? onTap;

  const _BottomNavItem({
    required this.icon,
    required this.label,
    this.isBlack = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: isBlack ? Colors.black : Colors.black87),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isBlack ? FontWeight.bold : FontWeight.w600,
              color: isBlack ? Colors.black : Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}
