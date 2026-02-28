import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'utils/progress_manager.dart';
import 'utils/ad_manager.dart';
import 'utils/theme.dart';
import 'screens/world_select_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock to portrait
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  // Hide system UI for immersive game feel
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));

  // Init services
  await ProgressManager.instance.init();
  await AdManager.instance.init();

  runApp(const FlowEngineerApp());
}

class FlowEngineerApp extends StatelessWidget {
  const FlowEngineerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flow Engineer',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      home: const WorldSelectScreen(),
    );
  }
}
