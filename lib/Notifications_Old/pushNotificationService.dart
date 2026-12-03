// import 'package:assets_audio_player/assets_audio_player.dart';
// //import 'package:audioplayer/audioplayer.dart';
// import 'package:flutter_local_notifications/flutter_local_notifications.dart';
// import 'package:wizzridedriverapp/AllScreens/mainscreen.dart';
// import 'package:wizzridedriverapp/AllScreens/registerationScreen.dart';
// import 'package:wizzridedriverapp/Models/rideDetails.dart';
// import 'package:wizzridedriverapp/Notifications/notificationDialog.dart';
// import 'package:wizzridedriverapp/WizzShare_Home_Pages/Home_Page_Main.dart';
// import 'package:wizzridedriverapp/configMaps.dart';
// import 'package:wizzridedriverapp/main.dart';
// import 'package:firebase_database/firebase_database.dart';
// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:flutter/material.dart';
// import 'dart:io' show Platform;
//
// import 'package:google_maps_flutter/google_maps_flutter.dart';
//
// import 'dart:async';
// import 'dart:convert';
//
// import 'package:http/http.dart' as http;
//
//
// import 'package:firebase_core/firebase_core.dart';
// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:flutter/foundation.dart';
//
// import 'package:wizzridedriverapp/message.dart';
// import 'package:wizzridedriverapp/message_list.dart';
// import 'package:wizzridedriverapp/permissions.dart';
// import 'package:wizzridedriverapp/token_monitor.dart';
//
// class PushNotificationService
// {
//   StreamSubscription? rideStreamSubscription;
//
//
//   Future initialize(context) async
//   {
//     print("THIS IS EXECUTING :: rrr");
//       FirebaseMessaging.instance.getInitialMessage().then((RemoteMessage? message) {
//         if (message != null) {
//           print("THIS IS EXECUTING ::");
//           // Navigator.pushNamed(context, '/message',
//           //     arguments: MessageArguments(message, true));
//
//         }
//       });
//
//       FirebaseMessaging.onMessage.listen((RemoteMessage message) {
//
//         print("THIS IS EXECUTING :: 22 ");
//
//         // Navigator.pushNamed(context, '/message',
//         //     arguments: MessageArguments(message, true));
//         retrieveRideRequestInfo(getRideRequestId(message), context);
//
//         RemoteNotification? notification = message.notification;
//         AndroidNotification? android = message.notification?.android;
//
//         if (notification != null && android != null) {
//           flutterLocalNotificationsPlugin.show(
//               notification.hashCode,
//               notification.title,
//               notification.body,
//               NotificationDetails(
//                 android: AndroidNotificationDetails(
//                   channel.id,
//                   channel.name,
//                   channelDescription: channel.description,
//                   // TODO add a proper drawable resource to android, for now using
//                   //      one that already exists in example app.
//                   icon: 'launch_background',
//                 ),
//               ));
//         }
//       });
//
//     await Firebase.initializeApp();
//     FirebaseMessaging.onBackgroundMessage(onBackgroundMessageHandler);
//
//
//
//     // FirebaseMessaging.onBackgroundMessage((RemoteMessage message) async {
//     //   print("THIS IS EXECUTING :: 44 ");
//     //   print('Notification received while app is in background :::');
//     //   await Firebase.initializeApp();
//     //   Bringtoforeground.bringAppToForeground();
//     //   retrieveRideRequestInfo(getRideRequestId(message), context);
//     //   RemoteNotification notification = message.notification;
//     //   AndroidNotification android = message.notification?.android;
//     //
//     //   if (notification != null && android != null) {
//     //     flutterLocalNotificationsPlugin.show(
//     //         notification.hashCode,
//     //         notification.title,
//     //         notification.body,
//     //         NotificationDetails(
//     //           android: AndroidNotificationDetails(
//     //             channel.id,
//     //             channel.name,
//     //             channel.description,
//     //             // TODO add a proper drawable resource to android, for now using
//     //             //      one that already exists in example app.
//     //             icon: 'launch_background',
//     //           ),
//     //         ));
//     //   }
//     //   return;
//     // });
//       FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
//
//         print("THIS IS EXECUTING :: 33 ");
//         print('A new onMessageOpenedApp event was published! :::');
//         retrieveRideRequestInfo(getRideRequestId(message), context);
//
//       });
//
//       // FirebaseMessaging.onBackgroundMessage((RemoteMessage message) {
//       //   Navigator.push(context, MaterialPageRoute(builder: (context) => HomePageMain()));
//       //   retrieveRideRequestInfo(getRideRequestId(message), context);
//       //   return;
//       // });
//
//
//   }
//
//   Future<String?> getToken() async
//   {
//     String? token = await FirebaseMessaging.instance.getToken();
//     print("This is token :: ");
//     print(token);
//     driversRef.child(currentfirebaseUser!.uid).child("token").set(token);
//     print("Token of driver is updated in FB:: ");
//     FirebaseMessaging.instance.subscribeToTopic("alldrivers");
//     FirebaseMessaging.instance.subscribeToTopic("allusers");
//     return token;
//   }
//
//   String getRideRequestId(RemoteMessage message)
//   {
//     String rideRequestId = "";
//     if(Platform.isAndroid)
//     {
//
//       print("message.data :: ${message.data}");
//       rideRequestId = message.data['ride_request_id'];
//       print("message.data :: $rideRequestId");
//        // const RemoteMessage(
//        //     {this.senderId,
//        //       this.category,
//        //       this.collapseKey,
//        //       this.contentAvailable = false,
//        //       this.data = const <String, dynamic>{},
//        //       this.from,
//        //       this.messageId,
//        //       this.messageType,
//        //       this.mutableContent = false,
//        //       this.notification,
//        //       this.sentTime,
//        //       this.threadId,
//        //       this.ttl});
//     }
//     else
//     {
//        //rideRequestId = message['ride_request_id'];
//       print("message.data :: ${message.data}");
//       rideRequestId = message.data['ride_request_id'];
//       print("message.data :: $rideRequestId");
//     }
//
//     return rideRequestId;
//   }
//
//   void retrieveRideRequestInfo(String rideRequestId, BuildContext context)
//   {
//     bool _isDialogShowing = false;
//     newRequestsRef.child(rideRequestId).once().then((DatabaseEvent event)
//     async {
//       if(event.snapshot.value != null)
//       {
//         DateTime? scheduledRideTime;
//         // if (event.snapshot.value['scheduled_ride_time'].toString().toLowerCase() == "now" ||
//         //     event.snapshot.value['scheduled_ride_time'] == null
//         // )
//         // {
//         //    scheduledRideTime = null;
//         // }
//         // else
//         //   scheduledRideTime = DateTime.parse(event.snapshot.value['scheduled_ride_time'].toString());
//         //
//         // double pickUpLocationLat = double.parse(event.snapshot.value['pickup']['latitude'].toString());
//         // double pickUpLocationLng = double.parse(event.snapshot.value['pickup']['longitude'].toString());
//         // String pickUpAddress = event.snapshot.value['pickup_address'].toString();
//         //
//         // double dropOffLocationLat = double.parse(event.snapshot.value['dropoff']['latitude'].toString());
//         // double dropOffLocationLng = double.parse(event.snapshot.value['dropoff']['longitude'].toString());
//         // String dropOffAddress = event.snapshot.value['dropoff_address'].toString();
//         //
//         // String paymentMethod = event.snapshot.value['payment_method'].toString();
//         //
//         // String rider_name = event.snapshot.value["rider_name"];
//         // String rider_phone = event.snapshot.value["rider_phone"];
//         // String rider_carType = event.snapshot.value["ride_type"];
//         // double rider_rating = double.parse(event.snapshot.value["rider_rating"].toString());
//         // String rider_profilepic = event.snapshot.value["rider_profilepic"];
//
//         // RideDetails rideDetails = RideDetails();
//         // rideDetails.ride_request_id = rideRequestId;
//         // rideDetails.pickup_address = pickUpAddress;
//         // rideDetails.dropoff_address = dropOffAddress;
//         // rideDetails.pickup = LatLng(pickUpLocationLat, pickUpLocationLng);
//         // rideDetails.dropoff = LatLng(dropOffLocationLat, dropOffLocationLng);
//         // rideDetails.payment_method = paymentMethod;
//         // rideDetails.rider_name = rider_name;
//         // rideDetails.rider_phone = rider_phone;
//         // rideDetails.rider_rating = rider_rating;
//         // rideDetails.rider_profilepic = rider_profilepic;
//         // rideDetails.carType = rider_carType;
//         // rideDetails.scheduledRideTime = scheduledRideTime;
//
//         print("Information :: ");
//         print("rideRequestRef1 ::: $rideRequestRef");
//         // print(rideDetails.pickup_address);
//         // print(rideDetails.dropoff_address);
//         print("This goes up 11 :::  ");
//         showDialog(
//           context: context,
//           barrierDismissible: false,
//           builder: (BuildContext context) {
//             _isDialogShowing = true;
//             return NotificationDialog(rideDetails: rideDetails,);
//           }
//         );
//         print("This goes up 12 :::  ");
//         rideStreamSubscription = rideRequestRef.onValue.listen((event) {
//
//           if (event.snapshot.value.toString() == "cancelled")
//             {
//               print("This goes up :::  ${event.snapshot.value.toString()}");
//             displayToastMessage("This request has been cancelled by the user", context);
//             rideRequestRef.set("searching");
//               //assetsAudioPlayer.pause();
//
//               if (_isDialogShowing == true) {
//               _isDialogShowing = false;
//               Navigator.pop(context);
//
//               }
//
//
//               rideStreamSubscription!.cancel();
//               rideStreamSubscription = null;
//
//           }
//           else if (event.snapshot.value.toString() == "timeout")
//           {
//
//             print("This goes down :::  ${event.snapshot.value.toString()}");
//             displayToastMessage("1 This request has timed out and gone to another driver.", context);
//             rideRequestRef.set("searching");
//             assetsAudioPlayer.pause();
//
//
//             if (_isDialogShowing == true) {
//               _isDialogShowing = false;
//               Navigator.pop(context);
//
//             }
//
//             rideStreamSubscription.cancel();
//             rideStreamSubscription = null;
//
//           }
//         });
//       }
//     });
//   }
//
// }
//
// Future<void> onBackgroundMessageHandler(RemoteMessage message) async {
//   await Firebase.initializeApp();
//   Bringtoforeground.bringAppToForeground();
//   print("Handling a background message --- ${message.data}");
//   print("THIS IS EXECUTING --- 44 ");
//   print('Notification received while app is in background ---');
//
//   messageNotification = message;
//   //
//   // d(message), context);
//   RemoteNotification notification = message.notification;
//   AndroidNotification android = message.notification?.android;
//
//   if (notification != null && android != null) {
//     flutterLocalNotificationsPlugin.show(
//         notification.hashCode,
//         notification.title,
//         notification.body,
//         NotificationDetails(
//           android: AndroidNotificationDetails(
//             channel.id,
//             channel.name,
//             channelDescription: channel.description,
//             // TODO add a proper drawable resource to android, for now using
//             //      one that already exists in example app.
//             icon: 'launch_background',
//           ),
//         ));
//   }
//
//   return message.data;
// }
//
