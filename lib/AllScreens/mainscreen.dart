//
// import 'dart:async';
// import 'dart:io';
// import 'package:firebase_database/firebase_database.dart';
// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart';
// import 'package:shimmer/shimmer.dart';
// import 'package:wizzridedriverapp/AllScreens/carInfoScreen.dart';
// import 'package:wizzridedriverapp/AllScreens/registerationScreen.dart';
// import 'package:wizzridedriverapp/Models/rideDetails.dart';
// import 'package:wizzridedriverapp/Notifications/notificationDialog.dart';
// import 'package:wizzridedriverapp/Notifications/pushNotificationService.dart';
// import 'package:wizzridedriverapp/configMaps.dart';
// import 'package:wizzridedriverapp/tabsPages/earningsTabPage.dart';
// import 'package:wizzridedriverapp/tabsPages/homeTabPage.dart';
// import 'package:wizzridedriverapp/tabsPages/profileTabPage.dart';
// import 'package:wizzridedriverapp/tabsPages/ratingTabPage.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';
//
//
// import '../main.dart';
//
// class MainScreen extends StatefulWidget
// {
//   static const String idScreen = "mainScreen";
//
//   @override
//   _MainScreenState createState() => _MainScreenState();
// }
//
//
//
// class _MainScreenState extends State<MainScreen> with SingleTickerProviderStateMixin
// {
//   late TabController tabController;
//   int selectedIndex = 0;
//
//   late StreamSubscription rideStreamSubscription;
//   void onItemClicked(int index)
//   {
//     setState(() {
//       selectedIndex = index;
//       tabController.index = selectedIndex;
//     });
//   }
//
//   @override
//   void initState() {
//     // TODO: implement initState
//     super.initState();
//     driversRef.child(currentfirebaseUser!.uid).child("car_details").once().then((DatabaseEvent event) {
//       if (event.snapshot.value == null){
//         showDialog(
//             barrierDismissible: false,
//             context: context,
//             builder: (BuildContext context) {
//               return StatefulBuilder(
//                   builder: (context, setState) {
//                     return Center(
//                       child: Container(
//                         height: 250,
//                         width:
//                         MediaQuery
//                             .of(context)
//                             .size
//                             .width -
//                             40,
//                         child: Card(
//                           color: Colors.yellow[050],
//                           shape: RoundedRectangleBorder(
//                               borderRadius: BorderRadius.circular(10)),
//                           child: Stack(
//                               alignment: Alignment.topRight,
//                               children: [
//                                 // IconButton(
//                                 //     icon: Icon(Icons.close),
//                                 //     onPressed: () {
//                                 //       Navigator.pop(context);
//                                 //     }),
//                                 Padding(
//                                   padding: const EdgeInsets.symmetric(
//                                       horizontal: 8, vertical: 30),
//                                   child: Column(
//                                     mainAxisAlignment:
//                                     MainAxisAlignment.spaceBetween,
//                                     crossAxisAlignment: CrossAxisAlignment
//                                         .center,
//                                     children: [
//                                       Text(
//                                         'Note',
//                                         textScaleFactor: 1.8,
//                                         style: TextStyle(
//                                             color: Colors.grey[700],
//                                             fontWeight: FontWeight.w700,
//                                             fontFamily: 'Montserrat'),
//                                       ),
//                                       Padding(
//                                         padding: const EdgeInsets
//                                             .only(
//
//                                           left: 20,
//                                           right: 20,
//
//                                         ),
//                                         child: Text(
//                                           'Your vehicle information is not updated. Update this information.',
//                                           textScaleFactor: 1,
//                                           style: TextStyle(
//                                               color: Colors.grey[700],
//                                               fontWeight: FontWeight.w700,
//                                               fontFamily: 'Montserrat'),
//                                         ),
//
//                                       ),
//                                       ButtonTheme(
//                                         height: 45,
//                                         child: MaterialButton(
//                                           //elevation: 10,
//                                           onPressed: () {
//                                             Navigator.push(context, MaterialPageRoute(builder: (context) => CarInfoScreen()));
//                                           },
//                                           shape: RoundedRectangleBorder(
//                                               borderRadius: BorderRadius
//                                                   .circular(
//                                                   5.0)),
//                                           padding: EdgeInsets.all(0.0),
//                                           child: Ink(
//                                             decoration: BoxDecoration(
//                                                 gradient: LinearGradient(
//                                                   colors: [
//                                                     Colors.deepPurple,
//                                                     Colors.pink
//                                                   ],
//                                                   begin: Alignment.centerLeft,
//                                                   end: Alignment.centerRight,
//                                                 ),
//                                                 borderRadius: BorderRadius
//                                                     .circular(
//                                                     5.0)
//                                             ),
//                                             child: Shimmer.fromColors(
//                                               period: Duration(seconds: 2),
//                                               baseColor: Colors.white,
//                                               //baseColor: Colors.grey[300],
//                                               highlightColor: Colors
//                                                   .grey[800]!,
//                                               child: Container(
//                                                 constraints: BoxConstraints(
//                                                     maxWidth: 300,
//                                                     minHeight: 45.0),
//                                                 alignment: Alignment.center,
//                                                 child: Text(
//                                                   "OK",
//                                                   textAlign: TextAlign.center,
//                                                   style: TextStyle(
//                                                       color: Colors.white
//                                                   ),
//                                                 ),
//                                               ),
//                                             ),
//                                           ),
//                                         ),
//
//
//                                       ),
//                                     ],
//                                   ),
//                                 ),
//                               ]
//                           ),
//                         ),
//                       ),
//                     );
//                   });
//             });
//       }
//     });
//     rideRequestRef.onValue.listen((event) {
//
//       if (event.snapshot.value.toString().substring(0,1) == "-")
//       {
//         print("Ride :::  ${event.snapshot.value.toString()}");
//         displayToastMessage(" REQUEST INCOMING", context);
//         setState(() {
//           selectedIndex = 0;
//           tabController.index = selectedIndex;
//         });
//         // Bringtoforeground.bringAppToForeground();
//       }
//
//     });
//
//     //PushNotificationService pushNotificationService = PushNotificationService();
//     // pushNotificationService.initialize(context);
//     // pushNotificationService.getToken();
//
//     tabController = TabController(length: 4, vsync: this);
//
//
//
//   }
//
//   @override
//   void dispose() {
//     // TODO: implement dispose
//     super.dispose();
//     tabController.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     print("rideRequestRef111 ::: $rideRequestRef");
//
//     return Scaffold(
//       body: TabBarView(
//         physics: NeverScrollableScrollPhysics(),
//         controller: tabController,
//         children: [
//           HomeTabPage(),
//           EarningsTabPage(),
//           RatingTabPage(),
//           ProfileTabPage(),
//         ],
//       ),
//       bottomNavigationBar: BottomNavigationBar(
//         items: <BottomNavigationBarItem>[
//
//           BottomNavigationBarItem(
//             icon: Icon(Icons.home),
//             label: "Home",
//           ),
//
//           BottomNavigationBarItem(
//             icon: Icon(Icons.credit_card),
//             label: "Earnings",
//           ),
//
//           BottomNavigationBarItem(
//             icon: Icon(Icons.star),
//             label: "Ratings",
//           ),
//
//           BottomNavigationBarItem(
//             icon: Icon(Icons.person),
//             label: "Account",
//           ),
//
//         ],
//         unselectedItemColor: Colors.grey,
//         selectedItemColor: Colors.black,
//         type: BottomNavigationBarType.fixed,
//         selectedLabelStyle: TextStyle(fontSize: 12.0),
//         showUnselectedLabels: true,
//         currentIndex: selectedIndex,
//         onTap: onItemClicked,
//       ),
//     );
//   }
//
//
//
// }
