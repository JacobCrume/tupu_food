import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:tupu_food/api.dart';
import 'package:tupu_food/pages/home_page.dart';
import 'package:tupu_food/pages/login.dart';
import 'package:tupu_food/pages/menu_page.dart';
import 'package:tupu_food/qr_code_sheet.dart';
import 'package:tupu_food/settings.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  // Required to allow the init methods to run
  WidgetsFlutterBinding.ensureInitialized();
  Settings().init().then((_) {
    print(Settings().qrCode);
    runApp(const MyApp());
  });
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tupu Food',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF26B000)),
        pageTransitionsTheme: PageTransitionsTheme(
          builders: Map<TargetPlatform, PageTransitionsBuilder>.fromIterable(
            TargetPlatform.values,
            value: (_) => const FadeForwardsPageTransitionsBuilder(),
          ),
        ),
        useMaterial3: true,
        textTheme: GoogleFonts.robotoFlexTextTheme(),
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF26B000),
          brightness: Brightness.dark,
        ),
        pageTransitionsTheme: PageTransitionsTheme(
          builders: Map<TargetPlatform, PageTransitionsBuilder>.fromIterable(
            TargetPlatform.values,
            value: (_) => const FadeForwardsPageTransitionsBuilder(),
          ),
        ),
        useMaterial3: true,
        textTheme: GoogleFonts.robotoFlexTextTheme(ThemeData(brightness: Brightness.dark).textTheme),
      ),
      themeMode: ThemeMode.system,
      home: Settings().cookie == null || Settings().cookie!.isEmpty ? const WelcomePage() : const MainPage(),
    );
  }
}

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage>
    with SingleTickerProviderStateMixin {
  int _selectedIndex = 0;
  bool _initialized = false;
  late AnimationController _fabController;

  void expandFab() {
    _fabController.forward();
  }

  void collapseFab() {
    _fabController.reverse();
  }

  void initialize() async {
    await getMenu(date: DateTime.now(), cookie: Settings().cookie ?? '');
  }

  @override
  void initState() {
    super.initState();
    _fabController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _fabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: NavigationBar(
        destinations: [
          NavigationDestination(
            icon: const Icon(Symbols.home, opticalSize: 24),
            selectedIcon: const Icon(Symbols.home, opticalSize: 24, fill: 1),
            label: 'Home',
          ),
          NavigationDestination(
            icon: const Icon(Symbols.restaurant_menu, opticalSize: 24),
            selectedIcon: const Icon(
              Symbols.restaurant_menu,
              opticalSize: 24,
              fill: 1,
            ),
            label: 'Menu',
          ),
          NavigationDestination(
            icon: const Icon(Symbols.schedule, opticalSize: 24),
            selectedIcon: const Icon(
              Symbols.schedule,
              opticalSize: 24,
              fill: 1,
            ),
            label: 'Late Meals',
          ),
        ],
        selectedIndex: _selectedIndex,
        onDestinationSelected: (int index) {
          setState(() {
            _selectedIndex = index;
          });
        },
      ),
      floatingActionButton: AnimatedBuilder(
        animation: _fabController,
        builder: (BuildContext context, Widget? child) =>
            FloatingActionButton.extended(
              extendedIconLabelSpacing: _fabController.value * 10,
              extendedPadding: EdgeInsets.all(16),
              onPressed: () {
                showModalBottomSheet(context: context, builder: (_) => QrCodeSheet(), showDragHandle: true);
              },
              label: FadeTransition(
                opacity: CurvedAnimation(
                  parent: _fabController,
                  curve: Curves.easeInOut,
                ),
                child: SizeTransition(
                  sizeFactor: CurvedAnimation(
                    parent: _fabController,
                    curve: Curves.easeInOut,
                  ),
                  axisAlignment: -1,
                  axis: Axis.horizontal,
                  child: Text("Show QR Code", maxLines: 1),
                ),
              ),
              icon: const Icon(Symbols.qr_code, opticalSize: 24),
            ),
      ),
      body: NotificationListener<UserScrollNotification>(
        onNotification: (UserScrollNotification notification) {
          if (notification.direction == ScrollDirection.forward) {
            expandFab();
          } else if (notification.direction == ScrollDirection.reverse) {
            collapseFab();
          }
          return true;
        },
        child: IndexedStack(
          index: _selectedIndex,
          children: [
            HomePage(onPressed: () {
              setState(() {
                _selectedIndex = 1;
              });
            }),
            MenuPage(),
            Center(child: Text('Coming soon...', style: Theme.of(context).textTheme.headlineMedium)),
          ],
        ),
      ),
    );
  }
}
