import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/order_model.dart';
import '../widgets/custom_button.dart';
import 'orders_screen.dart';

class SuccessScreen extends StatelessWidget {
  const SuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Get the order from arguments instead of looking in the provider (more reliable)
    final order = ModalRoute.of(context)!.settings.arguments as OrderModel?;
    
    final totalAmount = order?.totalAmount ?? 0.0;
    final refNumber = order != null ? '#${order.orderId.toUpperCase().substring(0, 8)}' : 'N/A';
    final dateStr = order != null ? DateFormat('yyyy-MM-dd').format(order.createdAt) : 'N/A';
    final deliveryDateStr = order != null ? DateFormat('yyyy-MM-dd').format(order.deliveryDate) : 'N/A';
    final paymentMethod = order?.paymentMethod ?? 'N/A';
    final address = order?.address ?? 'N/A';
    final phone = order?.phone ?? 'N/A';

    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F2),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 30.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 16),
                // Back Button Row
                Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.of(context).pushNamedAndRemoveUntil('/root', (route) => false),
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.black, width: 1.5),
                        ),
                        child: const Icon(
                          Icons.arrow_back,
                          color: Colors.black,
                          size: 16,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 60),

                // Green Circle with Checkmark
                Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFF4DB683),
                      width: 3.5,
                    ), // Green border
                  ),
                  child: const Icon(
                    Icons.check,
                    color: Color(0xFF4DB683),
                    size: 50,
                  ),
                ),

                const SizedBox(height: 20),

                // texts
                const Text(
                  'Payment Success!',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    fontFamily: 'serif',
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Rs.${totalAmount.toInt()}',
                  style: const TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.w900,
                    fontFamily: 'serif',
                  ),
                ),

                const SizedBox(height: 20),

                const Divider(color: Colors.black54, thickness: 1),

                const SizedBox(height: 20),

                // Details
                _buildDetailRow('Ref Number', refNumber),
                const SizedBox(height: 16),
                _buildDetailRow('Date', dateStr),
                const SizedBox(height: 16),
                _buildDetailRow('Payment', paymentMethod),
                const SizedBox(height: 16),
                _buildDetailRow('Delivery Date', deliveryDateStr),

                const SizedBox(height: 30),

                // Address Rectangle
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.black54, width: 1.5),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Address',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'serif',
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        address,
                        style: const TextStyle(
                          fontSize: 12,
                          fontFamily: 'serif',
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Contact Number Rectangle
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.black54, width: 1.5),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Contact Number',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'serif',
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        phone,
                        style: const TextStyle(
                          fontSize: 12,
                          fontFamily: 'serif',
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),

                // View My Orders Button
                CustomButton(
                  text: 'View My Orders',
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (context) => const OrdersScreen()),
                    );
                  },
                ),

                const SizedBox(height: 16),

                // Continue Shopping Button
                CustomButton(
                  text: 'Continue Shopping',
                  backgroundColor: Colors.white,
                  textColor: Colors.black,
                  onTap: () {
                    Navigator.of(
                      context,
                    ).pushNamedAndRemoveUntil('/root', (route) => false);
                  },
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            fontFamily: 'serif',
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            fontFamily: 'serif',
          ),
        ),
      ],
    );
  }
}
