//import 'package:assets_audio_player/assets_audio_player.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:wizzridedriverapp/Notifications/Custom_Notification.dart';
import 'package:wizzridedriverapp/WizzShare_Home_Pages/Alert_Page.dart';
import 'package:wizzridedriverapp/WizzShare_Home_Pages/Home_Page_Main.dart';
import 'package:wizzridedriverapp/main.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'dart:io' show Platform;
import 'package:wizzridedriverapp/globals/globals.dart' as globals;

import 'dart:async';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import 'package:wizzridedriverapp/configMaps.dart';

//import 'package:wizzridedriverapp/message.dart';
// import 'package:wizzridedriverapp/message_list.dart';
// import 'package:wizzridedriverapp/permissions.dart';
// import 'package:wizzridedriverapp/token_monitor.dart';

// import '../configMaps.dart';

class PushNotificationService
{
  Future<void> _launchURL(String url) async {
    final Uri toLaunch = Uri(scheme: 'https', host: url.toString().replaceAll("https://", "").replaceAll("http://", ""), path: 'headers/');
    if (!await launchUrl(toLaunch, mode: LaunchMode.inAppBrowserView)) {
      throw Exception('Could not launch $url');
    }
  }

  Future initialize(context) async {

    print("------------INITIALIZING NOTIFICATIONS");
      FirebaseMessaging.instance.getInitialMessage().then((RemoteMessage? message) {
        print("THIS IS EXECUTING :: 00");
        // I think this is useless.. because though this gets executed at the start of the app the data["url"] is always empty.
        // if (message != null) {
        //
        //   if (message.data['url'].toString().substring(0,2) == '["')
        //   {
        //     message.data['url'] = message.data['url'].toString().substring(2);
        //   }
        //   if (message.data['url'].endsWith('"]') )
        //   {
        //     message.data['url'] = message.data['url'].toString().substring(0, message.data['url'].toString().length - 2 );
        //   }
        //
        //   message.data['url'] = message.data['url'].toString().replaceAll(r'\', "");
        //
        //   //retrieveRideRequestInfo(getRideRequestId(message), context);
        //   if (message.data["url"] != "null" && message.data["url"] != null && message.data["url"].contains("http"))
        //   {
        //     _launchURL(message.data["url"]);
        //   }
        //
        //   else if (message.data["url"].toLowerCase().contains("/instantbooking"))
        //   {
        //     print('inside selectNotification 131::: ${message.data["url"]}');
        //     Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => HomePageMain(preSelectedIndex: 2)));
        //     // This is executing when the notification is opening while the app is in foreground.
        //
        //   }
        //
        //   else if (message.data["url"].toLowerCase().contains("/driveralert_"))
        //   {
        //     // Store it somewhere (SharedPreferences or similar) because
        //     // in background you might not have context yet
        //     //print('inside selectNotification ::: $message.data["url"]');
        //
        //     List breakList = message.data["url"].toString().split("_");
        //     String _TID = breakList[1];
        //     String _Message = breakList[2];
        //
        //     Navigator.push(context, MaterialPageRoute(builder: (context) => IncomingAlertPage(message: _Message, tid: _TID,)));
        //
        //     // This is executing when the notification is opening while the app is in foreground.
        //   }
        //
        // }
      });

      FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
        //ios this is working for foreground
        print("THIS IS EXECUTING :: 22 ${message}");

        //RemoteNotification? notification = message.notification;
        // AndroidNotification? android = message.notification?.android;
        // AppleNotification? apple = message.notification?.apple;

        // NotificationHelper.showOrderNotification(
        //   title: "Order on the way",
        //   body: "Arriving in 3 mins",
        // );


        if (message.data["sound"] == "alarm_notification") {
          print("inside alarm: 1");
          flutterLocalNotificationsPlugin.show(
            DateTime.now().millisecondsSinceEpoch.remainder(100000),
            message.data['title'],
            message.data['body'],
            NotificationDetails(
              android: AndroidNotificationDetails(
                alarmChannel.id,
                alarmChannel.name,
                channelDescription: alarmChannel.description,
                importance: Importance.max,
                priority: Priority.max,
                sound: RawResourceAndroidNotificationSound(message.data["sound"]),
                icon: '@drawable/app_icon',
                //largeIcon: const DrawableResourceAndroidBitmap('@drawable/appicon'),
                color: Color.fromARGB(255, 0, 0, 0),
              ),
              iOS: DarwinNotificationDetails(
                  presentSound: true,
                  sound: message.data["sound"] + ".caf"
              ),
            ),
            payload: message.data['url'],
          );
        }
        else  {
          print("inside normal: ");
          flutterLocalNotificationsPlugin.show(
            DateTime.now().millisecondsSinceEpoch.remainder(100000),
            message.data['title'],
            message.data['body'],
            NotificationDetails(
              android: AndroidNotificationDetails(
                normalChannel.id,
                normalChannel.name,
                channelDescription: normalChannel.description,
                importance: Importance.max,
                priority: Priority.max,
                sound: RawResourceAndroidNotificationSound(message.data["sound"]),
                icon: '@drawable/app_icon',
                //largeIcon: const DrawableResourceAndroidBitmap('@drawable/appicon'),
                color: Color.fromARGB(255, 0, 0, 0),
                //ledColor: Color.fromARGB(255, 0, 0, 0),
              ),
              iOS: DarwinNotificationDetails(
                presentSound: true,
                sound: message.data["sound"] + ".caf",
              ),
            ),
            payload: message.data['url'],
          );
        }
      });

      FirebaseMessaging.onBackgroundMessage(onBackgroundMessageHandler); // This also seems to be useless.

      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) async {
        // This executes  when the notification is tapped in the background mode.
        // selectNotification function in the Home Page is taking over.. This is also not running because of it may be.
        print("THIS IS EXECUTING :: 33 ");

        if (message.data['url'].toString().substring(0,2) == '["')
        {
          message.data['url'] = message.data['url'].toString().substring(2);
        }
        if (message.data['url'].endsWith('"]') )
        {
          message.data['url'] = message.data['url'].toString().substring(0, message.data['url'].toString().length - 2 );
        }

        message.data['url'] = message.data['url'].toString().replaceAll(r'\', "");

        //retrieveRideRequestInfo(getRideRequestId(message), context);
        if (message.data["url"] != "null" && message.data["url"] != null && message.data["url"].contains("http"))
        {
            _launchURL(message.data["url"]);
          }

        else if (message.data["url"].toLowerCase().contains("/instantbooking"))
        {
          // Store it somewhere (SharedPreferences or similar) because
          // in background you might not have context yet
          print('inside selectNotification 222::: ${message.data["url"]}');
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => HomePageMain()));

          // This is executing when the notification is opening while the app is in foreground.

        }

        else if (message.data["url"].toLowerCase().contains("/driveralert_"))
        {
          // Store it somewhere (SharedPreferences or similar) because
          // in background you might not have context yet
          //print('inside selectNotification ::: $message.data["url"]');

          List breakList = message.data["url"].toString().split("_");
          String _TID = breakList[1];
          String _Message = breakList[2];

          Navigator.push(context, MaterialPageRoute(builder: (context) => IncomingAlertPage(message: _Message, tid: _TID,)));

          // This is executing when the notification is opening while the app is in foreground.
        }

      });
  }

  Future<void> getToken(String phone) async {
    riderToken = await FirebaseMessaging.instance.getToken();
    print("This is token :: ");
    print(riderToken);
    print("This is phone :: $phone");
    await updateTokenIDinSQL(phone, riderToken!);
    FirebaseMessaging.instance.subscribeToTopic("alldrivers");
    FirebaseMessaging.instance.subscribeToTopic("allusers");
  }

  updateTokenIDinSQL(String phone, String token) async {
    var url = Uri.parse('https://www.wizzride.com/app/api/getSrcDestPickDrop.php');
    print("Phone :: $phone");
    var data = {
      'page': 'updatedrivertoken',
      'driverNo': phone,
      'token': token,
    };
    var response = await http.post(url, body: json.encode(data));
    var message = jsonDecode(response.body);

    print("Token of driver is updated in SQL:: 1");
  }
}


