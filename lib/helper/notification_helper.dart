import 'dart:io';

// import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:http/http.dart' as http;
import 'package:sixvalley_delivery_boy/controller/menu_controller.dart';
import 'package:sixvalley_delivery_boy/controller/order_controller.dart';
import 'package:sixvalley_delivery_boy/controller/profile_controller.dart';
import 'package:sixvalley_delivery_boy/utill/app_constants.dart';
const AndroidInitializationSettings initializationSettingsAndroid =
AndroidInitializationSettings('notification_icon');

/// Note: permissions aren't requested here just to demonstrate that can be
/// done later
final DarwinInitializationSettings initializationSettingsIOS =
DarwinInitializationSettings(
  requestAlertPermission: false,
  requestBadgePermission: false,
  requestSoundPermission: false,
);

final InitializationSettings initializationSettings = InitializationSettings(
  android: initializationSettingsAndroid,
  iOS: initializationSettingsIOS,
);
late AndroidNotificationChannel channel;

Future<void> initialize(FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin) async {
  flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<
      AndroidFlutterLocalNotificationsPlugin>()?.requestNotificationsPermission();
  if (!kIsWeb) {
    channel = const AndroidNotificationChannel(
        '6valley_delivery', // id
        '6valley_delivery Name', // title
        description:
        'This channel is used for important notifications.', // description
        importance: Importance.max,
        enableVibration: true);

    flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

    /// Create an Android Notification Channel.
    ///
    /// We use this channel in the `AndroidManifest.xml` file to override the
    /// default FCM channel to enable heads up notifications.
    await flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);

    /// Update the iOS foreground notification presentation options to allow
    /// heads up notifications.
    await FirebaseMessaging.instance
        .setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );
  }
  flutterLocalNotificationsPlugin.initialize(initializationSettings,
      onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
      onDidReceiveNotificationResponse: onSelectNotification);
  FirebaseMessaging.instance
      .getInitialMessage()
      .then((RemoteMessage? message) {
    print("Here is data NotifyHere $message");
  });


  FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
    Get.find<OrderController>().getCurrentOrders();
    Get.find<ProfileController>().getProfile();
    print("Notification Message : ${message.notification}");
    NotificationHelper().showNotification(message, flutterLocalNotificationsPlugin, true);
  });
  FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
    debugPrint("onMessageOpenedApp: ${message.data}");
    Get.find<OrderController>().getCurrentOrders();
  });


}

Future<dynamic> onSelectNotification(
    NotificationResponse notificationResponse) async {
  if (notificationResponse.payload!.isNotEmpty) {
    Get.find<BottomMenuController>().selectOrderHistoryScreen(fromHome: true);
    Get.find<OrderController>().setOrderTypeIndex(0);
    print(" Notification here :${notificationResponse.payload}");

  }
}
Future<dynamic> notificationTapBackground(
    NotificationResponse notificationResponse) async {
  if (notificationResponse.payload!.isNotEmpty) {
    print(" Notification here 2:${notificationResponse.payload}");

  }
}
class NotificationHelper {



   Future<void> showNotification(RemoteMessage message, FlutterLocalNotificationsPlugin? fln, bool data,{ bool notificationSound = true}) async {
    String? title;
    String? body;
    String? orderID;
    String? image;
    if(message.data.isNotEmpty ) {
      title = message.data['title'];
      body = message.data['body'];
      orderID = message.data['order_id'];
      image = (message.data['image'] != null && message.data['image'].isNotEmpty)
          ? message.data['image'].startsWith('http') ? message.data['image']
          : '${AppConstants.baseUri}/storage/app/public/notification/${message.data['image']}' : null;
    }else {
      title = message.notification!.title;
      body = message.notification!.body;
      orderID = message.notification!.titleLocKey;
      if(Platform.isAndroid) {
        image = (message.notification!.android!.imageUrl != null && message.notification!.android!.imageUrl!.isNotEmpty)
            ? message.notification!.android!.imageUrl!.startsWith('http') ? message.notification!.android!.imageUrl
            : '${AppConstants.baseUri}/storage/app/public/notification/${message.notification!.android!.imageUrl}' : null;
      }else if(Platform.isIOS) {
        image = (message.notification!.apple!.imageUrl != null && message.notification!.apple!.imageUrl!.isNotEmpty)
            ? message.notification!.apple!.imageUrl!.startsWith('http') ? message.notification!.apple!.imageUrl
            : '${AppConstants.baseUri}/storage/app/public/notification/${message.notification!.apple!.imageUrl}' : null;
      }
    }
    // if(data) {
    //   title = message.data['title'];
    //   body = message.data['body'];
    //   orderID = message.data['order_id'];
    //   image = (message.data['image'] != null && message.data['image'].isNotEmpty)
    //       ? message.data['image'].startsWith('http') ? message.data['image']
    //       : '${AppConstants.baseUri}/storage/app/public/notification/${message.data['image']}' : null;
    // }else {
    //   title = message.notification!.title;
    //   body = message.notification!.body;
    //   orderID = message.notification!.titleLocKey;
    //   if(GetPlatform.isAndroid) {
    //     image = (message.notification!.android!.imageUrl != null && message.notification!.android!.imageUrl!.isNotEmpty)
    //         ? message.notification!.android!.imageUrl!.startsWith('http') ? message.notification!.android!.imageUrl
    //         : '${AppConstants.baseUri}/storage/app/public/notification/${message.notification!.android!.imageUrl}' : null;
    //   }else if(GetPlatform.isIOS) {
    //     image = (message.notification!.apple!.imageUrl != null && message.notification!.apple!.imageUrl!.isNotEmpty)
    //         ? message.notification!.apple!.imageUrl!.startsWith('http') ? message.notification!.apple!.imageUrl
    //         : '${AppConstants.baseUri}/storage/app/public/notification/${message.notification!.apple!.imageUrl}' : null;
    //   }
    // }

    if(image != null && image.isNotEmpty) {
      try{
        await showBigPictureNotificationHiddenLargeIcon(title, body, orderID, image, fln!);
      }catch(e) {
        await showBigTextNotification(title, body!, orderID, fln!);
      }
    }else {

      await showBigTextNotification(title, body!, orderID, fln!);
      print("Notification Data : $body");
    }
  }

