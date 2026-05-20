import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/cart_provider.dart';
import 'providers/wishlist_provider.dart';
import 'providers/product_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/order_provider.dart';
import 'providers/review_provider.dart';
import 'data/repositories/review_repository.dart';
import 'providers/address_provider.dart';
import 'data/repositories/address_repository.dart';
import 'providers/payment_method_provider.dart';
import 'data/repositories/payment_method_repository.dart';
import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/root_screen.dart';
import 'screens/checkout_screen.dart';
import 'screens/success_screen.dart';
import 'screens/womens_category_screen.dart';
import 'screens/mens_category_screen.dart';
import 'screens/bags_category_screen.dart';
import 'screens/product_details_screen.dart';
import 'screens/forgot_password_screen.dart';
import 'utils/fade_page_route.dart';

/// Global navigator key — allows navigation from anywhere (sign-out, deep links, etc.)
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

/// Global scaffold messenger key — allows showing SnackBars from anywhere
final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppAuthProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => WishlistProvider()),
        ChangeNotifierProvider(create: (_) => ProductProvider()),
        ChangeNotifierProvider(create: (_) => OrderProvider()),
        ChangeNotifierProvider(
          create: (_) => ReviewProvider(ReviewRepository()),
        ),
        ChangeNotifierProvider(
          create: (_) => AddressProvider(AddressRepository()),
        ),
        ChangeNotifierProvider(
          create: (_) => PaymentMethodProvider(PaymentMethodRepository()),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  String? _lastUid;

  @override
  Widget build(BuildContext context) {
    return Consumer<AppAuthProvider>(
      builder: (context, authProvider, _) {
        final user = authProvider.user;
        final uid = user?.uid ?? '';

        // Initialize providers only when uid actually changes
        if (uid != _lastUid) {
          _lastUid = uid;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            Provider.of<ProductProvider>(context, listen: false).initialize();
            Provider.of<CartProvider>(context, listen: false).init(uid);
            Provider.of<WishlistProvider>(context, listen: false).init(uid);
            Provider.of<OrderProvider>(context, listen: false).fetchOrders(uid);
            Provider.of<ReviewProvider>(context, listen: false).fetchReviews(uid);
            Provider.of<AddressProvider>(context, listen: false).fetchAddresses(uid);
            Provider.of<PaymentMethodProvider>(context, listen: false).fetchPaymentMethods(uid);
          });
        }

        return MaterialApp(
          navigatorKey: navigatorKey,
          scaffoldMessengerKey: scaffoldMessengerKey,
          title: 'LULU Fashion Mart',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            fontFamily: 'Inter',
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.black,
              surface: Colors.white,
            ),
            useMaterial3: true,
            scaffoldBackgroundColor: const Color(0xFFF8F8F8),
            dialogTheme: DialogThemeData(
              backgroundColor: Colors.white,
              surfaceTintColor: Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              titleTextStyle: const TextStyle(
                color: Colors.black,
                fontSize: 20,
                fontWeight: FontWeight.bold,
                fontFamily: 'serif',
              ),
              contentTextStyle: const TextStyle(
                color: Colors.black87,
                fontSize: 15,
              ),
            ),
            snackBarTheme: SnackBarThemeData(
              backgroundColor: Colors.black,
              contentTextStyle: const TextStyle(
                color: Colors.white,
                fontSize: 14,
              ),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          home: authProvider.isInitialLoading
              ? const Scaffold(
                  body: Center(
                    child: CircularProgressIndicator(color: Colors.black),
                  ),
                )
              : (authProvider.user != null ? const RootScreen() : const LoginScreen()),
          onGenerateRoute: (settings) {
            Widget page;
            switch (settings.name) {
              case '/login':
                page = const LoginScreen();
                break;
              case '/signup':
                page = const SignUpScreen();
                break;
              case '/root':
                final rootArgs = settings.arguments as Map<String, dynamic>?;
                page = RootScreen(initialIndex: rootArgs?['index'] ?? 0);
                break;
              case '/forgot-password':
                page = const ForgotPasswordScreen();
                break;
              case '/checkout':
                page = const CheckoutScreen();
                break;
              case '/success':
                page = const SuccessScreen();
                break;
              case '/women':
                page = const WomensCategoryScreen();
                break;
              case '/men':
                page = const MensCategoryScreen();
                break;
              case '/bags':
                page = const BagsCategoryScreen();
                break;
              case '/details':
                final args = settings.arguments as Map<String, dynamic>?;
                page = ProductDetailsScreen(productId: args?['id'] ?? '');
                break;
              default:
                page = user != null ? const RootScreen() : const LoginScreen();
            }
            return FadePageRoute(page: page, settings: settings);
          },
        );
      },
    );
  }
}
