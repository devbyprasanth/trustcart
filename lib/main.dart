import 'package:device_preview/device_preview.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trustcart/core/constants/api_constants.dart';
import 'package:trustcart/core/theme/app_theme.dart';
import 'package:trustcart/features/navigation/presentation/pages/main_shell_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
  } catch (e) {
    debugPrint('Firebase initialization skipped: $e');
  }
  runApp(
    DevicePreview(
      enabled: false,
      builder: (_) => const ProviderScope(child: TrustCartApp()),
    ),
  );
}

class TrustCartApp extends StatelessWidget {
  const TrustCartApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: ApiConstants.appName,
      debugShowCheckedModeBanner: false,
      locale: DevicePreview.locale(context),
      builder: (context, child) => GestureDetector(
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        behavior: HitTestBehavior.translucent,
        child: DevicePreview.appBuilder(context, child),
      ),
      theme: AppTheme.light,
      home: const MainShellPage(),
    );
  }
}
