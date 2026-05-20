import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/payment_method_provider.dart';
import '../providers/auth_provider.dart';
import '../models/payment_method_model.dart';
import '../utils/card_formatter.dart';
import 'package:flutter/services.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  int _selectedCard = 0;

  void _showAddCardForm() {
    final holderController = TextEditingController();
    final numberController = TextEditingController();
    final expiryController = TextEditingController();
    final cvvController = TextEditingController();
    String cardType = 'VISA';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 24,
            right: 24,
            top: 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Add New Card',
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, fontFamily: 'serif'),
                    ),
                    IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
                  ],
                ),
                const SizedBox(height: 24),
                _buildField('CARD HOLDER NAME', holderController),
                const SizedBox(height: 16),
                _buildField('CARD NUMBER', numberController, keyboardType: TextInputType.number, hint: '**** **** **** 1234', formatters: [FilteringTextInputFormatter.digitsOnly, CardNumberInputFormatter()], maxLength: 19),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(child: _buildField('EXPIRY DATE', expiryController, hint: 'MM/YY', formatters: [FilteringTextInputFormatter.digitsOnly, CardExpiryInputFormatter()], maxLength: 5)),
                    const SizedBox(width: 16),
                    Expanded(child: _buildField('CVV', cvvController, keyboardType: TextInputType.number, hint: '***', formatters: [FilteringTextInputFormatter.digitsOnly], maxLength: 3)),
                  ],
                ),
                const SizedBox(height: 24),
                const Text('CARD TYPE', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black54)),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildTypeChip('VISA', cardType, (val) => setModalState(() => cardType = val)),
                      const SizedBox(width: 8),
                      _buildTypeChip('MASTERCARD', cardType, (val) => setModalState(() => cardType = val)),
                      const SizedBox(width: 8),
                      _buildTypeChip('AMEX', cardType, (val) => setModalState(() => cardType = val)),
                      const SizedBox(width: 8),
                      _buildTypeChip('DISCOVER', cardType, (val) => setModalState(() => cardType = val)),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: () {
                      final auth = Provider.of<AppAuthProvider>(context, listen: false);
                      if (auth.user == null) return;

                      final newCard = PaymentMethodModel(
                        paymentId: '',
                        userId: auth.user!.uid,
                        type: cardType,
                        number: numberController.text.trim(),
                        holder: holderController.text.trim(),
                        expiry: expiryController.text.trim(),
                        logo: cardType,
                      );

                      Provider.of<PaymentMethodProvider>(context, listen: false).addPaymentMethod(auth.user!.uid, newCard);
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('SAVE CARD', style: TextStyle(fontWeight: FontWeight.w900)),
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showAddUpiForm() {
    final upiController = TextEditingController();
    final nameController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 24,
          right: 24,
          top: 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Add UPI ID',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, fontFamily: 'serif'),
                ),
                IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
              ],
            ),
            const SizedBox(height: 24),
            _buildField('UPI ID', upiController, hint: 'username@bank'),
            const SizedBox(height: 16),
            _buildField('ACCOUNT HOLDER NAME', nameController),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                onPressed: () {
                  final auth = Provider.of<AppAuthProvider>(context, listen: false);
                  if (auth.user == null) return;

                  final newUpi = PaymentMethodModel(
                    paymentId: '',
                    userId: auth.user!.uid,
                    type: 'UPI',
                    number: upiController.text.trim(),
                    holder: nameController.text.trim(),
                    expiry: 'N/A',
                    logo: 'UPI',
                  );

                  Provider.of<PaymentMethodProvider>(context, listen: false).addPaymentMethod(auth.user!.uid, newUpi);
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('SAVE UPI ID', style: TextStyle(fontWeight: FontWeight.w900)),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  void _showSuccessMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.green.shade700),
    );
  }

  Widget _buildField(String label, TextEditingController controller, {TextInputType keyboardType = TextInputType.text, String? hint, List<TextInputFormatter>? formatters, int? maxLength}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black54)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          inputFormatters: formatters,
          maxLength: maxLength,
          style: const TextStyle(fontWeight: FontWeight.w600),
          decoration: InputDecoration(
            counterText: '',
            hintText: hint,
            filled: true,
            fillColor: Colors.grey.shade100,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
        ),
      ],
    );
  }

  Widget _buildTypeChip(String label, String selected, Function(String) onSelect) {
    bool isSelected = selected == label;
    return GestureDetector(
      onTap: () => onSelect(label),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? Colors.black : Colors.white,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: isSelected ? Colors.black : Colors.black12),
        ),
        child: Text(
          label,
          style: TextStyle(color: isSelected ? Colors.white : Colors.black, fontWeight: FontWeight.bold, fontSize: 13),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Payment Methods',
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w800, fontSize: 20),
        ),
        centerTitle: false,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: Colors.black12),
        ),
      ),
      body: Consumer<PaymentMethodProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator(color: Colors.black));
          }

          final cards = provider.paymentMethods.where((p) => p.type != 'UPI').toList();
          final upiMethods = provider.paymentMethods.where((p) => p.type == 'UPI').toList();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Saved Cards Section
              const _SectionTitle(title: 'Saved Cards'),
              const SizedBox(height: 12),
              SizedBox(
                height: 180,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: cards.length + 1,
                  itemBuilder: (context, index) {
                    if (index == cards.length) {
                      return _AddCardButton(onTap: _showAddCardForm);
                    }
                    return _CreditCard(
                      card: cards[index],
                      isSelected: _selectedCard == index,
                      onTap: () => setState(() => _selectedCard = index),
                      onDelete: () {
                        final auth = Provider.of<AppAuthProvider>(context, listen: false);
                        if (auth.user != null) {
                          provider.deletePaymentMethod(auth.user!.uid, cards[index].paymentId);
                        }
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 24),

              // UPI Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const _SectionTitle(title: 'UPI Accounts'),
                  IconButton(
                    onPressed: _showAddUpiForm,
                    icon: const Icon(Icons.add_circle_outline, size: 20),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (upiMethods.isEmpty)
                const Text('No UPI methods added.', style: TextStyle(color: Colors.black54)),
              ...upiMethods.map((upi) => _UpiTile(upi: upi)),
              const SizedBox(height: 24),

          // Net Banking
          const _SectionTitle(title: 'Other Options'),
          const SizedBox(height: 12),
          _OtherPaymentTile(
            icon: Icons.account_balance_rounded,
            title: 'Net Banking',
            subtitle: 'All major banks supported',
            onTap: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Select Bank', style: TextStyle(fontWeight: FontWeight.bold, fontFamily: 'serif')),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ListTile(
                        title: const Text('State Bank', style: TextStyle(fontWeight: FontWeight.w600)),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () { Navigator.pop(context); _showSuccessMessage('Bank linked successfully'); }
                      ),
                      ListTile(
                        title: const Text('HDFC Bank', style: TextStyle(fontWeight: FontWeight.w600)),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () { Navigator.pop(context); _showSuccessMessage('Bank linked successfully'); }
                      ),
                      ListTile(
                        title: const Text('ICICI Bank', style: TextStyle(fontWeight: FontWeight.w600)),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () { Navigator.pop(context); _showSuccessMessage('Bank linked successfully'); }
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          _OtherPaymentTile(
            icon: Icons.local_atm_rounded,
            title: 'Cash on Delivery',
            subtitle: 'Pay when you receive',
            onTap: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Cash on Delivery', style: TextStyle(fontWeight: FontWeight.bold, fontFamily: 'serif')),
                  content: const Text('COD is available for all orders above Rs.500. Ensure you have exact change at delivery.'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Got it', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              );
            },
          ),
              const SizedBox(height: 80),
            ],
          );
        },
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Colors.black87),
    );
  }
}

