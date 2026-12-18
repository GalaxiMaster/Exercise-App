import 'package:exercise_app/Pages/nav_shell.dart';
import 'package:exercise_app/Pages/startup_page.dart';
import 'package:exercise_app/Functions/encryption_controller.dart';
import 'package:exercise_app/Functions/Cloud/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

void main() async{
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await dotenv.load();

  // LiveUpdates.onTap.listen((route) => navigatorKey.currentState?.pushNamed(route)); // todo add these
    // LiveUpdates.onAction.listen((event) async {
    // // event.updateId, event.actionId
    // if (event.actionId == 'stop') {
    //   await endWorkout();
    // }
  // });

  // Initialize the encryption service
  await EncryptionService.instance.initialize();
  await Hive.initFlutter(); // Initializes Hive using path_provider
  runApp(ProviderScope(child: const MainApp()));
}

final scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();
final navigatorKey = GlobalKey<NavigatorState>();

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const AppStartup(child: NavShell()),
      scaffoldMessengerKey: scaffoldMessengerKey,
      navigatorKey: navigatorKey,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: Colors.black,
        colorScheme: const ColorScheme.dark(
          primary: Colors.blue,
          surfaceContainer: Color.fromRGBO(32, 32, 32, 1),      
        )
      ),
      routes: {
        '/home': (context) => const NavShell(),
      },
    );
  }
}
