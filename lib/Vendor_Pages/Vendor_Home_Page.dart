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
// extension Precision on double {
//   double toPrecision(int fractionDigits) {
//     var mod = pow(10, fractionDigits.toDouble()).toDouble();
//     return ((this * mod).round().toDouble() / mod);
//   }
// }
//
//
// class VendorHomePageMain extends StatefulWidget {
//
//   static const String idScreen = "VendorHomePage";
//
//   @override
//   _VendorHomePageMainState createState() => _VendorHomePageMainState();
// }
//
// class _VendorHomePageMainState extends State<VendorHomePageMain> with SingleTickerProviderStateMixin{
//
//   final DateFormat formatter = DateFormat('E, d MMM yyyy');
//
//   DateTime currentTime = DateTime.now();
//
//   String qrCodeResult = "";
//   var visible = null;
//
//   var textHolder = "I'm NOT Available.";
//
//   bool switchControl = false;
//   String fullName = "";
//   String carNo;
//   String carColor;
//   String carType;
//   String carNumber;
//   String carModel;
//   String carYear;
//
//
//   Future<void> _launched;
//   String _CaptGurungPhone = '+918942977696';
//   String _ArupPhone = '+919932728911';
//   String _CustomerSupportPhone = '+917478493874';
//
//
//   bool ratingVisible = false;
//   List ratingList = [];
//   double avgRating = 0.00;
//
//
//   List wizzBlackBidList = [];
//
//   StreamSubscription permissionStatusStreamSubscription;
//
//   Future<void> _makePhoneCall(String url) async {
//     if (await canLaunch(url)) {
//       await launch(url);
//     } else {
//       throw 'Could not launch $url';
//     }
//   }
//
//   fetchReviews() async {
//     var url = Uri.parse('https://www.wizzride.com/app/api/getSrcDestPickDrop.php');
//     // Store all data with Param Name.
//     var data = {
//       'page': 'getdrivercomments',
//       'driverNo': driverPhone,
//     };
//
//     // Starting Web API Call.
//
//     var response = await http.post(url, body: json.encode(data));
//
//     //Getting Server response into variable.
//     var message = jsonDecode(response.body);
//     print('Final :: ${message}');
//     ratingList = message;
//     int index = 0;
//     ratingList.forEach((element) {
//       index++;
//       double avg = (double.parse(element["staffRating"]) + double.parse(element["punctuality"]) + double.parse(element["cleanRating"]) + double.parse(element["condition"]))/4;
//       avgRating = ((avgRating * (index - 1)) + avg) / index ;
//
//     });
//     setState(() {
//       ratingVisible = true;
//     });
//
//   }
//
//   fetchDriverProfilePic(String phone) async {
//
//     var url = Uri.parse('https://www.wizzride.com/app/api/getSrcDestPickDrop.php');
//     // Store all data with Param Name.
//     var data = {'page': 'fetchdriverpic', 'driverNo': phone.trim()};
//
//     // Starting Web API Call.
//     var response = await http.post(url, body: json.encode(data));
//     print('CHECK USER ID PRESENT RESPONSE : ${response.body}');
//     // Getting Server response into variable.
//     var message = jsonDecode(response.body);
//
//     print("message:: $message");
//
//     if (message != null) driverProfilePic = message;
//     setState(() {
//     });
//
//     fetchReviews();
//
//   }
//
//
//   fetchBookingDetails() async {
//     await FirebaseDatabase.instance.reference().child("WizzBlackBidding").onValue.listen((event) {
//       if (event.snapshot.value != null)
//         {
//           wizzBlackBidList = [];
//           Map<dynamic, dynamic> values = event.snapshot.value;
//           values.forEach((key, value) {
//             print("iiiii::: ${value['Source']}");
//             print("iiiii::: ${key}");
//             BiddingRequestDetails bid = BiddingRequestDetails();
//             bid.requestedBy = key;
//             bid.source = value['Source'];
//             bid.pickUpPoint = value['PickUpPoint'];
//             bid.destination = value['Destination'];
//             bid.dropPoint = value['DropPoint'];
//             bid.travelDate = value['TravelDate'];
//             bid.pickUpTime = value['PickUpTime'];
//             bid.adultPassengers = value['Passengers'];
//             bid.infantPassengers = value['Infants'];
//             if (value['Bids'] != null)
//               {
//                 bool bidderFound = false;
//                 Map<dynamic, dynamic> values1 = value['Bids'];
//                 values1.forEach((key, value) {
//                   //change this
//                   print("hhhhh::: ${bidder.bidderPhone}");
//                   if (key == bidder.bidderPhone)
//                   {
//                     bidderFound = true;
//                     bid.wagonRBid = value["bidderWagonRRate"];
//                     bid.innovaBid = value["bidderInnovaRate"];
//                     bid.lockingRequest = value["locked"];
//                   }
//                 });
//             if (bidderFound == false)
//             {
//               print("SETTING TO ZERO REQUESTED BY:: ${bid.requestedBy}");
//               print("SETTING TO ZERO BIDDER :: ${bidder.bidderPhone}");
//               print("SETTING TO ZERO KEY:: ${key}");
//               bid.wagonRBid = "0.00";
//               bid.innovaBid = "0.00";
//               bid.lockingRequest = "NA";
//             }
//               }
//             else {
//               bid.wagonRBid = "0.00";
//               bid.innovaBid = "0.00";
//               bid.lockingRequest = "NA";
//             }
//
//             // bid.wagonRBid = 0;
//             // bid.innovaBid = 0;
//             wizzBlackBidList.add(bid);
//             setState(() {
//             });
//           });
//
//         }
//     });
//   }
//
//
//   Future<String> checkLocationAccess() async {
//     var stat = await Permission.locationAlways.status;
//     if (stat.isGranted) {
//       print("Location Access:: Full Access from before");
//       startGeoFire();
//     }
//     else
//     {
//       Map<Permission, PermissionStatus> statuses = await [
//     Permission.location,
//     Permission.camera,
//     ].request();
//       if (statuses[Permission.location] == PermissionStatus.permanentlyDenied)
//         {
//           print("Location Access:: DENIED");
//           showDialog(
//               context: context,
//               builder: (BuildContext context) => CupertinoAlertDialog(
//                 title: Text('Allow Location Permission'),
//                 content: Text(
//                   'This app needs location access. Please allow Location Permissions.',
//                   textScaleFactor: 0.9,
//                   style: GoogleFonts.montserrat(
//                     textStyle: TextStyle(
//                       color: Colors.grey[800],
//                       fontWeight: FontWeight.w400,
//                     ),
//                   ),
//                 ),
//                 actions: <Widget>[
//                   CupertinoDialogAction(
//                       child: Text('Allow'),
//                       onPressed: () {
//                         Navigator.pop(context);
//                         openAppSettings();
//                       }
//                   ),
//                   CupertinoDialogAction(
//                       child: Text('Settings'),
//                       onPressed: () {
//                         Navigator.pop(context);
//                         openAppSettings();
//                       }
//                   ),
//                 ],
//               ));
//         }
//       else if (statuses[Permission.location] == PermissionStatus.granted)
//         {
//           print("Location Access:: PART Access");
//           PermissionStatus state = await Permission.locationAlways.request();
//           if (state == PermissionStatus.granted) {
//             print("Location Access:: Converted to Full Access");
//             startGeoFire();
//           }
//           else {
//         PermissionStatus state = await Permission.locationAlways.request();
//         if (state == PermissionStatus.granted) {
//           print("Location Access:: Converted to Full Access");
//           startGeoFire();
//         }
//       }
//           print("Location Access::22 $state");
//         }
//       else if (statuses[Permission.location] == PermissionStatus.denied)
//         {
//           print("Location Access:: DENIED");
//           statuses = await [
//             Permission.location,
//             Permission.camera,
//           ].request();
//         }
//       else {
//         statuses = await [
//           Permission.location,
//           Permission.camera,
//         ].request();
//       }
//     }
//     print("fffffff::: $stat");
//   }
//
//
//   String latitude = 'waiting...';
//   String longitude = 'waiting...';
//   String altitude = 'waiting...';
//   String accuracy = 'waiting...';
//   String bearing = 'waiting...';
//   String speed = 'waiting...';
//   String time = 'waiting...';
//
//   var wagonRRate;
//   var innovaRate;
//
//
//   List biddingQuotes = [];
//
//   Future<void> _startLocator() async {
//     print("hhhhhhhhhhhh::::: 0");
//     await BackgroundLocation.setAndroidNotification(
//       title: 'Background service is running',
//       message: 'Background location in progress',
//       icon: '@mipmap/icon_image',
//     );
//     print("hhhhhhhhhhhh::::: 1");
//     await BackgroundLocation.setAndroidConfiguration(100);
//     print("hhhhhhhhhhhh::::: 2");
//     await BackgroundLocation.startLocationService(
//         distanceFilter: 20);
//     print("hhhhhhhhhhhh::::: 3");
//     await BackgroundLocation.getLocationUpdates((location) {
//       setState(() {
//         latitude = location.latitude.toString();
//         longitude = location.longitude.toString();
//         accuracy = location.accuracy.toString();
//         altitude = location.altitude.toString();
//         bearing = location.bearing.toString();
//         speed = location.speed.toString();
//         time = DateTime.fromMillisecondsSinceEpoch(
//             location.time!.toInt())
//             .toString();
//       });
//       print('''\n
//                         Latitude:  $latitude
//                         Longitude: $longitude
//                         Altitude: $altitude
//                         Accuracy: $accuracy
//                         Bearing:  $bearing
//                         Speed: $speed
//                         Time: $time
//                       ''');
//     });
//   }
//
//   startGeoFire() async {
//         if (homeTabPageStreamSubscription != null) {
//           homeTabPageStreamSubscription.cancel();
//         }
//         print("LOCATION UPDATED ::  ${currentfirebaseUser.uid},, $CarNo");
//
//         Geofire.initialize("sharedAvailableDrivers");
//         homeTabPageStreamSubscription =
//             Geolocator.getPositionStream().listen((Position position) async {
//               _startLocator();
//               currentPosition = position;
//               print("The GEO LOCATOR is working but dont know about the GEO FIRE ::: ${position.latitude} ${position.longitude}");
//               await Geofire.setLocation(
//                   currentfirebaseUser.uid, currentPosition.latitude,
//                   currentPosition.longitude);
//             });
//
//         setState(() {
//           switchControl = true;
//           textHolder = "I'm Ready for new bookings.";
//         });
//         print("I'm Ready for new bookings.");
//   }
//
//
//
//
//   @override
//   void initState() {
//     // TODO: implement initState
//     super.initState();
//     fetchVendorPhoneNo();
//
//     PushNotificationService pushNotificationService = PushNotificationService();
//     pushNotificationService.initialize(context);
//     pushNotificationService.getToken();
//
//     _tabController = new TabController(vsync: this, length: myTabs.length);
//     print("check this :::::: $_tabController");
//
//   }
//
//   BidderDetails bidder = BidderDetails();
//
//   fetchVendorPhoneNo() {
//     FirebaseDatabase.instance
//         .ref()
//         .child("drivers")
//         .child(currentfirebaseUser!.uid)
//         .once()
//         .then((DatabaseEvent event) {
//       final snapshot = event.snapshot;
//       if (snapshot.value != null) {
//         final data = snapshot.value as Map<dynamic, dynamic>;
//         bidder.bidderName = data['name'];
//         bidder.bidderPhone = data['phone'];
//         print("bidder.bidderPhone ::: ${bidder.bidderPhone}");
//         fetchBookingDetails();
//       }
//     });
//   }
//
//
//   final List<Tab> myTabs = <Tab>[
//     new Tab(text: 'LEFT'),
//     new Tab(text: 'Middle'),
//     new Tab(text: 'RIGHT'),
//   ];
//
//   TabController _tabController;
//
//   @override
//   void dispose() {
//     _tabController.dispose();
//     super.dispose();
//   }
//
//
//   @override
//   Widget build(BuildContext context) {
//     wizzBlackBidList.forEach((element) {
//       print("ooooo:::::: ${element.source} ${element.destination}");
//       print("ooooo:::::: ${element.wagonRBid} ${element.innovaBid}");
//     });
//
//     return DefaultTabController(
//       length: 3,
//       child: WillPopScope(
//         onWillPop: () {
//           //Beta Changes
//           // Navigator.push(context, MaterialPageRoute(builder: (context) => HomePageMain()));
//           MoveToBackground.moveTaskToBack();
//           return null;
//         },
//         child: Scaffold(
//           backgroundColor: Colors.white,
//           drawer: VendorDrawer(),
//           appBar: AppBar(
//             backgroundColor: Colors.blueGrey[900],
//             brightness: Brightness.dark,
//             title: Text('Wizzride Vendor',
//             textScaleFactor: 0.9,
//               style: TextStyle(
//                 fontWeight: FontWeight.w500,
//                 fontFamily: 'Montserrat'
//               ),
//             ),
//             centerTitle: true,
//             bottom:
//             TabBar(controller: _tabController, isScrollable: false , indicatorColor: Colors.white, indicatorWeight: 5, tabs: [
//               Tab(
//                 child: Text(
//                   'Pick / Drop',
//                   textScaleFactor: 1,
//                   style: GoogleFonts.montserrat(
//                     textStyle: TextStyle(
//                       fontWeight: FontWeight.w400,
//                     ),
//                   ),
//                 ),
//               ),
//               Tab(
//                 child: Text(
//                   'Tour Package',
//                   textScaleFactor: 1,
//                   style: GoogleFonts.montserrat(
//                     textStyle:TextStyle(
//                       fontWeight: FontWeight.w400,
//                     ),
//                   ),
//                 ),
//               ),
//               Tab(
//                 child: Text(
//                   'Local Trip',
//                   textScaleFactor: 1,
//                   style: GoogleFonts.montserrat(
//                     textStyle:TextStyle(
//                       fontWeight: FontWeight.w400,
//                     ),
//                   ),
//                 ),
//               ),
//             ]),
//           ),
//           body: TabBarView(
//             controller: _tabController,
//             //physics: NeverScrollableScrollPhysics(),
//             children: [
//               Container(
//                 child: SingleChildScrollView(
//                   child: Column(
//                     children: [
//                       TextButton(onPressed: (){
//                         wizzBlackBidList.forEach((element) {
//                           print("wizzBlackBidList element : ${element.wagonRBid}");
//                         });
//                       }, child: Text("sss")),
//                       Container(
//                         height: MediaQuery.of(context).size.height,
//                         child: Padding(
//                           padding: const EdgeInsets.only(
//                               top: 20.0, left: 8, right: 8, bottom: 60),
//                           child: ListView.builder(
//                               physics: BouncingScrollPhysics(),
//                               itemCount: wizzBlackBidList.length,
//                               itemBuilder: (BuildContext context, int index) {
//                                 print("checking :: ${wizzBlackBidList[index].wagonRBid}");
//                             return TextButton(
//                               //padding: EdgeInsets.zero,
//                               onPressed: () async {
//                                 var resp =  await showDialog(
//                                   barrierColor: Colors.black.withOpacity(0.8),
//                                   context: context,
//                                   builder: (_) => BiddingDialogBox(bid: wizzBlackBidList[index]),
//                                 );
//                                 if (resp != null)
//                                   {
//                                     String wagonRRate = resp.split("@")[0];
//                                     String innovaRate = resp.split("@")[1];
//
//
//
//                                     if (wagonRRate.trim().length == 0)
//                                       {
//                                         wagonRRate = "0.00";
//                                       }
//                                     if (innovaRate.trim().length == 0)
//                                     {
//                                       innovaRate = "0.00";
//                                     }
//
//                                     wizzBlackBidList[index].wagonRBid = wagonRRate;
//                                     wizzBlackBidList[index].innovaBid = innovaRate;
//                                     print("inserting in index:: $index::: ${wizzBlackBidList[index].wagonRBid}");
//                                     print("inserting in index:: $index::: ${wizzBlackBidList[index].innovaBid}");
//
//                                     // await fetchBookingDetails();
//                                     setState(() {
//                                     });
//
//
//                                   }
//                               },
//                               child: Card(
//                                 elevation: 5,
//                                 shape: RoundedRectangleBorder(
//                                   borderRadius: BorderRadius.circular(10),
//                                 ),
//                                 child: Padding(
//                                   padding: const EdgeInsets.all(10),
//                                   child: Column(
//                                     children: [
//                                       Row(
//                                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                                         children: [
//                                           Padding(
//                                             padding: const EdgeInsets.symmetric(vertical : 10, horizontal: 10),
//                                             child: Column(
//                                               children: [
//                                                 Text(wizzBlackBidList[index].source.split(",")[0],
//                                                     textScaleFactor: 0.8,
//                                                     style: GoogleFonts.montserrat(
//                                                       fontWeight: FontWeight.w500,
//                                                     ),
//                                                 ),
//                                                 SizedBox(height: 5),
//                                                 Text("(${wizzBlackBidList[index].pickUpPoint})",
//                                                   textScaleFactor: 0.7,
//                                                   style: GoogleFonts.montserrat(
//                                                     fontWeight: FontWeight.w400,
//                                                   ),
//                                                 ),
//                                               ],
//                                             ),
//                                           ),
//                                           Row(
//                                             mainAxisAlignment: MainAxisAlignment.center,
//                                             children: [
//                                               CircleAvatar(backgroundColor: Colors.grey[500], radius: 3,),
//                                               Stack(
//                                                 alignment: Alignment.center,
//                                                 children: [
//                                                   Container( height: 1, width: 80, color: Colors.grey[500]),
//                                                   Transform.rotate(
//                                                     angle: 90 * pi / 180,
//                                                     child: Image.asset(
//                                                       'images/car2.png',
//                                                       width: 40,
//                                                       fit: BoxFit.contain,
//                                                     ),
//                                                   ),
//                                                 ],
//                                               ),
//                                               CircleAvatar(backgroundColor: Colors.grey[400], radius: 3,),
//                                             ],
//                                           ),
//                                           Padding(
//                                             padding: const EdgeInsets.symmetric(vertical : 10, horizontal: 10),
//                                             child: Column(
//                                               children: [
//                                                 Text(wizzBlackBidList[index].destination.split(",")[0],
//                                                   textScaleFactor: 0.8,
//                                                   style: GoogleFonts.montserrat(
//                                                     fontWeight: FontWeight.w500,
//                                                   ),
//                                                 ),
//                                                 SizedBox(height: 5),
//                                                 Text("(${wizzBlackBidList[index].dropPoint})",
//                                                   textScaleFactor: 0.7,
//                                                   style: GoogleFonts.montserrat(
//                                                     fontWeight: FontWeight.w400,
//                                                   ),
//                                                 ),
//                                               ],
//                                             ),
//                                           ),
//                                         ],
//                                       ),
//                                       Row(
//                                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                                         children: [
//                                           Padding(
//                                             padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
//                                             child: Row(
//                                               children: [
//                                                 Text("${wizzBlackBidList[index].travelDate}",
//                                                   textScaleFactor: 0.9,
//                                                   style: GoogleFonts.montserrat(
//                                                     //color: Colors.white,
//                                                     fontWeight: FontWeight.w400,
//                                                   ),
//                                                 ),
//                                                 SizedBox(width: 5),
//                                                 Container(
//                                                   decoration: BoxDecoration(
//                                                     color: Colors.teal,
//                                                     borderRadius: BorderRadius.circular(2),
//                                                   ),
//                                                   child: Padding(
//                                                     padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
//                                                     child: Text("${wizzBlackBidList[index].pickUpTime}",
//                                                       textScaleFactor: 0.9,
//                                                       style: GoogleFonts.montserrat(
//                                                         color: Colors.white,
//                                                         fontWeight: FontWeight.w400,
//                                                       ),
//                                                     ),
//                                                   ),
//                                                 ),
//
//                                               ],
//                                             ),
//                                           ),
//                                           Padding(
//                                             padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
//                                             child: (wizzBlackBidList[index].infantPassengers > 0)
//                                                 ? Text("${wizzBlackBidList[index].adultPassengers} + ${wizzBlackBidList[index].infantPassengers} Adults ",
//                                               textScaleFactor: 0.9,
//                                               style: GoogleFonts.montserrat(
//                                                 //color: Colors.white,
//                                                 fontWeight: FontWeight.w400,
//                                               ),
//                                             )
//                                             :Text("${wizzBlackBidList[index].adultPassengers} Adults ",
//                                               textScaleFactor: 0.9,
//                                               style: GoogleFonts.montserrat(
//                                                 //color: Colors.white,
//                                                 fontWeight: FontWeight.w400,
//                                               ),
//                                             ),
//                                           ),
//                                         ],
//                                       ),
//                                       (double.parse(wizzBlackBidList[index].wagonRBid) > 0.00  || double.parse(wizzBlackBidList[index].innovaBid) > 0.00 )
//                                       ?
//                                         Container(
//                                         decoration: BoxDecoration(
//                                           color: Colors.grey[800],
//                                           borderRadius: BorderRadius.circular(10),
//                                         ),
//                                         child: Padding(
//                                           padding: const EdgeInsets.all(30),
//                                           child: Column(
//                                             children: [
//                                               Text("You have placed your bid for this. ${wizzBlackBidList[index].lockingRequest}",
//                                                 textScaleFactor: 1.2,
//                                                 style: GoogleFonts.montserrat(
//                                                   textStyle: TextStyle(
//                                                     color: Colors.white,
//                                                     fontWeight: FontWeight.w500,
//                                                   ),
//                                                 ),
//                                               ),
//                                               SizedBox(height: 20,),
//                                               Row(
//                                                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                                                 children: [
//                                                   Text("WagonR\n\n\u20B9 ${wizzBlackBidList[index].wagonRBid}",
//                                                     style: GoogleFonts.montserrat(
//                                                       textStyle: TextStyle(
//                                                         color: Colors.white,
//                                                         fontWeight: FontWeight.w500,
//                                                       ),
//                                                     ),
//                                                   ),
//                                                   Text("Innova\n\n\u20B9 ${wizzBlackBidList[index].innovaBid}",
//                                                     style: GoogleFonts.montserrat(
//                                                       textStyle: TextStyle(
//                                                         color: Colors.white,
//                                                         fontWeight: FontWeight.w500,
//                                                       ),
//                                                     ),
//                                                   ),
//                                                 ],
//                                               ),
//                                             ],
//                                           ),
//                                         ),
//                                       )
//                                           : Container(),
//                                     ],
//                                   ),
//                                 ),
//                               ),
//                             );
//                           }),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//               Center(
//                 child: Container(
//                   child: Text("Coming Soon...",
//                     textScaleFactor: 1.2,
//                     style: GoogleFonts.montserrat(
//                         textStyle: TextStyle(
//                           color: Colors.grey[800],
//                           fontWeight: FontWeight.w500,
//                         )
//                     ),
//                   ),
//                 ),
//               ),
//               Center(
//                 child: Container(
//                   child: Text("Coming Soon...",
//                     textScaleFactor: 1.2,
//                     style: GoogleFonts.montserrat(
//                         textStyle: TextStyle(
//                           color: Colors.grey[800],
//                           fontWeight: FontWeight.w500,
//                         )
//                     ),
//                   ),
//                 ),
//               ),
//               // MainScreen(),
//             ],
//           ),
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
