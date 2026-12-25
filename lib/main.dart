import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trustcart/core/constants/api_constants.dart';
import 'package:trustcart/core/theme/app_theme.dart';
import 'package:trustcart/features/navigation/presentation/pages/main_shell_page.dart';

void main() {
  runApp(const ProviderScope(child: TrustCartApp()));
}

class TrustCartApp extends StatelessWidget {
  const TrustCartApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: ApiConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const MainShellPage(),
    );
  }
}