class _CreditCard extends StatelessWidget {
  final PaymentMethodModel card;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _CreditCard({required this.card, required this.isSelected, required this.onTap, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPress: () {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Remove Card', style: TextStyle(fontWeight: FontWeight.bold, fontFamily: 'serif')),
            content: const Text('Are you sure you want to remove this payment method?'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel', style: TextStyle(color: Colors.black54))),
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  onDelete();
                },
                child: const Text('Remove', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        );
      },
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 260,
        margin: const EdgeInsets.only(right: 14),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: card.logo == 'VISA' 
                ? [const Color(0xFF1A1A2E), const Color(0xFF16213E)]
                : card.logo == 'MASTERCARD'
                    ? [const Color(0xFF2D1B69), const Color(0xFF11998E)]
                    : card.logo == 'AMEX'
                        ? [const Color(0xFF1E3C72), const Color(0xFF2A5298)]
                        : [const Color(0xFFF09819), const Color(0xFFEDDE5D)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(18),
          border: isSelected
              ? Border.all(color: Colors.black, width: 2.5)
              : Border.all(color: Colors.transparent, width: 2.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  card.logo,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: card.logo == 'VISA' ? 22 : 16,
                    fontWeight: FontWeight.w900,
                    fontStyle: FontStyle.italic,
                    letterSpacing: card.logo == 'VISA' ? 2 : 0,
                  ),
                ),
                Row(
                  children: [
                    if (isSelected)
                      Container(
                        padding: const EdgeInsets.all(4),
                        margin: const EdgeInsets.only(right: 8),
                        decoration: const BoxDecoration(
                          color: Colors.black,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.check, color: Colors.white, size: 12),
                      ),
                    GestureDetector(
                      onTap: () {
                        showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Remove Card', style: TextStyle(fontWeight: FontWeight.bold, fontFamily: 'serif')),
                            content: const Text('Are you sure you want to remove this payment method?'),
                            actions: [
                              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel', style: TextStyle(color: Colors.black54))),
                              TextButton(
                                onPressed: () {
                                  Navigator.pop(context);
                                  onDelete();
                                },
                                child: const Text('Remove', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                              ),
                            ],
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.delete_outline, color: Colors.white, size: 16),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const Spacer(),
            Text(
              card.number,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('CARD HOLDER', style: TextStyle(color: Colors.white54, fontSize: 9, letterSpacing: 1)),
                    Text(card.holder, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text('EXPIRES', style: TextStyle(color: Colors.white54, fontSize: 9, letterSpacing: 1)),
                    Text(card.expiry, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AddCardButton extends StatelessWidget {
  final VoidCallback onTap;
  const _AddCardButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 160,
        margin: const EdgeInsets.only(right: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.grey.shade200, width: 2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.add_rounded, color: Colors.black, size: 28),
            ),
            const SizedBox(height: 10),
            const Text(
              'Add New Card',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: Colors.black87),
            ),
          ],
        ),
      ),
    );
  }
}

class _UpiTile extends StatelessWidget {
  final PaymentMethodModel upi;
  const _UpiTile({required this.upi});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, 3)),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(upi.logo.contains('Google') ? Icons.account_balance_wallet_rounded : Icons.payment_rounded, color: Colors.black, size: 22),
        ),
        title: Text(upi.logo, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
        subtitle: Text(upi.number, style: const TextStyle(fontSize: 12, color: Colors.black38)),
        trailing: const Icon(Icons.chevron_right, color: Colors.black38),
        onTap: () {},
      ),
    );
  }
}


class _OtherPaymentTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _OtherPaymentTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, 3)),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: Colors.black87, size: 22),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12, color: Colors.black38)),
        trailing: const Icon(Icons.chevron_right, color: Colors.black38),
        onTap: onTap,
      ),
    );
  }
}
