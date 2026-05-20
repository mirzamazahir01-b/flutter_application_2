import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'orders_screen.dart';
import 'reviews_screen.dart';
import 'address_screen.dart';
import 'payment_screen.dart';
import 'settings_screen.dart';
import '../utils/fade_page_route.dart';
import '../providers/auth_provider.dart';
import 'package:image_picker/image_picker.dart';
import '../utils/translations.dart';
import 'dart:io';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _navigate(BuildContext context, Widget screen) {
    Navigator.of(context).push(FadePageRoute(page: screen));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFD9D9D9),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Back Button and Header
              Padding(
                padding: const EdgeInsets.only(
                  left: 24.0,
                  top: 20.0,
                  bottom: 20.0,
                  right: 24.0,
                ),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.of(
                        context,
                      ).pushNamedAndRemoveUntil('/root', (route) => false),
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.black, width: 1.5),
                        ),
                        child: const Icon(
                          Icons.arrow_back,
                          color: Colors.black,
                          size: 20,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Text(
                      'My Profile',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        color: Colors.black,
                        fontFamily: 'serif',
                      ),
                    ),
                  ],
                ),
              ),

              // Profile Avatar + Info
              Consumer<AppAuthProvider>(
                builder: (context, auth, _) {
                  final user = auth.user;
                  final name = user?.name ?? 'Guest';
                  final email = user?.email ?? 'Not logged in';
                  final membership = user?.membership ?? 'Bronze Member';
                  return Center(
                    child: Column(
                      children: [
                        Stack(
                          children: [
                            Container(
                              width: 120,
                              height: 120,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 4,
                                ),
                                color: Colors.grey.shade300,
                                image: user?.profileImageUrl != null
                                    ? DecorationImage(
                                        image: NetworkImage(
                                          user!.profileImageUrl!,
                                        ),
                                        fit: BoxFit.cover,
                                      )
                                    : (user?.email == 'admin@gmail.com' ||
                                              user?.name.toLowerCase() ==
                                                  'admin'
                                          ? const DecorationImage(
                                              image: AssetImage(
                                                'lib/assets/images/profile/m.jpeg',
                                              ),
                                              fit: BoxFit.cover,
                                            )
                                          : null),
                              ),
                              child:
                                  user?.profileImageUrl == null &&
                                      user?.email != 'admin@gmail.com' &&
                                      user?.name.toLowerCase() != 'admin'
                                  ? const Center(
                                      child: Icon(
                                        Icons.person,
                                        size: 60,
                                        color: Colors.white,
                                      ),
                                    )
                                  : null,
                            ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: PopupMenuButton<String>(
                                onSelected: (value) async {
                                  if (value == 'change_photo') {
                                    final picker = ImagePicker();
                                    final image = await picker.pickImage(
                                      source: ImageSource.gallery,
                                      imageQuality: 70,
                                    );
                                    if (image != null && context.mounted) {
                                      await auth.uploadProfileImage(
                                        File(image.path),
                                      );
                                      if (context.mounted &&
                                          auth.errorMessage != null) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(auth.errorMessage!),
                                            backgroundColor: Colors.red,
                                          ),
                                        );
                                      }
                                    }
                                  }
                                },
                                itemBuilder: (BuildContext context) => [
                                  const PopupMenuItem<String>(
                                    value: 'change_photo',
                                    child: Row(
                                      children: [
                                        Icon(Icons.add, size: 18),
                                        SizedBox(width: 8),
                                        Text('Change Photo'),
                                      ],
                                    ),
                                  ),
                                ],
                                child: Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 2,
                                    ),
                                  ),
                                  child: Center(
                                    child: Container(
                                      width: 24,
                                      height: 24,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: Colors.black.withValues(
                                          alpha: 0.5,
                                        ),
                                      ),
                                      child: const Icon(
                                        Icons.add,
                                        color: Colors.white,
                                        size: 16,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            if (auth.isLoading)
                              Positioned.fill(
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.3),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Center(
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          name,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          email,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE0E0E0),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.white, width: 1.5),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.star,
                                size: 16,
                                color: Colors.black,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                membership,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w900,
                                  fontFamily: 'serif',
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),

              const SizedBox(height: 28),

              // ── Reviews pill button ──────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: InkWell(
                  borderRadius: BorderRadius.circular(30),
                  onTap: () => _navigate(context, const ReviewsScreen()),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 28,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          AppTranslations.translate(context, 'reviews'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 28),

              // ── Menu Options ─────────────────────────────────────
              Column(
                children: [
                  _buildOptionItem(
                    context,
                    Icons.inventory_2,
                    Colors.black,
                    AppTranslations.translate(context, 'my_orders'),
                    onTap: () => _navigate(context, const OrdersScreen()),
                  ),
                  const Divider(height: 1, thickness: 1, color: Colors.black26),
                  _buildOptionItem(
                    context,
                    Icons.location_on,
                    Colors.black,
                    AppTranslations.translate(context, 'saved_addresses'),
                    onTap: () => _navigate(context, const AddressScreen()),
                  ),
                  const Divider(height: 1, thickness: 1, color: Colors.black26),
                  _buildOptionItem(
                    context,
                    Icons.credit_card,
                    Colors.black,
                    AppTranslations.translate(context, 'payment_methods'),
                    onTap: () => _navigate(context, const PaymentScreen()),
                  ),
                  const Divider(height: 1, thickness: 1, color: Colors.black26),
                  _buildOptionItem(
                    context,
                    Icons.settings,
                    Colors.black,
                    AppTranslations.translate(context, 'settings'),
                    onTap: () => _navigate(context, const SettingsScreen()),
                  ),
                  const Divider(height: 1, thickness: 1, color: Colors.black26),
                ],
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOptionItem(
    BuildContext context,
    IconData icon,
    Color iconColor,
    String title, {
    bool isSignOut = false,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap ?? () {},
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
        child: Row(
          children: [
            Icon(icon, color: iconColor, size: 28),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: isSignOut ? FontWeight.w900 : FontWeight.w500,
                ),
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.black, size: 24),
          ],
        ),
      ),
    );
  }
}