   Future<void> showTextNotification(String title, String body, String orderID, FlutterLocalNotificationsPlugin fln, {bool playSound = true}) async {
    const AndroidNotificationDetails androidPlatformChannelSpecifics = AndroidNotificationDetails(
      '6valley_delivery', '6valley_delivery name', playSound:  true,
      importance: Importance.max, priority: Priority.max, sound: RawResourceAndroidNotificationSound('notification'),
    );
    const NotificationDetails platformChannelSpecifics = NotificationDetails(android: androidPlatformChannelSpecifics);
    await fln.show(0, title, body, platformChannelSpecifics, payload: orderID);
  }

   Future<void> showBigTextNotification(String? title, String body, String? orderID, FlutterLocalNotificationsPlugin fln, {bool playSound = true}) async {
    BigTextStyleInformation bigTextStyleInformation = BigTextStyleInformation(
      body, htmlFormatBigText: true,
      contentTitle: title, htmlFormatContentTitle: true,
    );
    AndroidNotificationDetails androidPlatformChannelSpecifics = AndroidNotificationDetails(
      '6valley_delivery channel id', '6valley_delivery name', importance: Importance.max,
      styleInformation: bigTextStyleInformation, priority: Priority.max, playSound: true,
      sound: const RawResourceAndroidNotificationSound('notification'),
    );
    NotificationDetails platformChannelSpecifics = NotificationDetails(android: androidPlatformChannelSpecifics);
    await fln.show(0, title, body, platformChannelSpecifics, payload: orderID);
  }

   Future<void> showBigPictureNotificationHiddenLargeIcon(String? title, String? body, String? orderID, String image, FlutterLocalNotificationsPlugin fln,{bool playSound = true}) async {
    final String largeIconPath = await _downloadAndSaveFile(image, 'largeIcon');
    final String bigPicturePath = await _downloadAndSaveFile(image, 'bigPicture');
    final BigPictureStyleInformation bigPictureStyleInformation = BigPictureStyleInformation(
      FilePathAndroidBitmap(bigPicturePath), hideExpandedLargeIcon: true,
      contentTitle: title, htmlFormatContentTitle: true,
      summaryText: body, htmlFormatSummaryText: true,
    );
    final AndroidNotificationDetails androidPlatformChannelSpecifics = AndroidNotificationDetails(
      '6valley_delivery', '6valley_delivery name',
      largeIcon: FilePathAndroidBitmap(largeIconPath), priority: Priority.max, playSound: playSound? true: false,
      styleInformation: bigPictureStyleInformation, importance: Importance.max,
      sound: const RawResourceAndroidNotificationSound('notification'),
    );
    final NotificationDetails platformChannelSpecifics = NotificationDetails(android: androidPlatformChannelSpecifics);
    await fln.show(0, title, body, platformChannelSpecifics, payload: orderID);
  }

   Future<String> _downloadAndSaveFile(String url, String fileName) async {
    final Directory directory = await getApplicationDocumentsDirectory();
    final String filePath = '${directory.path}/$fileName';
    final http.Response response = await http.get(Uri.parse(url));
    final File file = File(filePath);
    await file.writeAsBytes(response.bodyBytes);
    return filePath;
  }

}
@pragma('vm:entry-point')
Future<dynamic> myBackgroundMessageHandler(RemoteMessage message) async {
  debugPrint("onBackground: ${message.notification!.title}/${message.notification!.body}/${message.notification!.titleLocKey}");
  var androidInitialize = const AndroidInitializationSettings('notification_icon');
  var iOSInitialize = const DarwinInitializationSettings();
  var initializationsSettings = InitializationSettings(android: androidInitialize, iOS: iOSInitialize);
  FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
  flutterLocalNotificationsPlugin.initialize(initializationsSettings);
  NotificationHelper().showNotification(message, flutterLocalNotificationsPlugin, true);
}
