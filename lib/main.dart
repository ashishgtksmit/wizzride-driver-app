import 'dart:async';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:upgrader/upgrader.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:wizzridedriverapp/WizzShare_Home_Pages/Alert_Page.dart';
import 'package:wizzridedriverapp/WizzShare_Home_Pages/Home_Page_Main.dart';
import 'package:wizzridedriverapp/WizzShare_Login_Pages/Login_Page_1.dart';
import 'package:wizzridedriverapp/WizzShare_Login_Pages/OnBoardingPage.dart';
import 'package:wizzridedriverapp/configMaps.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:wizzridedriverapp/AllScreens/loginScreen.dart';
import 'package:wizzridedriverapp/globals/globals.dart' as globals;



@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print('Showing notification when a background (minimised) message arrives::: ${message.messageId}');
  print("Showing notification when a background (minimised) message arrives:::: ${message.data["sound"]}");

  await Firebase.initializeApp();


  if (message.data["sound"] == "alarm_notification") {
    print("inside alarm: 122");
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
          fullScreenIntent: true, // 👈 brings app to foreground on Android
          category: AndroidNotificationCategory.call, // 👈 treat like a call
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

}

// @pragma('vm:entry-point')
// void notificationTapBackground(NotificationResponse notificationResponse) {
//   // ignore: avoid_print
//   selectNotificationStream.add(notificationResponse.payload);
//   lalaland = 'App relaunch Has Executed 22';
//   print('notification payload:::1 ${notificationResponse.payload}');
//
//   String? payload = notificationResponse.payload;
//   if (payload != null) {
//     if (payload.toLowerCase().contains("http")) {
//       // Navigator.push(
//       //   context,
//       //   MaterialPageRoute<void>(
//       //       builder: (context) => WebViewPage(url: payload)),
//       // );
//
//       if (payload.toString().substring(0,2) == '["')
//       {
//         payload = payload.toString().substring(2);
//       }
//       if (payload.endsWith('"]') )
//       {
//         payload = payload.toString().substring(0, payload.toString().length - 2 );
//       }
//       payload = payload.toString().replaceAll(r'\', "");
//
//       print('notification payload:::2 $payload');
//       _launchURL(payload);
//     }
//     else if (payload.toLowerCase().contains("page"))
//     {
//       // Navigator.push(
//       //   context,
//       //   MaterialPageRoute<void>(
//       //       builder: (context) => payload),
//       // );
//     }
//
//   }
// }

final StreamController<String?> selectNotificationStream = StreamController<String?>.broadcast();


Future<void> _launchURL(String url) async {
  final Uri toLaunch = Uri(scheme: 'https', host: url.toString().replaceAll("https://", "").replaceAll("http://", ""), path: 'headers/');
  if (!await launchUrl(toLaunch, mode: LaunchMode.inAppBrowserView)) {
    throw Exception('Could not launch $url');
  }
}


final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

const AndroidNotificationChannel alarmChannel = AndroidNotificationChannel(
  'alarm_channel',
  'Alarm Notifications',
  description: 'Plays alarm sound',
  importance: Importance.max,
  playSound: true,
  sound: RawResourceAndroidNotificationSound('alarm_notification'),
);

const AndroidNotificationChannel normalChannel = AndroidNotificationChannel(
  'normal_channel',
  'Normal Notifications',
  description: 'Plays normal sound',
  importance: Importance.max,
  playSound: true,
  sound: RawResourceAndroidNotificationSound('normal_notification'),
);



String? selectedNotificationPayload;

String? lalaland ;


