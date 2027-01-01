import 'package:material_ui/material_ui.dart';

import 'models/models.dart';
import 'pages/about_page.dart';
import 'pages/brands_page.dart';
import 'pages/cart_checkout_page.dart';
import 'pages/collections_page.dart';
import 'pages/contact_page.dart';
import 'pages/home_page.dart';
import 'pages/product_detail_page.dart';
import 'state/app_state.dart';
import 'theme/alchemy_theme.dart';
import 'widgets/alchemy_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AlchemyLuxuryEyewearApp());
}

class AlchemyLuxuryEyewearApp extends StatefulWidget {
  const AlchemyLuxuryEyewearApp({super.key});

  @override
  State<AlchemyLuxuryEyewearApp> createState() =>
      _AlchemyLuxuryEyewearAppState();
}

class _AlchemyLuxuryEyewearAppState extends State<AlchemyLuxuryEyewearApp> {
  late final AlchemyAppState _appState;

  @override
  void initState() {
    super.initState();
    _appState = AlchemyAppState();
    _appState.initialize();
  }

  @override
  void dispose() {
    _appState.scrollController.dispose();
    _appState.dispose();
    super.dispose();
  }

  Widget _buildActivePage() {
    switch (_appState.currentPage) {
      case AppPage.home:
        return HomePage(state: _appState);
      case AppPage.collections:
      case AppPage.sunglasses:
      case AppPage.eyeglasses:
        return CollectionsPage(state: _appState);
      case AppPage.productDetail:
        return ProductDetailPage(state: _appState);
      case AppPage.brands:
        return BrandsPage(state: _appState);
      case AppPage.about:
        return AboutPage(state: _appState);
      case AppPage.contact:
        return ContactPage(state: _appState);
      case AppPage.cart:
        return CartCheckoutPage(state: _appState);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Alchemy Luxury Eyewear',
      debugShowCheckedModeBanner: false,
      theme: AlchemyTheme.buildTheme(),
      home: AnimatedBuilder(
        animation: _appState,
        builder: (context, _) {
          return AlchemyShell(
            state: _appState,
            child: _buildActivePage(),
          );
        },
      ),
    );
  }
}
