import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/luxury_bottom_sheet.dart';
import '../utils/translations.dart';
import '../main.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _pushNotifications = true;
  bool _emailNotifications = false;
  bool _orderUpdates = true;
  bool _promotions = true;
  String? _selectedLanguage;
  String? _selectedCurrency;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = Provider.of<AppAuthProvider>(context, listen: false).user;
      if (user != null) {
        setState(() {
          _selectedLanguage = user.language;
          _selectedCurrency = user.currency;
        });
      }
    });
  }

  void _showChangePasswordDialog(BuildContext context) {
    final controller = TextEditingController();
    LuxuryBottomSheet.show(
      context,
      title: 'Update Password',
      content: TextField(
        controller: controller,
        obscureText: true,
        decoration: InputDecoration(
          labelText: 'New Password',
          labelStyle: TextStyle(color: Colors.grey.shade600, fontWeight: FontWeight.w500),
          prefixIcon: const Icon(Icons.lock_outline, color: Colors.black),
          filled: true,
          fillColor: Colors.grey.shade50,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        ),
      ),
      actionText: 'Update Securely',
      onAction: () async {
        final newPass = controller.text.trim();
        if (newPass.length >= 6) {
          final success = await Provider.of<AppAuthProvider>(context, listen: false).changePassword(newPass);
          if (context.mounted) {
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(success ? 'Password updated successfully' : 'Failed to update password'),
                backgroundColor: success ? Colors.green : Colors.red,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            );
          }
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Password must be at least 6 characters')),
          );
        }
      },
    );
  }

  void _showEditNameDialog(BuildContext context, String currentName) {
    final controller = TextEditingController(text: currentName);
    LuxuryBottomSheet.show(
      context,
      title: 'Identity Update',
      content: TextField(
        controller: controller,
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(
          labelText: 'Full Name',
          labelStyle: TextStyle(color: Colors.grey.shade600, fontWeight: FontWeight.w500),
          prefixIcon: const Icon(Icons.person_outline, color: Colors.black),
          filled: true,
          fillColor: Colors.grey.shade50,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        ),
      ),
      actionText: 'Save Changes',
      onAction: () async {
        final newName = controller.text.trim();
        if (newName.isNotEmpty) {
          await Provider.of<AppAuthProvider>(context, listen: false).updateProfileName(newName);
          if (context.mounted) Navigator.pop(context);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Colors.black,
            size: 20,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          AppTranslations.translate(context, 'settings'),
          style: const TextStyle(
            color: Colors.black, 
            fontWeight: FontWeight.w900, 
            fontSize: 24,
            fontFamily: 'serif',
          ),
        ),
        centerTitle: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Account Overview
          _SettingsSection(
            title: 'Account Overview',
            children: [
              Consumer<AppAuthProvider>(
                builder: (context, auth, _) {
                  final user = auth.user;
                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    leading: CircleAvatar(
                      radius: 25,
                      backgroundColor: Colors.black,
                      child: Text(
                        (user?.name.isNotEmpty ?? false) ? user!.name[0].toUpperCase() : 'U',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                    title: Text(
                      user?.name ?? 'Guest User',
                      style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                    ),
                    subtitle: Text(
                      user?.email ?? 'lulu_guest@fashionmart.com',
                      style: const TextStyle(fontSize: 12, color: Colors.black45),
                    ),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'Verified',
                        style: TextStyle(color: Colors.green.shade700, fontSize: 10, fontWeight: FontWeight.bold),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Notifications
          _SettingsSection(
            title: AppTranslations.translate(context, 'notifications'),
            children: [
              _ToggleTile(
                icon: Icons.notifications_active_rounded,
                iconColor: Colors.black,
                title: AppTranslations.translate(context, 'push_notifications'),
                subtitle: 'Receive app notifications',
                value: _pushNotifications,
                onChanged: (v) {
                  setState(() => _pushNotifications = v);
                  _showNotificationFeedback(context, 'Push Notifications', v);
                },
              ),
              const Divider(height: 1, color: Colors.black12),
              _ToggleTile(
                icon: Icons.email_rounded,
                iconColor: Colors.black,
                title: AppTranslations.translate(context, 'email_notifications'),
                subtitle: 'Updates via email',
                value: _emailNotifications,
                onChanged: (v) {
                  setState(() => _emailNotifications = v);
                  _showNotificationFeedback(context, 'Email Notifications', v);
                },
              ),
              const Divider(height: 1, color: Colors.black12),
              _ToggleTile(
                icon: Icons.local_shipping_rounded,
                iconColor: Colors.black,
                title: AppTranslations.translate(context, 'order_updates'),
                subtitle: 'Track your order status',
                value: _orderUpdates,
                onChanged: (v) {
                  setState(() => _orderUpdates = v);
                  _showNotificationFeedback(context, 'Order Updates', v);
                },
              ),
              const Divider(height: 1, color: Colors.black12),
              _ToggleTile(
                icon: Icons.local_offer_rounded,
                iconColor: Colors.black,
                title: AppTranslations.translate(context, 'promotions'),
                subtitle: 'Deals and discount alerts',
                value: _promotions,
                onChanged: (v) {
                  setState(() => _promotions = v);
                  _showNotificationFeedback(context, 'Offers & Promotions', v);
                },
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Security
          _SettingsSection(
            title: AppTranslations.translate(context, 'security'),
            children: [
              _NavigationTile(
                icon: Icons.person_outline_rounded,
                iconColor: Colors.black,
                title: AppTranslations.translate(context, 'change_username'),
                subtitle: 'Update your display name',
                onTap: () {
                  final auth = Provider.of<AppAuthProvider>(
                    context,
                    listen: false,
                  );
                  if (auth.user != null) {
                    _showEditNameDialog(context, auth.user!.name);
                  }
                },
              ),
              const Divider(height: 1, color: Colors.black12),
              _NavigationTile(
                icon: Icons.lock_rounded,
                iconColor: Colors.black,
                title: AppTranslations.translate(context, 'change_password'),
                subtitle: 'Update your password',
                onTap: () => _showChangePasswordDialog(context),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Preferences
          _SettingsSection(
            title: AppTranslations.translate(context, 'preferences'),
            children: [
              _DropdownTile(
                icon: Icons.language_rounded,
                iconColor: Colors.black,
                title: AppTranslations.translate(context, 'language'),
                value: _selectedLanguage ?? 'English',
                options: const [
                  'English',
                  'Arabic',
                  'Spanish',
                  'French',
                  'Hindi',
                ],
                icons: const {
                  'English': '🇺🇸',
                  'Arabic': '🇸🇦',
                  'Spanish': '🇪🇸',
                  'French': '🇫🇷',
                  'Hindi': '🇮🇳',
                },
                onChanged: (v) {
                  if (v != null) {
                    setState(() => _selectedLanguage = v);
                    Provider.of<AppAuthProvider>(
                      context,
                      listen: false,
                    ).updatePreferences(language: v);
                  }
                },
              ),
              const Divider(height: 1, color: Colors.black12),
              _DropdownTile(
                icon: Icons.currency_exchange_rounded,
                iconColor: Colors.black,
                title: AppTranslations.translate(context, 'currency'),
                value: _selectedCurrency ?? 'LKR',
                options: const [
                  'LKR',
                  'Euro',
                  'US-Dollar',
                  'Saudi Riyal',
                  'Japanese Yen',
                ],
                icons: const {
                  'LKR': '🇱🇰',
                  'Euro': '🇪🇺',
                  'US-Dollar': '🇺🇸',
                  'Saudi Riyal': '🇸🇦',
                  'Japanese Yen': '🇯🇵',
                },
                onChanged: (v) {
                  if (v != null) {
                    setState(() => _selectedCurrency = v);
                    Provider.of<AppAuthProvider>(
                      context,
                      listen: false,
                    ).updatePreferences(currency: v);
                  }
                },
              ),
            ],
          ),
          const SizedBox(height: 16),

          // About
          _SettingsSection(
            title: AppTranslations.translate(context, 'about'),
            children: [
              _NavigationTile(
                icon: Icons.auto_awesome_rounded,
                iconColor: Colors.black,
                title: 'Our Story',
                subtitle: 'The LULU Fashion Journey',
                onTap: () {
                  LuxuryBottomSheet.show(
                    context,
                    title: 'LULU Fashion Mart',
                    content: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Founded in 2024, LULU Mart was born from a desire to bring high-end fashion to everyone.', style: TextStyle(fontWeight: FontWeight.bold)),
                        SizedBox(height: 12),
                        Text('Our mission is to provide a premium, seamless shopping experience that combines cutting-edge technology with timeless style.'),
                      ],
                    ),
                    actionText: 'Inspired',
                    onAction: () => Navigator.pop(context),
                  );
                },
              ),
              const Divider(height: 1, color: Colors.black12),
              _NavigationTile(
                icon: Icons.info_outline_rounded,
                iconColor: Colors.black,
                title: AppTranslations.translate(context, 'app_version'),
                subtitle: 'v2.4.0 (LULU Edition)',
                onTap: () {
                  LuxuryBottomSheet.show(
                    context,
                    title: 'LULU App Info',
                    content: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Version: 2.4.0 (LULU Edition)', style: TextStyle(fontWeight: FontWeight.bold)),
                        SizedBox(height: 8),
                        Text('Build: 2026.04.28.01'),
                        SizedBox(height: 8),
                        Text('Powered by LULU Global Tech.', style: TextStyle(color: Colors.black54)),
                        SizedBox(height: 12),
                        Text('Developed with passion for premium fashion experiences.', style: TextStyle(fontStyle: FontStyle.italic)),
                      ],
                    ),
                    actionText: 'Close',
                    onAction: () => Navigator.pop(context),
                  );
                },
              ),
              const Divider(height: 1, color: Colors.black12),
              _NavigationTile(
                icon: Icons.description_outlined,
                iconColor: Colors.black,
                title: AppTranslations.translate(context, 'terms_of_service'),
                subtitle: 'LULU Mart General Terms',
                onTap: () {
                  LuxuryBottomSheet.show(
                    context,
                    title: 'LULU Terms of Use',
                    content: const SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('1. Order Acceptance', style: TextStyle(fontWeight: FontWeight.bold)),
                          Text('All orders are subject to availability and credit check.'),
                          SizedBox(height: 12),
                          Text('2. Returns Policy', style: TextStyle(fontWeight: FontWeight.bold)),
                          Text('Items can be returned within 7 days in original condition.'),
                          SizedBox(height: 12),
                          Text('3. Pricing', style: TextStyle(fontWeight: FontWeight.bold)),
                          Text('Prices are inclusive of VAT where applicable.'),
                        ],
                      ),
                    ),
                    actionText: 'I Accept',
                    onAction: () => Navigator.pop(context),
                  );
                },
              ),
              const Divider(height: 1, color: Colors.black12),
              _NavigationTile(
                icon: Icons.privacy_tip_outlined,
                iconColor: Colors.black,
                title: AppTranslations.translate(context, 'privacy_policy'),
                subtitle: 'LULU Data Protection',
                onTap: () {
                  LuxuryBottomSheet.show(
                    context,
                    title: 'LULU Data Privacy',
                    content: const SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Your Privacy Matters', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          SizedBox(height: 12),
                          Text('We use your data to:'),
                          Text('• Process and deliver your orders'),
                          Text('• Personalize your shopping experience'),
                          Text('• Provide secure payment processing'),
                          SizedBox(height: 12),
                          Text('We never sell your data to third parties. All information is encrypted using industry standards.'),
                        ],
                      ),
                    ),
                    actionText: 'Got it',
                    onAction: () => Navigator.pop(context),
                  );
                },
              ),
            ],
          ),
          _SettingsSection(
            title: 'Help & Support',
            children: [
              _NavigationTile(
                icon: Icons.help_outline_rounded,
                iconColor: Colors.black,
                title: 'Help Center',
                subtitle: 'FAQs and support guides',
                onTap: () {
                  LuxuryBottomSheet.show(
                    context,
                    title: 'LULU Help Center',
                    content: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Common Questions', style: TextStyle(fontWeight: FontWeight.bold)),
                        SizedBox(height: 8),
                        Text('• How to track my order?'),
                        Text('• Shipping rates to your region'),
                        Text('• Return and refund process'),
                        SizedBox(height: 12),
                        Text('Search for more guides in our online documentation.'),
                      ],
                    ),
                    actionText: 'Got it',
                    onAction: () => Navigator.pop(context),
                  );
                },
              ),
              const Divider(height: 1, color: Colors.black12),
              _NavigationTile(
                icon: Icons.chat_bubble_outline_rounded,
                iconColor: Colors.black,
                title: 'Contact Us',
                subtitle: '24/7 Fashion Support',
                onTap: () {
                  LuxuryBottomSheet.show(
                    context,
                    title: 'Contact LULU Support',
                    content: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('We are here for you 24/7', style: TextStyle(fontWeight: FontWeight.bold)),
                        SizedBox(height: 12),
                        Row(
                          children: [
                            Icon(Icons.email_outlined, size: 20),
                            SizedBox(width: 12),
                            Text('support@lulufashion.com'),
                          ],
                        ),
                        SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(Icons.phone_outlined, size: 20),
                            SizedBox(width: 12),
                            Text('+94 11 234 5678'),
                          ],
                        ),
                      ],
                    ),
                    actionText: 'Close',
                    onAction: () => Navigator.pop(context),
                  );
                },
              ),
            ],
          ),
          _SettingsSection(
            title: 'Account Actions',
            children: [
              _NavigationTile(
                icon: Icons.logout_rounded,
                iconColor: Colors.red.shade600,
                title: AppTranslations.translate(context, 'sign_out'),
                subtitle: 'Safely sign out from your account',
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                      title: const Text(
                        'Sign Out?',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                      content: const Text(
                        'Are you sure you want to sign out from LULU Mart?',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text('Cancel'),
                        ),
                        ElevatedButton(
                          onPressed: () async {
                            try {
                              final authProvider = Provider.of<AppAuthProvider>(
                                context,
                                listen: false,
                              );

                              // 1. Close the confirmation dialog
                              Navigator.pop(ctx);

                              // 2. Navigate to login screen immediately using the global key.
                              navigatorKey.currentState?.pushNamedAndRemoveUntil(
                                '/login',
                                (route) => false,
                              );

                              // 3. Clear the authentication state
                              await authProvider.logout();
                            } catch (e) {
                              debugPrint('Sign out error: $e');
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red.shade600,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 0,
                          ),
                          child: const Text(
                            'Sign Out',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  void _showNotificationFeedback(BuildContext context, String title, bool enabled) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              enabled ? Icons.notifications_active : Icons.notifications_off,
              color: Colors.white,
              size: 18,
            ),
            const SizedBox(width: 12),
            Text('$title ${enabled ? 'Enabled' : 'Disabled'}'),
          ],
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _SettingsSection({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 10 * (1 - value)),
            child: child,
          ),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Colors.black45,
                letterSpacing: 0.5,
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(children: children),
          ),
        ],
      ),
    );
  }
}