Future<void> main() async
{
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp();

  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);




  SharedPreferences prefs = await SharedPreferences.getInstance();
  var phone = prefs.getString('phone');
  var name = prefs.getString('name');
  var profilePic = prefs.getString('profilePic');
  var firstTime = prefs.getString('firstTime');
  var carType = prefs.getString('carType');
  var carNo = prefs.getString('carNo');

  var trips = prefs.getString('trips');
  var bloodGroupType = prefs.getString('bloodGroupType');
  var joiningDate = prefs.getString('joiningDate');
  var alternateNo = prefs.getString('alternateNo');
  var address = prefs.getString('address');
  var dlNo = prefs.getString('dlNo');
  var emergencyName = prefs.getString('emergencyName');
  var emergencyRelation = prefs.getString('emergencyRelation');
  var emergencyNo = prefs.getString('emergencyNo');


  if (phone != '') {
    globals.isLoggedIn = true;
    globals.firstTime = firstTime;
    globals.userProfile = {
      "name": name,
      "picture": {
        "data": {
          "height": 960,
          "is_silhouette": false,
          "url": profilePic,
          "width": 960
        }
      },
      "id": "1151302751995594",
      "phone": phone,
      "carType": carType,
      "carNo": carNo,
      "trips" : trips,
      "bloodGroupType" : bloodGroupType,
      "joiningDate" : joiningDate,
      "alternateNo" : alternateNo,
      "address" : address,
      "dlNo" : dlNo,
      "emergencyName" : emergencyName,
      "emergencyRelation" : emergencyRelation,
      "emergencyNo" : emergencyNo,
    };

    print('CHECK THIS OUT part 2: ${globals.isLoggedIn} ${globals.userProfile} ');
  }
  runApp(MyApp(firstTime: firstTime, phone: phone, lalaland: lalaland,));
}



DatabaseReference driversRef = FirebaseDatabase.instance.ref().child("drivers");
DatabaseReference usersRef = FirebaseDatabase.instance.ref().child("users");
DatabaseReference rideRequestRef = FirebaseDatabase.instance.ref().child("Ride Requests");
DatabaseReference locationRef = FirebaseDatabase.instance.ref().child("sharedAvailableDrivers");
DatabaseReference homeRef = FirebaseDatabase.instance.ref().child("Trending Now");
DatabaseReference offersRef = FirebaseDatabase.instance.ref().child("Offers");
DatabaseReference newsRef = FirebaseDatabase.instance.ref().child("Travel News");
DatabaseReference tagsRef = FirebaseDatabase.instance.ref().child("Tags");


class MyApp extends StatefulWidget {
  var firstTime;
  var phone;
  var temp;
  var lalaland;
  MyApp({ this.firstTime, this.phone, this.temp, this.lalaland});


  @override
  _MyAppState createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {


  @override
  Widget build(BuildContext context) {


    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
      statusBarColor: Colors.white, // Set the status bar color to white
      statusBarIconBrightness: Brightness.dark, // For Android (dark = black icons)
      statusBarBrightness: Brightness.light,    // For iOS (light = black icons)
    ));

    return MaterialApp(
      color: Colors.white,
      debugShowCheckedModeBanner: false,
      title: 'Wizzride Driver App',
      theme: ThemeData(
        scaffoldBackgroundColor: Colors.white,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.white),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white, // Set the app bar color here
        ),
        primaryColor: Colors.white,
        dividerColor: Colors.transparent,
        pageTransitionsTheme: PageTransitionsTheme(
          builders: {
            TargetPlatform.android: ZoomPageTransitionsBuilder(),
            TargetPlatform.iOS: ZoomPageTransitionsBuilder(),
          },
        ),
      ),
      //home: const MyHomePage(title: 'Wizzride App Home Page'),
      // home: LogInPage1()

      // home:  (initialRoute == 'HomePage')
      //      ? (widget.email != null ? InterCityHomePage() : ((widget.firstTime == 'false')
      //         ? LogInPage1()
      //         : OnBoardingPage1()))
      //  //: ((itsURL == true) ? WebViewExample(url: selectedNotificationPayload) : MyApp(email: email, firstTime: firstTime, phone: phone, notificationAppLaunchDetails: notificationAppLaunchDetails)));
      //      : ((itsURL == true) ? WebViewExample(url: selectedNotificationPayload) : MyBookingsPage()));


      home: UpgradeAlert(
        showIgnore: false,
        showLater: false,
        //child: widget.email != null ? HomePageNew() :
        child: widget.phone != null ? HomePageMain(lalaland: widget.lalaland) :
        //child: widget.email != null ?   OnBoardingPage1() :
        ((widget.firstTime == 'false')
            ? LogInPage1()
            : OnBoardingPage1()),
      ),

    );
  }
}

