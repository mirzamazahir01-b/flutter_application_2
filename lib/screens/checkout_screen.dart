import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../providers/order_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/address_provider.dart';
import '../providers/payment_method_provider.dart';
import '../widgets/custom_button.dart';
import '../utils/card_formatter.dart';
import '../utils/currency_formatter.dart';
import '../utils/translations.dart';
import 'package:flutter/services.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  String selectedPaymentMethod = 'Card';
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();

  // Card details
  final _cardNumberController = TextEditingController();
  final _expiryController = TextEditingController();
  final _cvvController = TextEditingController();
  final _cardHolderController = TextEditingController();

  @override
  void dispose() {
    _addressController.dispose();
    _phoneController.dispose();
    _cardNumberController.dispose();
    _expiryController.dispose();
    _cvvController.dispose();
    _cardHolderController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cartProvider = Provider.of<CartProvider>(context);
    final orderProvider = Provider.of<OrderProvider>(context);
    final authProvider = Provider.of<AppAuthProvider>(context);
    final subtotal = cartProvider.totalAmount;

    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F2),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 24.0,
              vertical: 16.0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      AppTranslations.translate(context, 'checkout'),
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        fontFamily: 'serif',
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: Text(
                        AppTranslations.translate(context, 'cancel'),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 30),

                // Stepper
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Row(
                    children: [
                      _buildStepCircle(
                        child: const Icon(
                          Icons.check,
                          color: Colors.white,
                          size: 24,
                        ),
                        bgColor: Colors.black,
                        borderColor: Colors.black,
                      ),
                      Expanded(
                        child: Container(height: 1, color: Colors.black),
                      ),
                      _buildStepCircle(
                        child: const Text(
                          '2',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'serif',
                          ),
                        ),
                        bgColor: const Color(0xFFBDBDBD),
                        borderColor: Colors.transparent,
                      ),
                      Expanded(
                        child: Container(height: 1, color: Colors.black),
                      ),
                      _buildStepCircle(
                        child: const Text(
                          '3',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'serif',
                          ),
                        ),
                        bgColor: Colors.transparent,
                        borderColor: Colors.black,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 40),

                // Contact Details Title
                Center(
                  child: Text(
                    AppTranslations.translate(context, 'contact_details'),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      fontFamily: 'serif',
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Saved Addresses Selection
                Consumer<AddressProvider>(
                  builder: (context, addressProvider, _) {
                    final addresses = addressProvider.addresses;
                    if (addresses.isEmpty) return const SizedBox.shrink();

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppTranslations.translate(context, 'saved_addresses'),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.black54,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Column(
                          children: addresses.map((addr) {
                            bool isSelected =
                                _addressController.text == addr.addressLine;
                            return GestureDetector(
                              onTap: () {
                                setState(() {
                                  _addressController.text = addr.addressLine;
                                  _phoneController.text = addr.phone;
                                });
                              },
                              child: Container(
                                width: double.infinity,
                                margin: const EdgeInsets.only(bottom: 10),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: isSelected
                                        ? Colors.black
                                        : Colors.transparent,
                                    width: 2,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          addr.type,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w900,
                                            fontSize: 13,
                                          ),
                                        ),
                                        if (isSelected)
                                          const Icon(
                                            Icons.check_circle,
                                            size: 16,
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      addr.addressLine,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Colors.black54,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    Text(
                                      addr.phone,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: Colors.black38,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 6),
                      ],
                    );
                  },
                ),

                Text(
                  AppTranslations.translate(context, 'address_label'),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'serif',
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 8),
                _buildSimpleTextField('Enter your address', _addressController),

                const SizedBox(height: 16),
                Text(
                  AppTranslations.translate(context, 'phone_label'),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'serif',
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 8),
                _buildSimpleTextField(
                  'Enter your phone number',
                  _phoneController,
                  keyboardType: TextInputType.phone,
                ),

                const SizedBox(height: 32),

                // Payment Details Title
                Center(
                  child: Text(
                    AppTranslations.translate(context, 'payment_details'),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      fontFamily: 'serif',
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Payment Options
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildPaymentToggleButton(
                      AppTranslations.translate(context, 'cod'),
                      selectedPaymentMethod == 'COD',
                    ),
                    const SizedBox(width: 16),
                    _buildPaymentToggleButton(
                      AppTranslations.translate(context, 'card'),
                      selectedPaymentMethod == 'Card',
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Saved Cards Selection
                if (selectedPaymentMethod == 'Card')
                  Consumer<PaymentMethodProvider>(
                    builder: (context, paymentProvider, _) {
                      final cards = paymentProvider.paymentMethods
                          .where((p) => p.type != 'UPI')
                          .toList();
                      if (cards.isEmpty) return const SizedBox.shrink();

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppTranslations.translate(context, 'saved_cards'),
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.black54,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Column(
                            children: cards.map((card) {
                              bool isSelected =
                                  _cardNumberController.text == card.number;
                              return GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _cardNumberController.text = card.number;
                                    _expiryController.text = card.expiry;
                                    _cardHolderController.text = card.holder;
                                    _cvvController.text =
                                        '***'; // Dummy CVV for saved cards
                                  });
                                },
                                child: Container(
                                  width: double.infinity,
                                  margin: const EdgeInsets.only(bottom: 8),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: isSelected
                                          ? Colors.black
                                          : Colors.transparent,
                                      width: 2,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        card.logo == 'VISA'
                                            ? Icons.credit_card
                                            : Icons.credit_card_outlined,
                                        size: 20,
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Text(
                                              card.number,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 13,
                                              ),
                                            ),
                                            Text(
                                              card.holder,
                                              style: const TextStyle(
                                                fontSize: 11,
                                                color: Colors.black54,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      if (isSelected)
                                        const Icon(
                                          Icons.check_circle,
                                          size: 16,
                                        ),
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 10),
                        ],
                      );
                    },
                  ),

                // Card Details (Only show if Card is selected)
                if (selectedPaymentMethod == 'Card') ...[
                  Text(
                    AppTranslations.translate(context, 'card_number_label'),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'serif',
                      color: Colors.black54,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _buildSimpleTextField(
                    '1234 **** **** 5678',
                    _cardNumberController,
                    keyboardType: TextInputType.number,
                    formatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      CardNumberInputFormatter(),
                    ],
                    maxLength: 19,
                  ),

                  const SizedBox(height: 16),

                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppTranslations.translate(
                                context,
                                'expiry_label',
                              ),
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'serif',
                                color: Colors.black54,
                              ),
                            ),
                            const SizedBox(height: 8),
                            _buildSimpleTextField(
                              'MM / YY',
                              _expiryController,
                              keyboardType: TextInputType.number,
                              formatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                CardExpiryInputFormatter(),
                              ],
                              maxLength: 5,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppTranslations.translate(context, 'cvv_label'),
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'serif',
                                color: Colors.black54,
                              ),
                            ),
                            const SizedBox(height: 8),
                            _buildSimpleTextField(
                              '***',
                              _cvvController,
                              keyboardType: TextInputType.number,
                              formatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              maxLength: 3,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  Text(
                    AppTranslations.translate(context, 'cardholder_name_label'),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'serif',
                      color: Colors.black54,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _buildSimpleTextField('Full Name', _cardHolderController),
                ],

                const SizedBox(height: 30),

                // Order Summary Row
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        AppTranslations.translate(context, 'order_total'),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black54,
                          fontFamily: 'serif',
                        ),
                      ),
                      Text(
                        CurrencyFormatter.format(context, subtotal),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          fontFamily: 'serif',
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                if (orderProvider.errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Text(
                      orderProvider.errorMessage!,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),

                // Place Order Button
                Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: orderProvider.isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : CustomButton(
                          text: AppTranslations.translate(
                            context,
                            'place_order',
                          ),
                          icon: Icons.arrow_forward_outlined,
                          onTap: () async {
                            if (_addressController.text.trim().isEmpty ||
                                _phoneController.text.trim().isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Please fill contact details'),
                                ),
                              );
                              return;
                            }

                            final order = await orderProvider.placeOrder(
                              userId: authProvider.user!.uid,
                              items: cartProvider.cartItems.toList(),
                              address: _addressController.text.trim(),
                              phone: _phoneController.text.trim(),
                              paymentMethod: selectedPaymentMethod,
                              cardNumber: selectedPaymentMethod == 'Card'
                                  ? _cardNumberController.text
                                  : null,
                            );

                            if (!context.mounted) return;

                            if (order != null) {
                              // Cart is already cleared by CheckoutService batch
                              Navigator.pushNamed(
                                context,
                                '/success',
                                arguments: order,
                              );
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    orderProvider.errorMessage ??
                                        'Payment failed. Please try again.',
                                  ),
                                ),
                              );
                            }
                          },
                        ),
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStepCircle({
    required Widget child,
    required Color bgColor,
    required Color borderColor,
  }) {
    return Container(
      width: 45,
      height: 45,
      decoration: BoxDecoration(
        color: bgColor,
        shape: BoxShape.circle,
        border: Border.all(color: borderColor, width: 1.5),
      ),
      alignment: Alignment.center,
      child: child,
    );
  }

  Widget _buildSimpleTextField(
    String hint,
    TextEditingController controller, {
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? formatters,
    int? maxLength,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        inputFormatters: formatters,
        maxLength: maxLength,
        decoration: InputDecoration(
          counterText: '',
          hintText: hint,
          hintStyle: const TextStyle(
            color: Colors.grey,
            fontWeight: FontWeight.w600,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 16,
          ),
        ),
      ),
    );
  }

  Widget _buildPaymentToggleButton(String text, bool isSelected) {
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedPaymentMethod = text;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? Colors.black : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            fontFamily: 'serif',
            color: isSelected ? Colors.black : Colors.black54,
          ),
        ),
      ),
    );
  }
}
