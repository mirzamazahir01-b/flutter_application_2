import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/cart_item.dart';
import '../providers/cart_provider.dart';
import '../widgets/custom_button.dart';
import '../utils/currency_formatter.dart';
import '../utils/translations.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F2),
      body: SafeArea(
        child: Consumer<CartProvider>(
          builder: (context, provider, _) {
            final cartItems = provider.cartItems;
            final totalItems = provider.totalCartItems;

            return Column(
              children: [
                // ── Header ─────────────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 12.0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GestureDetector(
                        onTap: () {
                          if (Navigator.canPop(context)) {
                            Navigator.pop(context);
                          } else {
                            Navigator.of(context).pushReplacementNamed(
                              '/root',
                              arguments: {'index': 0},
                            );
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.black, width: 1.5),
                          ),
                          child: const Icon(
                            Icons.arrow_back,
                            color: Colors.black,
                            size: 18,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            AppTranslations.translate(context, 'my_cart'),
                            style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'serif',
                            ),
                          ),
                          Text(
                            '$totalItems ${AppTranslations.translate(context, totalItems == 1 ? 'item' : 'items')}',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // ── Body ───────────────────────────────────────────────────
                Expanded(
                  child: cartItems.isEmpty
                      ? _buildEmptyState(context)
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          itemCount: cartItems.length,
                          itemBuilder: (context, index) =>
                              _CartItemCard(item: cartItems[index]),
                        ),
                ),

                // ── Summary + CTA ──────────────────────────────────────────
                if (cartItems.isNotEmpty) ...[
                  _SummarySection(provider: provider),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: CustomButton(
                      text: AppTranslations.translate(
                        context,
                        'proceed_checkout',
                      ),
                      icon: Icons.arrow_forward,
                      onTap: () => Navigator.pushNamed(context, '/checkout'),
                    ),
                  ),
                  const SizedBox(height: 28),
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.shopping_bag_outlined,
            size: 80,
            color: Colors.grey.shade300,
          ),
          const SizedBox(height: 20),
          Text(
            AppTranslations.translate(context, 'cart_empty'),
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              fontFamily: 'serif',
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            AppTranslations.translate(context, 'add_items_start'),
            style: const TextStyle(fontSize: 14, color: Colors.black38),
          ),
        ],
      ),
    );
  }
}

// ── Cart Item Card ────────────────────────────────────────────────────────────

class _CartItemCard extends StatelessWidget {
  final CartItemModel item;
  const _CartItemCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<CartProvider>(context, listen: false);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      height: 130,
      decoration: BoxDecoration(
        color: const Color(0xFFEBEBEB),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.black26, width: 0.8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── Product Image ─────────────────────────────────
          ClipRRect(
            borderRadius: const BorderRadius.horizontal(
              left: Radius.circular(12),
            ),
            child: SizedBox(
              width: 110,
              child: item.image.startsWith('http')
                  ? Image.network(
                      item.image,
                      fit: BoxFit.cover,
                      errorBuilder: (ctx, e, st) => _imageFallback(),
                    )
                  : Image.asset(
                      item.image,
                      fit: BoxFit.cover,
                      errorBuilder: (ctx, e, st) => _imageFallback(),
                    ),
            ),
          ),

          // ── Item Details ──────────────────────────────────
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Name
                  Text(
                    item.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontFamily: 'serif',
                      fontSize: 14,
                      color: Colors.black87,
                    ),
                  ),

                  // Size + Color row
                  Row(
                    children: [
                      _Tag(
                        label:
                            '${AppTranslations.translate(context, 'size_label')}: ${item.selectedSize}',
                      ),
                      if (item.selectedColor.isNotEmpty) ...[
                        const SizedBox(width: 6),
                        _Tag(label: item.selectedColor),
                      ],
                    ],
                  ),

                  // Price + Quantity controls
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        CurrencyFormatter.format(context, item.itemTotal),
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontFamily: 'serif',
                          fontSize: 15,
                          color: Colors.black,
                        ),
                      ),

                      // Quantity stepper
                      Row(
                        children: [
                          _StepperButton(
                            icon: Icons.remove,
                            onTap: () => provider.decreaseQuantity(item),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: Text(
                              '${item.quantity}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                          ),
                          _StepperButton(
                            icon: Icons.add,
                            onTap: () => provider.increaseQuantity(item),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // ── Delete button ─────────────────────────────────
          GestureDetector(
            onTap: () => provider.removeItem(item.id),
            child: const Padding(
              padding: EdgeInsets.only(right: 10, top: 10),
              child: Icon(Icons.close, size: 18, color: Colors.black45),
            ),
          ),
        ],
      ),
    );
  }

  Widget _imageFallback() => Container(
    color: Colors.grey.shade200,
    child: const Icon(Icons.image_not_supported, color: Colors.grey),
  );
}

// ── Small helpers ─────────────────────────────────────────────────────────────

class _Tag extends StatelessWidget {
  final String label;
  const _Tag({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.black12),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 11, color: Colors.black54),
      ),
    );
  }
}

class _StepperButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _StepperButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.black26),
        ),
        child: Icon(icon, size: 16, color: Colors.black87),
      ),
    );
  }
}

// ── Summary Section ───────────────────────────────────────────────────────────

class _SummarySection extends StatelessWidget {
  final CartProvider provider;
  const _SummarySection({required this.provider});

  @override
  Widget build(BuildContext context) {
    final subtotal = provider.subtotal;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.black12),
        ),
        child: Column(
          children: [
            _SummaryRow(
              label: AppTranslations.translate(context, 'subtotal'),
              value: CurrencyFormatter.format(context, subtotal),
            ),
            const SizedBox(height: 8),
            _SummaryRow(
              label: AppTranslations.translate(context, 'shipping'),
              value: AppTranslations.translate(context, 'free'),
              isGrey: true,
            ),
            const SizedBox(height: 10),
            const Divider(thickness: 0.8),
            const SizedBox(height: 6),
            _SummaryRow(
              label: AppTranslations.translate(context, 'total'),
              value: CurrencyFormatter.format(context, subtotal),
              bold: true,
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;
  final bool isGrey;
  const _SummaryRow({
    required this.label,
    required this.value,
    this.bold = false,
    this.isGrey = false,
  });

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontSize: 15,
      fontFamily: 'serif',
      fontWeight: bold ? FontWeight.w900 : FontWeight.bold,
      color: isGrey ? Colors.grey : Colors.black87,
    );
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: style),
        Text(value, style: style),
      ],
    );
  }
}
