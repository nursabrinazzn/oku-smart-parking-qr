import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'firebase_options.dart';
import 'screens/splash_screen.dart';
import 'screens/role_selection_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/user/user_dashboard.dart';
import 'screens/user/qr_scanner_screen.dart';
import 'screens/user/my_vehicles_screen.dart';
import 'screens/user/add_vehicle_screen.dart';
import 'screens/user/history_screen.dart';
import 'screens/security/security_dashboard.dart';
import 'screens/admin/admin_dashboard.dart';
import 'widgets/session_timeout_wrapper.dart';
import 'utils/app_strings.dart';

late final FirebaseDatabase rtdb;
final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

// Return a fresh page widget on language changes while keeping its state alive.
WidgetBuilder _localizedRoute(WidgetBuilder builder) {
  return (_) => LanguageAwareBuilder(builder: builder);
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  rtdb = FirebaseDatabase.instanceFor(
    app: Firebase.app(),
    databaseURL:
        'https://oku-parking-system-5ad0e-default-rtdb.asia-southeast1.firebasedatabase.app',
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return SessionTimeoutWrapper(
      navigatorKey: rootNavigatorKey,
      timeoutDuration: const Duration(minutes: 5),
      child: MaterialApp(
        navigatorKey: rootNavigatorKey,
        title: 'OKU Parking System',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.blue,
          useMaterial3: true,
          fontFamily: 'Roboto',
        ),
        initialRoute: '/splash',
        routes: {
          '/splash': _localizedRoute((_) => SplashScreen()),
          '/role': _localizedRoute((_) => RoleSelectionScreen()),
          '/login': _localizedRoute((_) => LoginScreen()),
          '/register': _localizedRoute((_) => RegisterScreen()),
          '/user_dashboard': _localizedRoute((_) => UserDashboard()),
          '/qr_scanner': _localizedRoute((_) => QRScannerScreen()),
          '/my_vehicles': _localizedRoute((_) => MyVehiclesScreen()),
          '/add_vehicle': _localizedRoute((_) => AddVehicleScreen()),
          '/history': _localizedRoute((_) => HistoryScreen()),
          '/security_dashboard':
              _localizedRoute((_) => SecurityDashboard()),
          '/admin_dashboard': _localizedRoute((_) => AdminDashboard()),
        },
      ),
    );
  }
}