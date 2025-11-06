import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:dio/dio.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:squeak/core/main_basic/cache_helper.dart';
import 'package:squeak/core/network/dio.dart';
import 'package:squeak/core/widgets/components/hub_connection.dart';
import 'package:squeak/features/layout/presentation/controller/notification_cubit/notification_cubit.dart';
import 'package:squeak/features/layout/presentation/screens/home/home.dart';
import 'package:squeak/features/layout/presentation/screens/home/notification_post_screen.dart';
import 'package:squeak/features/setting/update_profile/presentation/controlls/cubit/add_edit_beets_cubit.dart';
import 'package:squeak/features/social_media/data/models/notifications_model.dart';
import 'package:squeak/firebase_options.dart';
import 'package:squeak/generated/l10n.dart';
import 'package:squeak/test.dart';
import 'package:squeak/testN.dart';
import 'core/main_basic/main_basic.dart';
import 'core/network/end-points.dart';
import 'core/network/helper/helper_cubit.dart';
import 'core/resources/theme_manager.dart';
import 'core/service/service_locator.dart';
import 'features/authentication/login/presentation/pages/login.dart';
import 'features/layout/layout.dart';
import 'features/setting/update_profile/presentation/controlls/cubit/beets_type_find_cubit.dart';
import 'features/setting/update_profile/presentation/controlls/cubit/beets_type_find_states.dart';
import 'package:awesome_notifications/awesome_notifications.dart' as awn;

String squeakAppVersion = '1.2';
final ValueNotifier<bool> notificationCounter = ValueNotifier(false);
//FCM onBackground Fun
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print('================onBackground=================');
  var pref = await SharedPreferences.getInstance();
  await pref.setBool('oneCountNotificationDisplay', true);
  await pref.setBool('oneCountNotificationDisplay1', true);
  print(pref.getBool('oneCountNotificationDisplay1'));

  print('0112016923');

  if (message.data != null) {
    await AwesomeNotifications().initialize(
      'resource://drawable/logo',
      [
        NotificationChannel(
          icon: 'resource://drawable/logo',
          channelShowBadge: true,
          importance: NotificationImportance.High,
          channelKey: 'posts_notifications0100',
          channelName: 'Posts Notifications',
          channelDescription: 'channelDescription',
          defaultRingtoneType: DefaultRingtoneType.Notification,
          enableLights: true,
          ledOffMs: 3000,
          playSound: true,
          criticalAlerts: true,
          onlyAlertOnce: true,
        ),
      ],
      debug: true,
    );

    awn.AwesomeNotifications().createNotification(
      content: awn.NotificationContent(
        displayOnForeground: true,
        displayOnBackground: true,

        // notificationLayout: NotificationLayout.BigPicture,
        // roundedLargeIcon: true,
        largeIcon:
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTA5r0_FrSjm2OgttQLwh_CnVCnzbJ7dLv6oA&s',
        // largeIcon: '$imageUrl${post.clinic.image}',
        icon: 'resource://drawable/logo',
        // bigPicture: '$imageUrl${post.image}',
        id: -1, // Notification ID
        channelKey: 'posts_notifications0100', //
        title: message.notification!.title,
        body: message.notification!.body,
      ),
    );

    // awesome notification
  }

  if (message.notification != null) {
    print('Message also contained a notification: ${message.notification}');
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  ///todo Basic
  await mainBasic();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform)
      .whenComplete(() async {
    String? token = await FirebaseMessaging.instance.getToken();
    CacheHelper.saveData(key: 'FCMToken', value: token);
  });

  HupConnection().awesomeNotificationsConfiguration();

  /// Firebase Cloud Messaging implementation

  // background FCM fun

  //onMessageOpen app fun that triggered when press on notification

  //request permission for ios and web
  FirebaseMessaging messaging = FirebaseMessaging.instance;
  NotificationSettings settings = await messaging.requestPermission(
    alert: true,
    announcement: false,
    badge: true,
    carPlay: false,
    criticalAlert: false,
    provisional: false,
    sound: true,
  );
  if (settings.authorizationStatus == AuthorizationStatus.authorized) {
    print('User granted permission');
  } else if (settings.authorizationStatus == AuthorizationStatus.provisional) {
    print('User granted provisional permission');
  } else {
    print('User declined or has not accepted permission');
  }

