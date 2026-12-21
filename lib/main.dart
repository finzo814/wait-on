import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

import 'calendar_planner.dart';
import 'data/notification_service.dart';
import 'data/waiton_store.dart';
import 'screens/activities_screen.dart';
import 'screens/home_dashboard.dart';
import 'screens/insights_screen.dart';
import 'screens/settings_screen.dart';
import 'widgets/activity_widgets.dart';

const Color appBackground = Color(0xffFFFDF4);
const Color appPanel = Color(0xffFFFFFF);
const Color appInk = Color(0xff181818);
const Color appYellow = Color(0xffFFDA45);
const Color appLavender = Color(0xffC4B5FD);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID', null);
  Intl.defaultLocale = 'id_ID';
  try {
    await NotificationService.initialize();
  } catch (error) {
    debugPrint('WaitOn: notifikasi tidak dapat diinisialisasi: $error');
  }
  runApp(const WaitOnApp());
}

class WaitOnApp extends StatelessWidget {
  const WaitOnApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'WaitOn',
        debugShowCheckedModeBanner: false,
        locale: const Locale('id', 'ID'),
        supportedLocales: const [Locale('id', 'ID'), Locale('en', 'US')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        theme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.light,
          scaffoldBackgroundColor: appBackground,
          colorScheme: ColorScheme.fromSeed(seedColor: appLavender, brightness: Brightness.light).copyWith(
            primary: appInk,
            onPrimary: Colors.white,
            secondary: appLavender,
            surface: appPanel,
            onSurface: appInk,
          ),
          textTheme: ThemeData.light().textTheme.apply(bodyColor: appInk, displayColor: appInk),
          appBarTheme: const AppBarTheme(
            backgroundColor: appBackground,
            foregroundColor: appInk,
            elevation: 0,
            centerTitle: false,
          ),
          cardTheme: CardThemeData(
            color: appPanel,
            elevation: 0,
            margin: const EdgeInsets.symmetric(vertical: 5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(11),
              side: const BorderSide(color: appInk, width: 1.4),
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(9),
              borderSide: const BorderSide(color: appInk, width: 1.4),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(9),
              borderSide: const BorderSide(color: appInk, width: 1.2),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(9),
              borderSide: const BorderSide(color: appInk, width: 2),
            ),
          ),
          filledButtonTheme: FilledButtonThemeData(
            style: FilledButton.styleFrom(
              backgroundColor: appYellow,
              foregroundColor: appInk,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(9),
                side: const BorderSide(color: appInk, width: 1.4),
              ),
            ),
          ),
          outlinedButtonTheme: OutlinedButtonThemeData(
            style: OutlinedButton.styleFrom(
              foregroundColor: appInk,
              side: const BorderSide(color: appInk, width: 1.3),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
            ),
          ),
          floatingActionButtonTheme: const FloatingActionButtonThemeData(
            backgroundColor: appYellow,
            foregroundColor: appInk,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(11)),
              side: BorderSide(color: appInk, width: 1.5),
            ),
          ),
          navigationBarTheme: NavigationBarThemeData(
            backgroundColor: appPanel,
            indicatorColor: appYellow,
            labelTextStyle: WidgetStateProperty.all(
              const TextStyle(fontWeight: FontWeight.w700, fontSize: 11, color: appInk),
            ),
          ),
          dialogTheme: DialogThemeData(
            backgroundColor: appBackground,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(13),
              side: const BorderSide(color: appInk, width: 1.5),
            ),
          ),
        ),
        home: const WaitOnHome(),
      );
}

class WaitOnHome extends StatefulWidget {
  const WaitOnHome({super.key});

  @override
  State<WaitOnHome> createState() => _WaitOnHomeState();
}

class _WaitOnHomeState extends State<WaitOnHome> {
  final WaitOnStore store = WaitOnStore();
  int selectedTab = 0;
  bool loading = true;

  static const pageTitles = ['Home', 'Aktivitas', 'Kalender', 'Insight', 'Pengaturan'];

  @override
  void initState() {
    super.initState();
    _loadStore();
  }

  Future<void> _loadStore() async {
    await store.load();
    if (mounted) setState(() => loading = false);
  }

  @override
  void dispose() {
    store.dispose();
    super.dispose();
  }

  Future<void> _addActivity() async {
    final activity = await showActivityEditor(context, store.categories);
    if (activity != null) await store.addActivity(activity);
  }

  Widget _currentPage() {
    switch (selectedTab) {
      case 0:
        return HomeDashboard(store: store, onAddActivity: _addActivity);
      case 1:
        return ActivitiesScreen(store: store);
      case 2:
        return CalendarPlanner(store: store);
      case 3:
        return InsightsScreen(store: store);
      case 4:
        return SettingsScreen(store: store);
      default:
        return HomeDashboard(store: store, onAddActivity: _addActivity);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 68,
        title: Row(children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: appYellow,
              border: Border.all(color: appInk, width: 1.5),
              borderRadius: BorderRadius.circular(9),
            ),
            child: const Icon(Icons.hourglass_bottom_rounded, color: appInk, size: 21),
          ),
          const SizedBox(width: 10),
          const Text('waiton.', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: -0.7)),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: appLavender,
              border: Border.all(color: appInk, width: 1.3),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(pageTitles[selectedTab], style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800)),
          ),
        ]),
      ),
      body: SafeArea(
        child: loading
            ? const Center(child: CircularProgressIndicator())
            : Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 960),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(17, 8, 17, 8),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      child: KeyedSubtree(key: ValueKey(selectedTab), child: _currentPage()),
                    ),
                  ),
                ),
              ),
      ),
      bottomNavigationBar: NavigationBar(
        height: 72,
        selectedIndex: selectedTab,
        onDestinationSelected: (index) => setState(() => selectedTab = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_rounded), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.checklist_outlined), selectedIcon: Icon(Icons.checklist_rounded), label: 'Aktivitas'),
          NavigationDestination(icon: Icon(Icons.calendar_month_outlined), selectedIcon: Icon(Icons.calendar_month), label: 'Kalender'),
          NavigationDestination(icon: Icon(Icons.insights_outlined), selectedIcon: Icon(Icons.insights), label: 'Insight'),
          NavigationDestination(icon: Icon(Icons.settings_outlined), selectedIcon: Icon(Icons.settings), label: 'Pengaturan'),
        ],
      ),
    );
  }
}
