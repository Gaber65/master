import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_background_service_android/flutter_background_service_android.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:http/io_client.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:signalr_core/signalr_core.dart';
import 'package:squeak/core/network/end-points.dart';
import 'package:squeak/core/widgets/components/hub_connection.dart';
import 'package:squeak/core/widgets/components/notifi_service.dart';
import 'package:squeak/core/widgets/single_tone_class.dart';
import 'package:squeak/features/layout/data/data_source/base_clinic_data_source.dart';
import 'package:squeak/features/layout/data/repository/clinic_repo.dart';
import 'package:squeak/features/layout/domain/base_repository/base_clinic_repo.dart';
import 'package:squeak/features/layout/domain/entites/post/notification_post_entity.dart';
import 'package:squeak/features/layout/domain/use_case/post_use_case/post_notification_use_case.dart';

// Future<void> main() async { 
//   WidgetsFlutterBinding.ensureInitialized();
//   await initializeService();
//   runApp(const MyApp());
// }

Future<void> initializeService() async {
  final service = FlutterBackgroundService();

  /// OPTIONAL, using custom notification channel id
  const AndroidNotificationChannel channel = AndroidNotificationChannel(
    'posts_notifications0100', // id
    'Posts Notifications', // title
    description:
        'This channel is used for important notifications.', // description
    importance: Importance.low, // importance must be at low or higher level
  );

  // final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
  // FlutterLocalNotificationsPlugin();

  // if (Platform.isIOS || Platform.isAndroid) {
  //   await flutterLocalNotificationsPlugin.initialize(
  //     const InitializationSettings(
  //       iOS: DarwinInitializationSettings(),
  //       android: AndroidInitializationSettings('ic_bg_service_small'),
  //     ),
  //   );
  // }

  // await flutterLocalNotificationsPlugin
  //     .resolvePlatformSpecificImplementation<
  //     AndroidFlutterLocalNotificationsPlugin>()
  //     ?.createNotificationChannel(channel);

  await service.configure(
    androidConfiguration: AndroidConfiguration(
      // this will be executed when app is in foreground or background in separated isolate
      onStart: onStart,
      // auto start service
      autoStart: true,
      isForegroundMode: false,
      notificationChannelId: 'posts_notifications0100',
      initialNotificationTitle: 'AWESOME SERVICE',
      initialNotificationContent: 'Initializing',
      autoStartOnBoot: false,
      foregroundServiceNotificationId: 888,
    ),
    iosConfiguration: IosConfiguration(
      // auto start service
      autoStart: true,

      // this will be executed when app is in foreground in separated isolate
      onForeground: onStart,

      // you have to enable background fetch capability on xcode project
      onBackground: onIosBackground,
    ),
  );
  // flutterLocalNotificationsPlugin.cancel(888);
}

// to ensure this is executed
// run app from xcode, then from xcode menu, select Simulate Background Fetch

@pragma('vm:entry-point')
Future<bool> onIosBackground(ServiceInstance service) async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();








  return true;
}

@pragma('vm:entry-point')
void onStart(ServiceInstance service) async {
  // Only available for flutter 3.0.0 and later
  DartPluginRegistrant.ensureInitialized();

  // if (service is AndroidServiceInstance) {
  //   service.on('setAsForeground').listen((event) {
  //     service.setAsForegroundService();
  //     print('---------------------3333-----------------');
  //     print(' foreground');
  //   });
  //
  //   service.on('setAsBackground').listen((event) {
  //     service.setAsBackgroundService();
  //     print('---------------------222-----------------');
  //     print('background');
  //   });
  // }
  //
  // service.on('stopService').listen((event) {
  //   HupConnection().initHubConnection();
  // });

  ///hub connection configration
  final serverUrl = '$baseApiUrlSqueak/notificationhub';
  HubConnection? hubConnection;

  Future<String> tokenKey() async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    return "${preferences.get('refreshToken')}";
  }

  print('hub Method Start on background implementation');
  //configuration
  hubConnection = HubConnectionBuilder()
      .withUrl(
        serverUrl,
        HttpConnectionOptions(
          accessTokenFactory: tokenKey,
          client: IOClient(HttpClient()
            ..badCertificateCallback = (x, y, z) {
              return true;
            }),
          logMessageContent: true,
          withCredentials: true,
        ),
      )
      .withAutomaticReconnect()
      .build();
  //in case hub closed
  hubConnection!.onclose((exception) async {
    print(exception);
    await hubConnection!.start()!;
  });
  //start hub connection
  if (hubConnection!.state != HubConnectionState.connected) {
    await hubConnection!.start()!;
  }

  // on the case hub fire a message execute an function
  hubConnection!.on('ReceiveNotification', (List? arguments) async {
    // push the hub response to ui
    print(arguments);
    // clean architecture configuration ============
    BaseClinicRemoteDataSource baseClinicRemoteDataSource =
        ClinicRemoteDataSource();
    BaseClinicRepo baseClinicRepo =
        ClinicRepository(baseClinicRemoteDataSource);
    List<NotificationPostEntity> posts =
        await PostNotificationUseCase(baseClinicRepo)
            .getPostNotificationUseCase();
    //================================================================================================

    //start of awesome notification package=
    for (int i = 0; i < posts.length; i++) {
      if (posts[i].id == arguments![1]) {
        DataContainer().updateData(posts[i]);

        /// build notification
        HupConnection().buildNotification(arguments, posts[i]);
      }
    }
  });

  if (hubConnection!.state == HubConnectionState.connected) {
    print('//////////connected on background////////////////');
  }

  // bring to foreground
  Timer.periodic(const Duration(seconds: 10), (timer) async {

    {


        if (hubConnection!.state != HubConnectionState.connected) {
          print(hubConnection!.state);
          await hubConnection!.start()!;
        }
      }

      /// OPTIONAL for use custom notification
      /// the notification id must be equals with AndroidConfiguration when you call configure() method.
      // flutterLocalNotificationsPlugin.show(
      //   888,
      //   '',
      //   '',
      //   const NotificationDetails(
      //     android: AndroidNotificationDetails(
      //       'my_foreground',
      //       'MY FOREGROUND SERVICE',
      //       icon: null,
      //       ongoing: false,
      //
      //     ),
      //   ),
      // );
      // flutterLocalNotificationsPlugin.cancel(888);
      // await initNotifications();
      // MyAppNotifications().initPlatformDartServer(preferences.getString('refreshToken'));
      print('---------------------5555-----------------');
      print('mohamed iam in foreground');
      // if you don't using custom notification, uncomment this
      // service.setForegroundNotificationInfo(
      //   title: "My App Service",
      //   content: "Updated at ${DateTime.now()}",
      // );

  }

      /// you can see this log in logcat

      // test using external plugin
      // final deviceInfo = DeviceInfoPlugin();
      // String? device;
      // if (Platform.isAndroid) {
      //   final androidInfo = await deviceInfo.androidInfo;
      //   device = androidInfo.model;
      // }
      //
      // if (Platform.isIOS) {
      //   final iosInfo = await deviceInfo.iosInfo;
      //   device = iosInfo.model;
      // }
      //
      // service.invoke(
      //   'update',
      //   {
      //     "current_date": DateTime.now().toIso8601String(),
      //     "device": device,
      //   },
      // );

      );
}