class _ToggleTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ToggleTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: iconColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: iconColor, size: 20),
      ),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
      ),
      subtitle: subtitle.isNotEmpty
          ? Text(
              subtitle,
              style: const TextStyle(fontSize: 12, color: Colors.black38),
            )
          : null,
      trailing: Switch(
        value: value,
        activeThumbColor: Colors.black,
        activeTrackColor: Colors.black.withValues(alpha: 0.4),
        onChanged: onChanged,
      ),
    );
  }
}

class _NavigationTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _NavigationTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: iconColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: iconColor, size: 20),
      ),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
      ),
      subtitle: subtitle.isNotEmpty
          ? Text(
              subtitle,
              style: const TextStyle(fontSize: 12, color: Colors.black38),
            )
          : null,
      trailing: const Icon(Icons.chevron_right, color: Colors.black38),
      onTap: onTap,
    );
  }
}

class _DropdownTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String value;
  final List<String> options;
  final Map<String, String>? icons;
  final ValueChanged<String?> onChanged;

  const _DropdownTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.value,
    required this.options,
    this.icons,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: iconColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: iconColor, size: 20),
      ),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
      ),
      trailing: DropdownButton<String>(
        value: value,
        underline: const SizedBox(),
        style: const TextStyle(
          fontSize: 13,
          color: Colors.black,
          fontWeight: FontWeight.w700,
        ),
        icon: const Icon(Icons.expand_more, size: 18, color: Colors.black38),
        items: options
            .map(
              (o) => DropdownMenuItem(
                value: o,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icons != null && icons![o] != null) ...[
                      Text(icons![o]!, style: const TextStyle(fontSize: 16)),
                      const SizedBox(width: 8),
                    ],
                    Text(o),
                  ],
                ),
              ),
            )
            .toList(),
        onChanged: onChanged,
      ),
    );
  }
}
