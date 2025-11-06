import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';

import 'package:sportsmatch_plus/providers/auth_provider.dart';
import 'package:sportsmatch_plus/providers/event_provider.dart';
import 'package:sportsmatch_plus/providers/fields_provider.dart';
import 'package:sportsmatch_plus/providers/filter_provider.dart';
import 'package:sportsmatch_plus/providers/reservation_provider.dart';
import 'package:sportsmatch_plus/providers/sport_provider.dart';
import 'package:sportsmatch_plus/providers/user_provider.dart';
import 'package:sportsmatch_plus/router/app_router.dart';
import 'package:sportsmatch_plus/theme/app_theme.dart';

/// App entrypoint. Loads environment variables, wires dependency providers,
/// and sets up routing and theming for SportsMatch+.

/// Utility widget that allows triggering a full widget tree rebuild by
/// changing an internal [Key]. Useful for environment/theme resets.
class RestartWidget extends StatefulWidget {
  final Widget child;
  const RestartWidget({super.key, required this.child});

  /// Programmatically restarts the subtree rooted at [RestartWidget].
  static void restartApp(BuildContext context) {
    context.findAncestorStateOfType<_RestartWidgetState>()?.restartApp();
  }

  @override
  State<RestartWidget> createState() => _RestartWidgetState();
}

/// Holds the restart key state for [RestartWidget].
class _RestartWidgetState extends State<RestartWidget> {
  Key _key = UniqueKey();

  /// Assigns a new [UniqueKey] to force a rebuild of the subtree.
  void restartApp() {
    setState(() => _key = UniqueKey());
  }

  @override
  /// Wraps [child] in a [KeyedSubtree] so replacing the key restarts the tree.
  Widget build(BuildContext context) {
    return KeyedSubtree(key: _key, child: widget.child);
  }
}

/// Application bootstrap. Ensures bindings, loads `.env`, then runs the app
/// with a [MultiProvider] providing all app-wide state.
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");

  runApp(
    RestartWidget(
      child: MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthProvider()),
          ChangeNotifierProvider(create: (_) => UserProvider()),
          ChangeNotifierProvider(create: (_) => SportProvider()..loadSports()),
          ChangeNotifierProvider(create: (_) => FilterProvider()),
          ChangeNotifierProvider(create: (_) => EventProvider()),
          ChangeNotifierProvider(create: (_) => FieldsProvider()),
          ChangeNotifierProvider(create: (_) => ReservationProvider()),
        ],
        child: const MyApp(),
      ),
    ),
  );
}

/// Root [MaterialApp] configured with theme and router.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'SportsMatch+',
      theme: AppTheme.lightTheme,
      routerConfig: AppRouter.buildRouter(),
      debugShowCheckedModeBanner: false,
    );
  }
}