///==================
// class MyApp extends StatefulWidget {
//   const MyApp({Key? key}) : super(key: key);
//
//   @override
//   State<MyApp> createState() => _MyAppState();
// }

// class _MyAppState extends State<MyApp> {
//   String text = "Stop Service";
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       home: Scaffold(
//         appBar: AppBar(
//           title: const Text('Service App'),
//         ),
//         body: Column(
//           children: [
//             StreamBuilder<Map<String, dynamic>?>(
//               stream: FlutterBackgroundService().on('update'),
//               builder: (context, snapshot) {
//                 if (!snapshot.hasData) {
//                   return const Center(
//                     child: CircularProgressIndicator(),
//                   );
//                 }
//
//                 final data = snapshot.data!;
//                 String? device = data["device"];
//                 DateTime? date = DateTime.tryParse(data["current_date"]);
//                 return Column(
//                   children: [
//                     Text(device ?? 'Unknown'),
//                     Text(date.toString()),
//                   ],
//                 );
//               },
//             ),
//             ElevatedButton(
//               child: const Text("Foreground Mode"),
//               onPressed: () {
//                 FlutterBackgroundService().invoke("setAsForeground");
//               },
//             ),
//             ElevatedButton(
//               child: const Text("Background Mode"),
//               onPressed: () {
//                 FlutterBackgroundService().invoke("setAsBackground");
//               },
//             ),
//             ElevatedButton(
//               child: Text(text),
//               onPressed: () async {
//                 final service = FlutterBackgroundService();
//                 var isRunning = await service.isRunning();
//                 if (isRunning) {
//                   service.invoke("stopService");
//                 } else {
//                   service.startService();
//                 }
//
//                 if (!isRunning) {
//                   text = 'Stop Service';
//                 } else {
//                   text = 'Start Service';
//                 }
//                 setState(() {});
//               },
//             ),
//             const Expanded(
//               child: LogView(),
//             ),
//           ],
//         ),
//         floatingActionButton: FloatingActionButton(
//           onPressed: () {},
//           child: const Icon(Icons.play_arrow),
//         ),
//       ),
//     );
//   }
// }
//
// class LogView extends StatefulWidget {
//   const LogView({Key? key}) : super(key: key);
//
//   @override
//   State<LogView> createState() => _LogViewState();
// }

// class _LogViewState extends State<LogView> {
//   late final Timer timer;
//   List<String> logs = [];
//
//   @override
//   void initState() {
//     super.initState();
//     timer = Timer.periodic(const Duration(seconds: 1), (timer) async {
//       final SharedPreferences sp = await SharedPreferences.getInstance();
//       await sp.reload();
//       logs = sp.getStringList('log') ?? [];
//       if (mounted) {
//         setState(() {});
//       }
//     });
//   }
//
//   @override
//   void dispose() {
//     timer.cancel();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return ListView.builder(
//       itemCount: logs.length,
//       itemBuilder: (context, index) {
//         final log = logs.elementAt(index);
//         return Text(log);
//       },
//     );
//   }
// }