Future<Map<String, dynamic>> onBackgroundMessageHandler(RemoteMessage message) async {
//  await Firebase.initializeApp();
  print("Handling a background message --- ${message.data}");
  print("THIS IS EXECUTING --- 44 ");
  print('Notification received while app is in background ---');

  // RemoteNotification? notification = message.notification;
  // AndroidNotification? android = message.notification?.android;
  // AppleNotification? apple =   message.notification?.apple;


  if (message.data["sound"] == "alarm_notification") {
    print("inside alarm: 1");
    flutterLocalNotificationsPlugin.show(
      DateTime.now().millisecondsSinceEpoch.remainder(100000),
      message.data['title'],
      message.data['body'],
      NotificationDetails(
        android: AndroidNotificationDetails(
          alarmChannel.id,
          alarmChannel.name,
          channelDescription: alarmChannel.description,
          importance: Importance.max,
          priority: Priority.max,
          sound: RawResourceAndroidNotificationSound(message.data["sound"]),
          icon: '@drawable/app_icon',
          //largeIcon: const DrawableResourceAndroidBitmap('@drawable/appicon'),
          color: Color.fromARGB(255, 0, 0, 0),
        ),
        iOS: DarwinNotificationDetails(
            presentSound: true,
            sound: message.data["sound"] + ".caf"
        ),
      ),
      payload: message.data['url'],
    );
  }
  else  {
    print("inside normal: ");
    flutterLocalNotificationsPlugin.show(
      DateTime.now().millisecondsSinceEpoch.remainder(100000),
      message.data['title'],
      message.data['body'],
      NotificationDetails(
        android: AndroidNotificationDetails(
          normalChannel.id,
          normalChannel.name,
          channelDescription: normalChannel.description,
          importance: Importance.max,
          priority: Priority.max,
          sound: RawResourceAndroidNotificationSound(message.data["sound"]),
          icon: '@drawable/app_icon',
          //largeIcon: const DrawableResourceAndroidBitmap('@drawable/appicon'),
          color: Color.fromARGB(255, 0, 0, 0),
          //ledColor: Color.fromARGB(255, 0, 0, 0),
        ),
        iOS: DarwinNotificationDetails(
          presentSound: true,
          sound: message.data["sound"] + ".caf",
        ),
      ),
      payload: message.data['url'],
    );
  }

  return message.data;
}