// foreground handling notification
  FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
    print('Got a message whilst in the foreground!');
    CacheHelper.saveData(key: 'oneCountNotificationDisplay', value: true);
    notificationCounter.value = true;

    print('Message data: ${message.data}');
    if (message.notification != null) {
      print(message.notification!.title);
      print(message.notification!.body);

      await AwesomeNotifications().initialize(
        'resource://drawable/logo',
        [
          NotificationChannel(
            icon: 'resource://drawable/logo',
            channelShowBadge: true,
            importance: NotificationImportance.High,
            channelKey: 'posts_notifications0100',
            channelName: 'Posts Notifications',
            channelDescription: 'channelDescription',
            defaultRingtoneType: DefaultRingtoneType.Notification,
            enableLights: true,
            ledOffMs: 3000,
            playSound: true,
            criticalAlerts: true,
            onlyAlertOnce: true,
          ),
        ],
        debug: true,
      );

      awn.AwesomeNotifications().createNotification(
        content: awn.NotificationContent(
          displayOnForeground: true,
          displayOnBackground: true,

          // notificationLayout: NotificationLayout.BigPicture,
          // roundedLargeIcon: true,
          largeIcon:
              'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTA5r0_FrSjm2OgttQLwh_CnVCnzbJ7dLv6oA&s',
          // largeIcon: '$imageUrl${post.clinic.image}',
          icon: 'resource://drawable/logo',
          // bigPicture: '$imageUrl${post.image}',
          id: -1, // Notification ID
          channelKey: 'posts_notifications0100', //
          title: message.notification!.title,
          body: '${message.notification!.body} foreground',
        ),
      );

      // awesome notification
    }

    if (message.notification != null) {
      print('Message also contained a notification: ${message.notification}');
    }
  }); //=========================

  await initializeService();
  HupConnection().initHubConnection();

  token = CacheHelper.getData('token') ?? '';

  // uId = CacheHelper.getData(key: 'uId');
  // print(uId.toString());
  //
  // var token = await FirebaseMessaging.instance.getToken();
  // print("$token\n\t");
  //
  // FirebaseMessaging.onMessage.listen((event) {
  //   print(event.data.toString());
  // });
  // FirebaseMessaging.onMessageOpenedApp.listen((event) {
  //   print(event.data.toString());
  // });

  // if (kIsWeb) {
  //   await FacebookAuth.i.webAndDesktopInitialize(
  //     appId: "801213825008804",
  //     cookie: true,
  //     xfbml: true,
  //     version: "v15.0",
  //   );
  // }
  Widget widgetApp;
  print(token);
  if (token.isNotEmpty) {
    widgetApp = const LayoutScreen();
  } else {
    widgetApp = LoginScreen();
  }

  runApp(
    MyApp(
      startWidget: widgetApp,
      isDark: CacheHelper.getData('isDark') ?? false,
      language: CacheHelper.getData('language') ?? 'en',
    ),
  );
}

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

class MyApp extends StatelessWidget {
  final Widget? startWidget;
  final bool isDark;
  String language;

  MyApp({
    Key? key,
    required this.startWidget,
    required this.isDark,
    required this.language,
  }) : super(
          key: key,
        );

  @override
  Widget build(BuildContext context) {
    Locale? myLocale;
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (BuildContext context) {
            return sl<BreedsTypeCubit>()
              ..changeAppMode(fromShared: isDark)
              ..changeAppLang(fromSharedLang: language);
          },
        ),
        BlocProvider(
          create: (context) {
            return sl<AddBeetsCubit>();
          },
        ),
        BlocProvider(
          create: (context) => HelperCubit()..permissionHandler,
        ),
      ],
      child: BlocConsumer<BreedsTypeCubit, BreedTypeStates>(
        listener: (context, state) {},
        builder: (context, state) {
          var cubit = BreedsTypeCubit.get(context);
          return MaterialApp(
            navigatorKey: navigatorKey,
            debugShowCheckedModeBanner: false,
            routes: {
              // '/':(context) => token.isNotEmpty?const LayoutScreen():LoginScreen(),
              '/postNotificationScreen': (context) => NewPostScreen()
            },
            theme: getApplicationLightTheme(context),
            themeMode: cubit.isDark ? ThemeMode.dark : ThemeMode.light,
            darkTheme: getApplicationDarkTheme(context),
            locale: cubit.language == 'en'
                ? const Locale('en')
                : const Locale('ar'),
            localizationsDelegates: const [
              S.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: S.delegate.supportedLocales,
            localeResolutionCallback: (deviceLocale, supportedLocales) {
              myLocale = deviceLocale;
              language = myLocale!.languageCode;
              return myLocale;
            },
            home: startWidget!,
          );
        },
      ),
    );
  }
}
