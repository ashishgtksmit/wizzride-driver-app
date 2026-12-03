// import 'dart:async';
// import 'dart:math';
// import 'dart:ui';
// import 'package:background_location/background_location.dart';
// import 'package:firebase_core/firebase_core.dart';
// import 'package:firebase_database/firebase_database.dart';
// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:flutter/cupertino.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_geofire/flutter_geofire.dart';
// import 'package:geolocator/geolocator.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart';
// import 'package:lottie/lottie.dart';
// import 'package:move_to_background/move_to_background.dart';
// import 'package:permission_handler/permission_handler.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';
// import 'package:intl/intl.dart';
// import 'package:smooth_star_rating/smooth_star_rating.dart';
// import 'package:url_launcher/url_launcher.dart';
// import 'package:wakelock/wakelock.dart';
// import 'package:wizzridedriverapp/AllScreens/drawer.dart';
// import 'package:wizzridedriverapp/AllScreens/registerationScreen.dart';
// import 'package:wizzridedriverapp/AllScreens/vendorDrawer.dart';
// import 'package:wizzridedriverapp/AllWidgets/BiddingDialogBox.dart';
// import 'package:wizzridedriverapp/Models/address.dart';
// import 'package:wizzridedriverapp/Notifications/pushNotificationServiceBidding.dart';
// import 'package:wizzridedriverapp/WizzShare_Home_Pages/View_Passenger_List.dart';
// import 'package:wizzridedriverapp/main.dart';
//
// import '../configMaps.dart';
//
//
// class VendorConfirmedBookings extends StatefulWidget {
//
//   @override
//   _VendorConfirmedBookingsState createState() => _VendorConfirmedBookingsState();
// }
//
// class _VendorConfirmedBookingsState extends State<VendorConfirmedBookings> with SingleTickerProviderStateMixin{
//
//
//   List ConfirmedBookingsList = [];
//   List CancelledBookingsList = [];
//   @override
//   void initState() {
//     // TODO: implement initState
//     super.initState();
//     fetchMyConfirmedBookingList();
//   }
//
//   fetchMyConfirmedBookingList() async {
//     await FirebaseDatabase.instance.reference().child("drivers").child(currentfirebaseUser.uid).child("MyBookings").onValue.listen((event) {
//       if (event.snapshot.value != null)
//         {
//           ConfirmedBookingsList = [];
//           CancelledBookingsList = [];
//           Map<dynamic, dynamic> values = event.snapshot.value;
//           values.forEach((key, value) {
//             BookingDetails booking = BookingDetails();
//             booking.Src = value['Src'];
//             booking.Dest = value['Dest'];
//             booking.Pick = value['PickUpPoint'];
//             booking.Drop = value['DropPoint'];
//             booking.PickUpTime = value['PickUpTime'];
//             booking.PickUpDate = value['TravelDate'];
//             booking.Passengers = value['Passengers'];
//             booking.Infants = value['Infants'];
//             booking.RequestedBy = value['RequestedBy'];
//             booking.Status = value['Status'];
//             if (booking.Status == "Confirmed")
//             ConfirmedBookingsList.add(booking);
//             else if (booking.Status == "Cancelled")
//               CancelledBookingsList.add(booking);
//           });
//         }
//       setState(() {
//
//       });
//     });
//   }
//
//
//   @override
//   void dispose() {
//     super.dispose();
//   }
//
//   final List<Tab> myTabs = <Tab>[
//     new Tab(text: 'LEFT'),
//     new Tab(text: 'Middle'),
//     new Tab(text: 'RIGHT'),
//   ];
//
//   TextStyle style1 = GoogleFonts.montserrat(
//     textStyle: TextStyle(
//       fontWeight: FontWeight.w500,
//     )
//   );
//
//   TabController _tabController;
//
//   @override
//   Widget build(BuildContext context) {
//
//
//     return DefaultTabController(
//       length: 3,
//       child: Scaffold(
//         backgroundColor: Colors.white,
//         drawer: VendorDrawer(),
//         appBar: AppBar(
//           backgroundColor: Colors.blueGrey[900],
//           brightness: Brightness.dark,
//           title: Text('My Bookings',
//             textScaleFactor: 0.9,
//             style: TextStyle(
//                 fontWeight: FontWeight.w500,
//                 fontFamily: 'Montserrat'
//             ),
//           ),
//           centerTitle: true,
//           bottom:
//           TabBar(controller: _tabController, isScrollable: false , indicatorColor: Colors.white, indicatorWeight: 5, tabs: [
//             Tab(
//               child: Text(
//                 'Upcoming',
//                 textScaleFactor: 1,
//                 style: GoogleFonts.montserrat(
//                   textStyle: TextStyle(
//                     fontWeight: FontWeight.w400,
//                   ),
//                 ),
//               ),
//             ),
//             Tab(
//               child: Text(
//                 'Cancelled',
//                 textScaleFactor: 1,
//                 style: GoogleFonts.montserrat(
//                   textStyle:TextStyle(
//                     fontWeight: FontWeight.w400,
//                   ),
//                 ),
//               ),
//             ),
//             Tab(
//               child: Text(
//                 'Local Trip',
//                 textScaleFactor: 1,
//                 style: GoogleFonts.montserrat(
//                   textStyle:TextStyle(
//                     fontWeight: FontWeight.w400,
//                   ),
//                 ),
//               ),
//             ),
//           ]),
//         ),
//         body: TabBarView(
//           controller: _tabController,
//           //physics: NeverScrollableScrollPhysics(),
//           children: [
//             SingleChildScrollView(
//               child: Column(
//                 children: [
//                   Padding(
//                     padding: const EdgeInsets.all(10),
//                     child: Card(
//                         elevation: 2,
//                     color: Colors.blueGrey[900],
//                     child: Padding(
//                       padding: const EdgeInsets.all(10),
//                       child: Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         Text("Date",
//                           textScaleFactor: 0.9,
//                           style: GoogleFonts.montserrat(
//                               textStyle: TextStyle(
//                                 color: Colors.white,
//                                 fontWeight: FontWeight.w500,
//                               ),),
//                         ),
//                         Text("Time",
//                           textScaleFactor: 0.9,
//                           style: GoogleFonts.montserrat(
//                             textStyle: TextStyle(
//                               color: Colors.white,
//                               fontWeight: FontWeight.w500,
//                             ),),
//                         ),
//                         Text("From",
//                           textScaleFactor: 0.9,
//                           style: GoogleFonts.montserrat(
//                             textStyle: TextStyle(
//                               color: Colors.white,
//                               fontWeight: FontWeight.w500,
//                             ),),
//                         ),
//                         Text("To",
//                           textScaleFactor: 0.9,
//                           style: GoogleFonts.montserrat(
//                             textStyle: TextStyle(
//                               color: Colors.white,
//                               fontWeight: FontWeight.w500,
//                             ),),
//                         ),
//                       ],
//           ),
//                     ),
//                     ),
//                   ),
//                   Container(
//                     height: MediaQuery.of(context).size.height - 100,
//                     child: ListView.builder(
//                       itemCount: ConfirmedBookingsList.length,
//                       itemBuilder: (BuildContext context, int index){
//                         return Padding(
//                           padding: const EdgeInsets.only(left: 10, right: 10),
//                           child: Card(
//                             elevation: 2,
//                             color: Colors.blueGrey[200],
//                             child: Padding(
//                               padding: const EdgeInsets.all(10),
//                               child: Row(
//                                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                                 children: [
//                                   Text(ConfirmedBookingsList[index].PickUpDate,
//                                       textScaleFactor: 0.7,
//                                       style: style1,
//                                   ),
//                                   Text(ConfirmedBookingsList[index].PickUpTime,
//                                     textScaleFactor: 0.7,
//                                     style: style1,
//                                   ),
//                                   Text(ConfirmedBookingsList[index].Src,
//                                     textScaleFactor: 0.7,
//                                     style: style1,
//                                   ),
//                                   Text(ConfirmedBookingsList[index].Dest,
//                                     textScaleFactor: 0.7,
//                                     style: style1,
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           ),
//                         );
//                       },
//
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             SingleChildScrollView(
//               child: Column(
//                 children: [
//                   Padding(
//                     padding: const EdgeInsets.all(10),
//                     child: Card(
//                       elevation: 2,
//                       color: Colors.blueGrey[900],
//                       child: Padding(
//                         padding: const EdgeInsets.all(10),
//                         child: Row(
//                           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                           children: [
//                             Text("Date",
//                               textScaleFactor: 0.9,
//                               style: GoogleFonts.montserrat(
//                                 textStyle: TextStyle(
//                                   color: Colors.white,
//                                   fontWeight: FontWeight.w500,
//                                 ),),
//                             ),
//                             Text("Time",
//                               textScaleFactor: 0.9,
//                               style: GoogleFonts.montserrat(
//                                 textStyle: TextStyle(
//                                   color: Colors.white,
//                                   fontWeight: FontWeight.w500,
//                                 ),),
//                             ),
//                             Text("From",
//                               textScaleFactor: 0.9,
//                               style: GoogleFonts.montserrat(
//                                 textStyle: TextStyle(
//                                   color: Colors.white,
//                                   fontWeight: FontWeight.w500,
//                                 ),),
//                             ),
//                             Text("To",
//                               textScaleFactor: 0.9,
//                               style: GoogleFonts.montserrat(
//                                 textStyle: TextStyle(
//                                   color: Colors.white,
//                                   fontWeight: FontWeight.w500,
//                                 ),),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                   ),
//                   Container(
//                     height: MediaQuery.of(context).size.height - 100,
//                     child: ListView.builder(
//                       itemCount: CancelledBookingsList.length,
//                       itemBuilder: (BuildContext context, int index){
//                         return Padding(
//                           padding: const EdgeInsets.only(left: 10, right: 10),
//                           child: Card(
//                             elevation: 2,
//                             color: Colors.blueGrey[200],
//                             child: Padding(
//                               padding: const EdgeInsets.all(10),
//                               child: Row(
//                                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                                 children: [
//                                   Text(CancelledBookingsList[index].PickUpDate,
//                                     textScaleFactor: 0.9,
//                                     style: style1,
//                                   ),
//                                   Text(CancelledBookingsList[index].PickUpTime,
//                                     textScaleFactor: 0.9,
//                                     style: style1,
//                                   ),
//                                   Text(CancelledBookingsList[index].Src,
//                                     textScaleFactor: 0.9,
//                                     style: style1,
//                                   ),
//                                   Text(CancelledBookingsList[index].Dest,
//                                     textScaleFactor: 0.9,
//                                     style: style1,
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           ),
//                         );
//                       },
//
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             Center(
//               child: Container(
//                 child: Text("Coming Soon...",
//                   textScaleFactor: 1.2,
//                   style: GoogleFonts.montserrat(
//                       textStyle: TextStyle(
//                         color: Colors.grey[800],
//                         fontWeight: FontWeight.w500,
//                       )
//                   ),
//                 ),
//               ),
//             ),
//             // MainScreen(),
//           ],
//         ),
//       ),
//     );
//
//   }
//
// }
//
//
//
//
