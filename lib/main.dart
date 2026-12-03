import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get_navigation/get_navigation.dart';
import 'package:get_storage/get_storage.dart';
import 'package:customer/api_servies/push_notification_service.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:customer/environment/environment.dart';
import 'package:customer/themes/theme_style.dart';
import 'binding/auth_binding.dart';
import 'package:customer/routes/app_pages.dart';
import 'package:bot_toast/bot_toast.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  debugPrint("Handling a background message: ${message.messageId}");
}

void main() async{
  WidgetsFlutterBinding.ensureInitialized();


  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  await Firebase.initializeApp();
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  try {
    await PushNotificationService().init();
  } catch (e) {
    debugPrint('Push notification init failed: $e');
  }
  await GetStorage.init();
  const String environment =
      String.fromEnvironment('ENVIRONMENT', defaultValue: Environment.dev);
  Environment().initConfig(environment);

  await PermissionHandler.requestAllPermissions();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: Environment().config.appName,
      theme: ThemeStyles.light,
      initialRoute: AppPages.initial,
      initialBinding: InitialBinding(),
      //transitionDuration: Duration(seconds: ),
      defaultTransition: Transition.leftToRight,
      builder: BotToastInit(),
      navigatorObservers: [BotToastNavigatorObserver()],

      getPages: AppPages.pages,
      unknownRoute: AppPages.unknownRoute,

    );
  }
}


class PermissionHandler {

  static Future<void> requestAllPermissions() async {

    await Permission.notification.request();
    await Permission.location.request();



    // Agar zarurat ho
    // await Permission.camera.request();
    // await Permission.microphone.request();
  }
}