// import 'dart:async';
// import 'dart:typed_data';
// import 'dart:ui' as ui;
// import 'package:flutter/services.dart';
// import 'package:flutter_animarker/flutter_map_marker_animation.dart';
// import 'package:flutter_mapbox_navigation/flutter_mapbox_navigation.dart';
// import 'package:font_awesome_flutter/font_awesome_flutter.dart';
// import 'package:slider_button/slider_button.dart';
// import 'package:url_launcher/url_launcher.dart';
// import 'package:wizzridedriverapp/AllScreens/navigateDriverToRider.dart';
// import 'package:wizzridedriverapp/AllScreens/ratingScreen.dart';
// import 'package:wizzridedriverapp/AllScreens/registerationScreen.dart';
// import 'package:wizzridedriverapp/AllWidgets/CollectFareDialog.dart';
// import 'package:wizzridedriverapp/AllWidgets/progressDialog.dart';
// import 'package:wizzridedriverapp/Assistants/assistantMethods.dart';
// import 'package:wizzridedriverapp/Assistants/mapKitAssistant.dart';
// import 'package:wizzridedriverapp/Models/rideDetails.dart';
// import 'package:wizzridedriverapp/configMaps.dart';
// import 'package:wizzridedriverapp/main.dart';
// import 'package:firebase_database/firebase_database.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_polyline_points/flutter_polyline_points.dart';
// import 'package:geolocator/geolocator.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';
//
//
// class NewRideScreen extends StatefulWidget
// {
//   final RideDetails rideDetails;
//   NewRideScreen({required this.rideDetails});
//
//   static final CameraPosition _kGooglePlex = CameraPosition(
//     target: LatLng(37.42796133580664, -122.085749655962),
//     zoom: 14.4746,
//   );
//
//   @override
//   _NewRideScreenState createState() => _NewRideScreenState();
// }
//
//
//
// class _NewRideScreenState extends State<NewRideScreen> with WidgetsBindingObserver
// {
//   AppLifecycleState? _notification;
//
//   Completer<GoogleMapController> _controllerGoogleMap = Completer();
//   GoogleMapController? newRideGoogleMapController;
//   Set<Marker> markersSet = Set<Marker>();
//   Set<Circle> circleSet = Set<Circle>();
//   Set<Polyline> polyLineSet = Set<Polyline>();
//   List<LatLng> polylineCorOrdinates = [];
//   double mapPaddingFromBottom = 0;
//   var geoLocator = Geolocator();
//   //var locationOptions = LocationOptions(accuracy: LocationAccuracy.bestForNavigation);
//   BitmapDescriptor? animatingMarkerIconBike, animatingMarkerIconHatchback, animatingMarkerIconSedan, animatingMarkerIconSUV, animatingMarkerIconMUV;
//   BitmapDescriptor? fromIcon, toIcon;
//   Uint8List? markerIcon, markerIcon1, nearbyIconBike;
//   Position? myPostion;
//   String status = "accepted";
//   String durationRide="";
//   String boxTitle="";
//   bool isRequestingDirection = false;
//   String btnTitle = "Show Directions";
//   Color btnColor = Colors.black87;
//   Timer? timer;
//   int durationCounter = 0;
//
//   bool sendNotifcation200 = true;
//   bool sendNotifcation500 = true;
//   bool sendNotifcation200dest = true;
//   bool sendNotifcation500dest = true;
//
//   String _platformVersion = 'Unknown';
//   String _instruction = "";
//
//
//   MapBoxNavigation? _directions;
//   MapBoxOptions? _options;
//
//   bool _isMultipleStop = false;
//   double? _distanceRemaining, _durationRemaining;
//   MapBoxNavigationViewController? _controller;
//   bool _routeBuilt = false;
//   bool _isNavigating = false;
//
//   Future<void>? _launched;
//   //String _phone = '+917478493874';
//
//
//   // FARE RATE CHART //SET DB to fetch these rates from DB
//   double? bikeRate ;
//   double? hatchbackRate ;
//   double? sedanRate ;
//   double? suvRate ;
//   double? muvRate ;
//   double? seasonPercentage ; // in percentage.. for e.g. 10 for 10% increase and -10 for 10% discount.
//   double? bikeMinRate;
//   double? hatchbackMinRate;
//   double? muvMinRate;
//   double? sedanMinRate;
//   double? suvMinRate;
//
//
//   String btnText = "Slide to Start Trip";
//
//   Future<void> _makePhoneCall(String url) async {
//     if (await canLaunch(url)) {
//       await launch(url);
//     } else {
//       throw 'Could not launch $url';
//     }
//   }
//
//
//   String? riderToken;
//
//   LatLngBounds? latLngBounds;
//   Widget? x;
//
//
//   fetchRatesFromDB() async {
//
//     await FirebaseDatabase.instance.ref().child("Ride Rates").once().then((DatabaseEvent event) {
//       if (event.snapshot.value != null)
//       {
//         // print(";;;; ${event.snapshot.value["bikeRate"]}");
//         // bikeRate = double.parse(event.snapshot.value["bikeRate"].toString());
//         // hatchbackRate = double.parse(event.snapshot.value["hatchbackRate"].toString());
//         // muvRate = double.parse(event.snapshot.value["muvRate"].toString());
//         // sedanRate = double.parse(event.snapshot.value["sedanRate"].toString());
//         // suvRate = double.parse(event.snapshot.value["suvRate"].toString());
//         // seasonPercentage = double.parse(event.snapshot.value["suvRate"].toString());
//       }
//     });
//
//     await FirebaseDatabase.instance.ref().child("Minimum Fare").once().then((DatabaseEvent event) {
//       if (event.snapshot.value != null)
//       {
//         // print(";;; ${event.snapshot.value}");
//         // bikeMinRate = double.parse(event.snapshot.value["bike"].toString());
//         // hatchbackMinRate = double.parse(event.snapshot.value["hatchback"].toString());
//         // muvMinRate = double.parse(event.snapshot.value["muv"].toString());
//         // sedanMinRate = double.parse(event.snapshot.value["sedan"].toString());
//         // suvMinRate = double.parse(event.snapshot.value["suv"].toString());
//       }
//     });
//
//     setState(() {
//       print(";;; $bikeRate $bikeMinRate");
//     });
//   }
//
//   @override
//   void didChangeAppLifecycleState(AppLifecycleState state) {
//     if (state == AppLifecycleState.resumed) {
//       //displayToastMessage("Foreground", context);
//       setState(() {
//         _notification = state;
//         newRideGoogleMapController!.setMapStyle("[]");
//       });
//     }
//
//     // SystemChannels.lifecycle.setMessageHandler((msg){
//     //   debugPrint('SystemChannels> $msg');
//     //   if(msg == AppLifecycleState.resumed.toString())
//     //     setState((){
//     //       _notification = state;
//     //       newRideGoogleMapController.setMapStyle("[]");
//     //     });
//     //   return null;
//     // });
//     setState(() {
//
//     });
//   }
//
//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addObserver(this);
//
//     acceptRideRequest();
//     x = SliderButton(
//       height: 57,
//       buttonSize: 55,
//       action: () async {
//         print("status ::: end trip");
//         status = "tripCompleted";
//         endTheTrip();
//         return null;
//       },
//       label: Text(
//         "Slide to End Trip",
//         style: TextStyle(
//             color: Colors.red, fontWeight: FontWeight.w500, fontSize: 17),
//       ),
//       icon: Icon(Icons.local_taxi,
//         size: 30,
//         color: Colors.white,
//       ),
//
//       boxShadow: BoxShadow(
//         color: Colors.black,
//         blurRadius: 1,
//       ),
//       buttonColor: Colors.red,
//
//     );
//
//     fetchRatesFromDB();
//   }
//
//   @override
//   void dispose() {
//     // TODO: implement dispose
//     WidgetsBinding.instance.removeObserver(this);
//     super.dispose();
//     if (rideStreamSubscription != null)
//       rideStreamSubscription!.cancel();
//   }
//
//   Future<Uint8List> getBytesFromAsset(String path, int width) async {
//     ByteData data = await rootBundle.load(path);
//     ui.Codec codec =
//     await ui.instantiateImageCodec(data.buffer.asUint8List(), targetWidth: width);
//     ui.FrameInfo fi = await codec.getNextFrame();
//     return (await fi.image.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();
//   }
//
//   void createIconMarker () async
//   {
//     markerIcon = await getBytesFromAsset('images/myLocation1.png',80);
//     markerIcon1 = await getBytesFromAsset('images/destination.png', 80);
//
//     if(fromIcon == null)
//     {
//       ImageConfiguration imageConfiguration = createLocalImageConfiguration(context, size: Size(5, 5));
//       BitmapDescriptor.fromAssetImage(imageConfiguration, "images/myLocation1.png")
//           .then((value)
//       {
//         fromIcon = value;
//       });
//     }
//
//     if(toIcon == null)
//     {
//       ImageConfiguration imageConfiguration = createLocalImageConfiguration(context, size: Size(5, 5));
//       BitmapDescriptor.fromAssetImage(imageConfiguration, "images/destination.png")
//           .then((value)
//       {
//         toIcon = value;
//       });
//     }
//
//
//     if(animatingMarkerIconBike == null)
//     {
//       ImageConfiguration imageConfiguration = createLocalImageConfiguration(context, size: Size(5, 5));
//       BitmapDescriptor.fromAssetImage(imageConfiguration, "images/bikeIcon2.png")
//           .then((value)
//       {
//         animatingMarkerIconBike = value;
//       });
//     }
//     if(animatingMarkerIconHatchback == null)
//     {
//       ImageConfiguration imageConfiguration = createLocalImageConfiguration(context, size: Size(5, 5));
//       BitmapDescriptor.fromAssetImage(imageConfiguration, "images/car2.png")
//           .then((value)
//       {
//         animatingMarkerIconHatchback = value;
//       });
//     }
//     if(animatingMarkerIconSedan == null)
//     {
//       ImageConfiguration imageConfiguration = createLocalImageConfiguration(context, size: Size(5, 5));
//       BitmapDescriptor.fromAssetImage(imageConfiguration, "images/car2.png")
//           .then((value)
//       {
//         animatingMarkerIconSedan = value;
//       });
//     }
//     if(animatingMarkerIconSUV == null)
//     {
//       ImageConfiguration imageConfiguration = createLocalImageConfiguration(context, size: Size(5, 5));
//       BitmapDescriptor.fromAssetImage(imageConfiguration, "images/car2.png")
//           .then((value)
//       {
//         animatingMarkerIconSUV = value;
//       });
//     }
//     if(animatingMarkerIconMUV == null)
//     {
//       ImageConfiguration imageConfiguration = createLocalImageConfiguration(context, size: Size(5, 5));
//       BitmapDescriptor.fromAssetImage(imageConfiguration, "images/car2.png")
//           .then((value)
//       {
//         animatingMarkerIconMUV = value;
//       });
//     }
//
//   }
//
//   void getRideLiveLocationUpdates()
//   {
//     LatLng oldPos = LatLng(0, 0);
//     String carType = "";
//
//
//     rideStreamSubscription = Geolocator.getPositionStream().listen((Position position) {
//       currentPosition = position;
//       myPostion = position;
//       LatLng mPostion = LatLng(position.latitude, position.longitude);
//
//       // var rot = MapKitAssistant.getMarkerRotation(oldPos.latitude, oldPos.longitude, myPostion.latitude, myPostion.latitude);
//
//       driversRef.child(driversInformation!.id).child("car_details").child("type").once().then((DatabaseEvent event) {
//         if (event.snapshot.value != null) {
//           carType = event.snapshot.value.toString();
//         }
//       });
//       Marker animatingMarker = Marker(
//         markerId: MarkerId("animating"),
//         position: mPostion,
//         icon: (carType == "bike")
//               ? animatingMarkerIconBike!
//               : (carType == "hatchback")
//                 ? animatingMarkerIconHatchback!
//                 : (carType == "sedan")
//                   ? animatingMarkerIconSedan!
//                   : (carType == "suv")
//                     ? animatingMarkerIconSUV!
//                     : (carType == "muv")
//                       ? animatingMarkerIconMUV!
//                       : animatingMarkerIconBike!, //TBD Lehsang.. Needs to be changed as per the carType
//         rotation: position.heading,
//         infoWindow: InfoWindow(title: "Current Location"),
//       );
//
//       setState(() {
//         CameraPosition cameraPosition = new CameraPosition(target: mPostion, zoom: 17);
//         newRideGoogleMapController!.animateCamera(CameraUpdate.newCameraPosition(cameraPosition));
//
//         markersSet.removeWhere((marker)=> marker.markerId.value == "animating");
//         markersSet.add(animatingMarker);
//       });
//       oldPos = mPostion;
//       updateRideDetails();
//
//       String rideRequestId = widget.rideDetails.ride_request_id;
//       Map locMap =
//       {
//         "latitude": currentPosition!.latitude.toString(),
//         "longitude": currentPosition!.longitude.toString(),
//       };
//
//       newRequestsRef.child(rideRequestId).child("driver_location").set(locMap);
//     });
//
//     rideRequestRef.onValue.listen((event) {
//       if (event.snapshot.value == "cancelled" || event.snapshot.value == "searching" )
//         {
//           if (rideStreamSubscription != null ) rideStreamSubscription!.cancel();
//           rideStreamSubscription = null;
//           rideRequestRef.remove();
//         }
//
//     });
//   }
//
//   @override
//   Widget build(BuildContext context)
//   {
//     createIconMarker();
//
//     return Scaffold(
//       body: Stack(
//         children: [
//           Animarker(
//             curve: Curves.ease,
//             mapId: _controllerGoogleMap.future.then<int>((value) => value.mapId), //Grab Google Map Id
//             duration: Duration(milliseconds: 200),
//             child: GoogleMap(
//               padding: EdgeInsets.only(bottom: mapPaddingFromBottom),
//               mapType: MapType.normal,
//               myLocationButtonEnabled: true,
//               initialCameraPosition: NewRideScreen._kGooglePlex,
//               //myLocationEnabled: true,
//               markers: markersSet,
//               circles: circleSet,
//               polylines: polyLineSet,
//               onMapCreated: (GoogleMapController controller) async
//               {
//
//                 _controllerGoogleMap.complete(controller);
//                 newRideGoogleMapController = await _controllerGoogleMap.future;
//
//
//                 setState(() {
//                   mapPaddingFromBottom = 265.0;
//                 });
//
//                 var currentLatLng = LatLng(currentPosition!.latitude, currentPosition!.longitude);
//                 var pickUpLatLng = widget.rideDetails.pickup;
//
//                 await getPlaceDirection(currentLatLng, pickUpLatLng);
//
//                 getRideLiveLocationUpdates();
//               },
//             ),
//           ),
//
//           Positioned(
//             left: 0.0,
//             right: 0.0,
//             bottom: 0.0,
//             child: Container(
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.only(topLeft: Radius.circular(16.0), topRight: Radius.circular(16.0)),
//                 boxShadow:
//                 [
//                   BoxShadow(
//                     color: Colors.black38,
//                     blurRadius: 16.0,
//                     spreadRadius: 0.5,
//                     offset: Offset(0.7, 0.7),
//                   ),
//                 ],
//               ),
//               height: 270.0,
//               child: Padding(
//                 padding: EdgeInsets.symmetric(horizontal: 24.0, vertical: 18.0),
//                 child: Column(
//                   children: [
//
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         Text(
//                            boxTitle,
//                           style: TextStyle(
//                               fontSize: 14.0, fontWeight: FontWeight.w700, fontFamily: "Montserrat", color: Colors.black87
//                           ),
//                         ),
//                         Text(
//                           durationRide,
//                           style: TextStyle(fontSize: 14.0, fontWeight: FontWeight.w700, fontFamily: "Montserrat", color: Colors.deepPurple),
//                         ),
//                       ],
//                     ),
//
//                     SizedBox(height: 10.0,),
//
//                     Divider(thickness: 1, color: Colors.grey,),
//
//                     SizedBox(height: 10.0,),
//
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         Row(
//                           children: [
//                             Icon(Icons.person),
//                             SizedBox(width: 18,),
//                             Text(widget.rideDetails.rider_name,
//                               overflow: TextOverflow.ellipsis,
//                               style: TextStyle(fontWeight: FontWeight.w700, fontFamily: "Montserrat", fontSize: 20.0),),
//                           ],
//                         ),
//                         GestureDetector(
//                           onTap: () async
//                           {
//                             //call the rider
//                             setState(() {
//                               _launched = _makePhoneCall('tel:${widget.rideDetails.rider_phone}');
//                             });
//                           },
//                           child: Container(
//                             decoration: BoxDecoration(
//                               color: Colors.green,
//                               borderRadius: BorderRadius.circular(20),
//                             ),
//
//                             child: Padding(
//                               padding: const EdgeInsets.symmetric(vertical: 5.0, horizontal: 20),
//                               child: Row(
//                                 children: [
//                                   Icon(
//                                     Icons.call,
//                                     color: Colors.white,
//                                     size: 18.0,
//                                   ),
//                                   SizedBox(width: 5,),
//                                   Text(
//                                     "Call",
//                                     style: TextStyle(
//                                       color: Colors.white,
//                                       fontSize: 14,
//                                       fontWeight: FontWeight.w500,
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           ),
//                         )
//
//                       ],
//                     ),
//
//                     SizedBox(height: 20.0,),
//
//                     Row(
//                       children: [
//                         Image.asset("images/myLocation1.png", height: 20.0, width: 20.0,),
//                         SizedBox(width: 18.0,),
//                         Expanded(
//                           child: Container(
//                             child: Text(
//                               widget.rideDetails.pickup_address,
//                               style: TextStyle(fontSize: 14.0,
//                               fontWeight: FontWeight.w500),
//                               overflow: TextOverflow.ellipsis,
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//
//                     SizedBox(height: 16.0,),
//
//                     Row(
//                       children: [
//                         Image.asset("images/destination.png", height: 20.0, width: 20.0,),
//                         SizedBox(width: 18.0,),
//                         Expanded(
//                           child: Container(
//                             child: Text(
//                               widget.rideDetails.dropoff_address,
//                               style: TextStyle(fontSize: 14.0, fontWeight: FontWeight.w500),
//                               overflow: TextOverflow.ellipsis,
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//
//                     SizedBox(height: 20.0,),
//                     (btnTitle == "Start Trip" || btnTitle == "End Trip")
//                         ? Stack(
//                       alignment: Alignment.center,
//                           children: [
//                             SliderButton(
//                               height: 57,
//                               buttonSize: 55,
//                               action: () async {
//                                 status = "tripCompleted";
//                                 endTheTrip();
//                                 return null;
//                               },
//                               label: Text(
//                                 //btnText,
//                                 "Slide to End Trip",
//                                 style: TextStyle(
//                                   //color: btnColor,
//                                     color: Colors.red,
//                                     fontWeight: FontWeight.w500, fontSize: 17),
//                               ),
//                               icon: Icon(Icons.local_taxi,
//                                 size: 30,
//                                 color: Colors.white,
//                               ),
//
//                               boxShadow: BoxShadow(
//                                 color: Colors.black,
//                                 blurRadius: 1,
//                               ),
//                               buttonColor: Colors.red,
//
//                             ),
//                             SliderButton(
//                               height: 57,
//                               buttonSize: 55,
//                               action: ()  async {
//                                 status = "onride";
//                                 print("status ::: start trip");
//                                 String rideRequestId = widget.rideDetails.ride_request_id;
//                                 newRequestsRef.child(rideRequestId).child("status").set(status);
//                                 showTurnByTurnNavigation(widget.rideDetails.dropoff);
//                                 setState(() {
//                                   btnTitle = "End Trip";
//                                   btnColor = Colors.redAccent;
//                                   print("as per planning ::::: $btnTitle ");
//                                 });
//                                 showDialog(
//                                   context: context,
//                                   barrierDismissible: false,
//                                   builder: (BuildContext context)=> ProgressDialog(message: "Please wait...",),
//                                 );
//
//                                 await getPlaceDirection(widget.rideDetails.pickup, widget.rideDetails.dropoff);
//
//                                 Navigator.pop(context);
//
//                                 initTimer();
//
//                                 sendNotificationToRider(riderToken!, context, "You have been picked up. Have a pleasant journey.", "You are on your way.", rideRequestId);
//
//
//                               },
//                               label: Text(
//                                 //btnText,
//                                 "Slide to Start Trip",
//                                 style: TextStyle(
//                                   //color: btnColor,
//                                     color: Colors.green,
//                                     fontWeight: FontWeight.w500, fontSize: 17),
//                               ),
//                               icon: Icon(Icons.local_taxi,
//                                 size: 30,
//                                 color: Colors.white,
//                               ),
//
//                               boxShadow: BoxShadow(
//                                 color: Colors.black,
//                                 blurRadius: 1,
//                               ),
//                               buttonColor: Colors.green,
//
//                             ),
//                           ],
//
//                         )
//                     : ElevatedButton(
//                       // shape: new RoundedRectangleBorder(
//                       //   borderRadius: new BorderRadius.circular(10.0),
//                       // ),
//                       onPressed: () async
//                       {
//                         if(status == "accepted")
//                         {
//                           status = "arriving";
//                           String rideRequestId = widget.rideDetails.ride_request_id;
//                           newRequestsRef.child(rideRequestId).child("status").set(status);
//
//
//                           showTurnByTurnNavigation(widget.rideDetails.pickup);
//
//
//
//
//                           //Navigator.push(context, MaterialPageRoute(builder: (context) => NavigateDriverToRider()));
//                           setState(() {
//                             print("CHECK THIS ::: THIS SHOULD BE EXECUTED AFTER THE TURN BY TURN NAVIGATION");
//                             btnTitle = "Start Trip";
//                             btnColor = Colors.green;
//                           });
//
//                           showDialog(
//                             context: context,
//                             barrierDismissible: false,
//                             builder: (BuildContext context)=> ProgressDialog(message: "Please wait...",),
//                           );
//
//                           await getPlaceDirection(widget.rideDetails.pickup, widget.rideDetails.dropoff);
//
//                           Navigator.pop(context);
//
//
//                         }
//                         else if(status == "arrived" || status == "arriving")
//                         {
//
//                           print("status ::: arrived");
//                           status = "onride";
//                           String rideRequestId = widget.rideDetails.ride_request_id;
//                           newRequestsRef.child(rideRequestId).child("status").set(status);
//                           showTurnByTurnNavigation(widget.rideDetails.dropoff);
//
//                           setState(() {
//                             btnTitle = "End Trip";
//                             btnColor = Colors.redAccent;
//                           });
//
//                           showDialog(
//                             context: context,
//                             barrierDismissible: false,
//                             builder: (BuildContext context)=> ProgressDialog(message: "Please wait...",),
//                           );
//
//                           await getPlaceDirection(widget.rideDetails.pickup, widget.rideDetails.dropoff);
//
//                           Navigator.pop(context);
//
//                           initTimer();
//
//                           sendNotificationToRider(riderToken!, context, "You have been picked up. Have a pleasant journey.", "You are on your way.", rideRequestId);
//                         }
//                         else if(status == "onride")
//                         {
//                           status = "tripCompleted";
//                           endTheTrip();
//                         }
//                       },
//                       //color: btnColor,
//                       child: Padding(
//                         padding: EdgeInsets.symmetric(vertical: 10.0, horizontal: 17),
//                         child: Row(
//                           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                           children: [
//                             Text(btnTitle, style: TextStyle(fontSize: 20.0, fontWeight: FontWeight.bold, color: Colors.white),),
//                             SizedBox(width: 10,),
//                             Icon(Icons.directions, color: Colors.white, size: 30.0,),
//                           ],
//                         ),
//                       ),
//                     ),
//
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Future<void> getPlaceDirection(LatLng pickUpLatLng, LatLng dropOffLatLng) async
//   {
//     showDialog(
//         context: context,
//         builder: (BuildContext context) => ProgressDialog(message: "Please wait...",)
//     );
//
//     var details = await AssistantMethods.obtainPlaceDirectionDetails(pickUpLatLng, dropOffLatLng);
//
//     Navigator.pop(context);
//
//     print("This is Encoded Points ::");
//     print(details.encodedPoints);
//
//     PolylinePoints polylinePoints = PolylinePoints(apiKey: '');
//     List<PointLatLng> decodedPolyLinePointsResult = PolylinePoints.decodePolyline(details.encodedPoints);
//
//     polylineCorOrdinates.clear();
//
//     if(decodedPolyLinePointsResult.isNotEmpty)
//     {
//       decodedPolyLinePointsResult.forEach((PointLatLng pointLatLng) {
//         polylineCorOrdinates.add(LatLng(pointLatLng.latitude, pointLatLng.longitude));
//       });
//     }
//
//     polyLineSet.clear();
//
//     setState(() {
//       Polyline polyline = Polyline(
//         color: Colors.black,
//         polylineId: PolylineId("PolylineID"),
//         jointType: JointType.round,
//         points: polylineCorOrdinates,
//         width: 5,
//         startCap: Cap.roundCap,
//         endCap: Cap.roundCap,
//         geodesic: true,
//       );
//
//       polyLineSet.add(polyline);
//     });
//
//
//     if(pickUpLatLng.latitude > dropOffLatLng.latitude  &&  pickUpLatLng.longitude > dropOffLatLng.longitude)
//     {
//       latLngBounds = LatLngBounds(southwest: dropOffLatLng, northeast: pickUpLatLng);
//     }
//     else if(pickUpLatLng.longitude > dropOffLatLng.longitude)
//     {
//       latLngBounds = LatLngBounds(southwest: LatLng(pickUpLatLng.latitude, dropOffLatLng.longitude), northeast: LatLng(dropOffLatLng.latitude, pickUpLatLng.longitude));
//     }
//     else if(pickUpLatLng.latitude > dropOffLatLng.latitude)
//     {
//       latLngBounds = LatLngBounds(southwest: LatLng(dropOffLatLng.latitude, pickUpLatLng.longitude), northeast: LatLng(pickUpLatLng.latitude, dropOffLatLng.longitude));
//     }
//     else
//     {
//       latLngBounds = LatLngBounds(southwest: pickUpLatLng, northeast: dropOffLatLng);
//     }
//
//     newRideGoogleMapController!.animateCamera(CameraUpdate.newLatLngBounds(latLngBounds!, 70));
//
//     Marker pickUpLocMarker = Marker(
//       icon: fromIcon!,
//       position: pickUpLatLng,
//       markerId: MarkerId("pickUpId"),
//     );
//
//     Marker dropOffLocMarker = Marker(
//       icon: BitmapDescriptor.fromBytes(markerIcon1!),
//       position: dropOffLatLng,
//       markerId: MarkerId("dropOffId"),
//     );
//
//
//     setState(() {
//       markersSet.add(pickUpLocMarker);
//       markersSet.add(dropOffLocMarker);
//     });
//
//     Circle pickUpLocCircle = Circle(
//       fillColor: Colors.blueAccent,
//       center: pickUpLatLng,
//       radius: 12,
//       strokeWidth: 4,
//       strokeColor: Colors.blueAccent,
//       circleId: CircleId("pickUpId"),
//     );
//
//     Circle dropOffLocCircle = Circle(
//       fillColor: Colors.deepPurple,
//       center: dropOffLatLng,
//       radius: 12,
//       strokeWidth: 4,
//       strokeColor: Colors.deepPurple,
//       circleId: CircleId("dropOffId"),
//     );
//
//     setState(() {
//       circleSet.add(pickUpLocCircle);
//       circleSet.add(dropOffLocCircle);
//     });
//   }
//
//   void acceptRideRequest()
//   {
//     String rideRequestId = widget.rideDetails.ride_request_id;
//     print("asdasd :: $rideRequestId");
//     newRequestsRef.child(rideRequestId).child("status").set("accepted");
//     newRequestsRef.child(rideRequestId).child("driver_name").set(driversInformation!.name);
//     newRequestsRef.child(rideRequestId).child("driver_phone").set(driversInformation!.phone);
//     newRequestsRef.child(rideRequestId).child("driver_id").set(driversInformation!.id);
//     newRequestsRef.child(rideRequestId).child("car_details").set('${driversInformation!.car_number} - ${driversInformation!.car_model} - ${driversInformation!.car_color}');
//
//     Map locMap =
//     {
//       "latitude": currentPosition!.latitude.toString(),
//       "longitude": currentPosition!.longitude.toString(),
//     };
//     newRequestsRef.child(rideRequestId).child("driver_location").set(locMap);
//
//     //driversRef.child(currentfirebaseUser.uid).child("history").child(rideRequestId).set(true);
//
//     newRequestsRef.child(rideRequestId).child("rider_token").once().then((DatabaseEvent event){
//       if(event.snapshot.value != null)
//       {
//         riderToken = event.snapshot.value.toString();
//         print("cccccc::: NOT NULL :: $riderToken");
//         sendNotificationToRider(riderToken!, context, "Driver Name : ${driversInformation!.name}\nModel : ${driversInformation!.car_model}", "Request accepted. Your ride is on the way.", rideRequestId);
//       }
//       else
//       {
//         displayToastMessage("Rider Token does not exist.", context);
//
//       }
//     });
//   }
//
//   void updateRideDetails() async
//   {
//
//     if(isRequestingDirection == false)
//     {
//       isRequestingDirection = true;
//
//       if(myPostion == null)
//       {
//         return;
//       }
//
//       var posLatLng = LatLng(myPostion!.latitude, myPostion!.longitude);
//       LatLng destinationLatLng;
//
//       if(status == "accepted" || status == "arriving")
//       {
//         destinationLatLng = widget.rideDetails.pickup;
//         var directionDetails = await AssistantMethods.obtainPlaceDirectionDetails(posLatLng, destinationLatLng);
//         if(directionDetails != null)
//         {
//           setState(()  {
//             boxTitle = "Time to Pick up : ";
//             durationRide = directionDetails.durationText;
//             String rideRequestId = widget.rideDetails.ride_request_id;
//             print("CHECKING DISTANCE::: ${directionDetails.distanceValue}");
//             print("CHECKING DISTANCE::: $posLatLng, $destinationLatLng ");
//
//             if (directionDetails.distanceValue <= 200 && sendNotifcation200 == true)
//               {
//                 sendNotificationToRider(riderToken!, context, "Driver Name : ${driversInformation!.name}\nModel : ${driversInformation!.car_model}", "Your ride has arrived. Kindly contact the driver.", rideRequestId);
//                 sendNotifcation200 = false;
//                 status = "arrived";
//                 btnTitle = "Start Trip";
//                 btnColor = Colors.green;
//                 newRequestsRef.child(rideRequestId).child("status").set(status);
//                 displayToastMessage("You have reached for pick up.", context);
//                 print("CHECKKK ::: ${widget.rideDetails.pickup_address} ${widget.rideDetails.dropoff_address}");
//                 setState(() {
//
//                 });
//               }
//               else if (directionDetails.distanceValue <= 500 && sendNotifcation500 == true)
//               {
//                 sendNotificationToRider(riderToken!, context, "Driver Name : ${driversInformation!.name}\nModel : ${driversInformation!.car_model}", "Your ride is about to reach for your pick up.", rideRequestId);
//                 sendNotifcation500 = false;
//                 displayToastMessage("You are 500 away from your pick up.", context);
//               }
//
//           });
//         }
//       }
//       else
//       {
//         boxTitle = "Time to Destination : ";
//         destinationLatLng = widget.rideDetails.dropoff;
//         var directionDetails = await AssistantMethods.obtainPlaceDirectionDetails(posLatLng, destinationLatLng);
//         if(directionDetails != null)
//         {
//           setState(() {
//             durationRide = directionDetails.durationText;
//             String rideRequestId = widget.rideDetails.ride_request_id;
//             if (directionDetails.distanceValue <= 200 && sendNotifcation200dest == true)
//             {
//               // sendNotificationToRider(riderToken, context, "Driver Name : ${driversInformation.name}\nModel : ${driversInformation.car_model}", "You have reached your destination. Within 200m.", rideRequestId);
//                sendNotifcation200dest = false;
//               // status = "arrived";
//               // btnTitle = "Start Trip";
//               // btnColor = Colors.green;
//               // newRequestsRef.child(rideRequestId).child("status").set(status);
//               displayToastMessage("You have reached the destination.", context);
//             }
//             else if (directionDetails.distanceValue <= 500 && sendNotifcation500dest == true)
//             {
//               sendNotificationToRider(riderToken!, context, "Kindly check your belongings before you get off.", "You are about to reach your destination.", rideRequestId);
//               sendNotifcation500dest = false;
//               displayToastMessage("You are about to reach the destination.", context);
//             }
//
//           });
//         }
//
//       }
//
//
//
//       isRequestingDirection = false;
//     }
//   }
//
//   void initTimer()
//   {
//     const interval = Duration(seconds: 1);
//     timer = Timer.periodic(interval, (timer) {
//       durationCounter = durationCounter + 1;
//     });
//   }
//
//   endTheTrip() async
//   {
//     timer!.cancel();
//     currentOnGoingRideAccepted = null;
//     driversRef.child(currentfirebaseUser!.uid).child("history").child(widget.rideDetails.ride_request_id).set("completed");
//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (BuildContext context)=> ProgressDialog(message: "Please wait...",),
//     );
//
//     var currentLatLng = LatLng(myPostion!.latitude, myPostion!.longitude);
//
//     var directionalDetails = await AssistantMethods.obtainPlaceDirectionDetails(widget.rideDetails.pickup, currentLatLng);
//
//     Navigator.pop(context);
//     double fareAmount = 0.00;
//     if (rideType == "bike") {
//       //fareAmount = AssistantMethods.calculateFares( seasonPercentage, bikeRate, directionalDetails);
//       fareAmount = double.parse(AssistantMethods.calculateFare( seasonPercentage!, bikeRate!, bikeMinRate!, directionalDetails).toStringAsFixed(2));
//     }
//     else if (rideType == "hatchback") {
//        fareAmount = double.parse(AssistantMethods.calculateFare( seasonPercentage!, hatchbackRate!, hatchbackMinRate!, directionalDetails).toStringAsFixed(2));
//     }
//     else if (rideType == "sedan") {
//        fareAmount = double.parse(AssistantMethods.calculateFare( seasonPercentage!, sedanRate!, sedanMinRate!, directionalDetails).toStringAsFixed(2));
//     }
//     else if (rideType == "suv") {
//        fareAmount = double.parse(AssistantMethods.calculateFare( seasonPercentage!, suvRate!, suvMinRate!, directionalDetails).toStringAsFixed(2));
//     }
//     else if (rideType == "muv") {
//        fareAmount = double.parse(AssistantMethods.calculateFare( seasonPercentage!, muvRate!, muvMinRate!, directionalDetails).toStringAsFixed(2));
//     }
//
//
//     String rideRequestId = widget.rideDetails.ride_request_id;
//     sendNotificationToRider(riderToken!, context, "We wish you a great day ahead.", "You have reached your destination.", rideRequestId);
//     status = "tripCompleted";
//     // btnTitle = "Start Trip";
//     // btnColor = Colors.green;
//     newRequestsRef.child(rideRequestId).child("status").set(status);
//     newRequestsRef.child(rideRequestId).child("fares").set(fareAmount.toString());
//     //newRequestsRef.child(rideRequestId).child("status").set("ended");
//     rideStreamSubscription!.cancel();
//     sendNotifcation200 = true;
//     sendNotifcation500 = true;
//     sendNotifcation200dest = true;
//     sendNotifcation500dest = true;
//
//     var res = await showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (BuildContext context)=> CollectFareDialog(paymentMethod: widget.rideDetails.payment_method, fareAmount: fareAmount,),
//     );
//
//     String passengerId="";
//     String passengerName="";
//     String passengerPic="";
//     if(res == "close")
//     {
//       if(widget.rideDetails.rider_phone != null)
//       {
//         passengerId = widget.rideDetails.rider_phone.toString();
//         passengerName = widget.rideDetails.rider_name.toString();
//         passengerPic = widget.rideDetails.rider_profilepic.toString();
//       }
//
//       Navigator.of(context).push(MaterialPageRoute(builder: (context) => RatingScreen(passengerId: passengerId, passengerName:  passengerName, passengerPic: passengerPic)));
//
//     }
//
//     saveEarnings(fareAmount);
//   }
//
//   void saveEarnings(double fareAmount)
//   {
//     driversRef.child(currentfirebaseUser!.uid).child("earnings").once().then((DatabaseEvent event) {
//       if(event.snapshot.value != null)
//       {
//         double oldEarnings = double.parse(event.snapshot.value.toString());
//         double totalEarnings = fareAmount + oldEarnings;
//
//         driversRef.child(currentfirebaseUser!.uid).child("earnings").set(totalEarnings.toStringAsFixed(2));
//       }
//       else
//       {
//         double totalEarnings = fareAmount;
//         driversRef.child(currentfirebaseUser!.uid).child("earnings").set(totalEarnings.toStringAsFixed(2));
//       }
//     });
//   }
//
//   showTurnByTurnNavigation(LatLng destinationInMap)
//   async {
//     if (!mounted) return;
//
//     _directions = MapBoxNavigation();
//     _options = MapBoxOptions(
//       //initialLatitude: 36.1175275,
//       //initialLongitude: -115.1839524,
//         isOptimized: true,
//         zoom: 20.0,
//         tilt: 0.0,
//         bearing: 0.0,
//         enableRefresh: false,
//         alternatives: true,
//         voiceInstructionsEnabled: true,
//         bannerInstructionsEnabled: true,
//         allowsUTurnAtWayPoints: true,
//         mode: MapBoxNavigationMode.drivingWithTraffic,
//         units: VoiceUnits.imperial,
//         simulateRoute: false,
//         animateBuildRoute: true,
//         longPressDestinationEnabled: true,
//         language: "en");
//
//     String? platformVersion;
//     // Platform messages may fail, so we use a try/catch PlatformException.
//     try {
//       platformVersion = await _directions!.getPlatformVersion();
//     } on PlatformException {
//       platformVersion = 'Failed to get platform version.';
//     }
//
//     setState(() {
//       _platformVersion = platformVersion!;
//     });
//
//     final _origin = WayPoint(
//         name: "Way Point 1",
//         //latitude: 26.733099,
//         //longitude: 88.417617);
//         latitude: myPostion!.latitude,
//         longitude: myPostion!.longitude);
//     final _stop1 = WayPoint(
//         name: "Way Point 2",
//         // latitude: 26.684241,
//         // longitude: 88.323447);
//         latitude: destinationInMap.latitude,
//         longitude: destinationInMap.longitude);
//     final _stop2 = WayPoint(
//         name: "Way Point 3",
//         latitude: 38.91040213277608,
//         longitude: -77.03848242759705);
//     final _stop3 = WayPoint(
//         name: "Way Point 4",
//         latitude: 38.909650771013034,
//         longitude: -77.03850388526917);
//     final _stop4 = WayPoint(
//         name: "Way Point 5",
//         latitude: 38.90894949285854,
//         longitude: -77.03651905059814);
//
//
//     var wayPoints = <WayPoint>[];
//     wayPoints.add(_origin);
//     wayPoints.add(_stop1);
//
//     await _directions!.startNavigation(
//         wayPoints: wayPoints,
//         //options: _options);
//         options: MapBoxOptions(
//             mode:
//             MapBoxNavigationMode.drivingWithTraffic,
//             simulateRoute: false,
//             language: "en",
//             units: VoiceUnits.metric)
//     );
//     print("NAVIGATION ENDED ::: yo");
//     return;
//   }
//
//   Future<void> _onEmbeddedRouteEvent(e) async {
//     _distanceRemaining = await _directions!.getDistanceRemaining();
//     _durationRemaining = await _directions!.getDurationRemaining();
//
//     switch (e.eventType) {
//       case MapBoxEvent.progress_change:
//         var progressEvent = e.data as RouteProgressEvent;
//         if (progressEvent.currentStepInstruction != null)
//           _instruction = progressEvent.currentStepInstruction!;
//         break;
//       case MapBoxEvent.route_building:
//       case MapBoxEvent.route_built:
//         setState(() {
//           _routeBuilt = true;
//         });
//         break;
//       case MapBoxEvent.route_build_failed:
//         setState(() {
//           _routeBuilt = false;
//         });
//         break;
//       case MapBoxEvent.navigation_running:
//         setState(() {
//           _isNavigating = true;
//         });
//         break;
//       case MapBoxEvent.on_arrival:
//         if (!_isMultipleStop) {
//           // status = "arrived";
//           // String rideRequestId = widget.rideDetails.ride_request_id;
//           // newRequestsRef.child(rideRequestId).child("status").set(status);
//           // sendNotificationToRider(riderToken, context, "Driver Name : ${driversInformation.name}\nModel : ${driversInformation.car_model}", "Your ride has arrived at your location.", rideRequestId);
//           //print("NAVIGATION ENDED :::11 $rideRequestId");
//           await Future.delayed(Duration(seconds: 3));
//           await _directions!.finishNavigation();
//           print("CONTROL DOESNT COME HERE. STOPS AT FINISH NAVIGATION ::: ");
//
//         } else {}
//         break;
//       case MapBoxEvent.navigation_finished:
//         setState(() {
//           _routeBuilt = false;
//           _isNavigating = false;
//         });
//         print("HALLELU");
//         return;
//         break;
//       case MapBoxEvent.navigation_cancelled:
//         setState(() {
//           _routeBuilt = false;
//           _isNavigating = false;
//         });
//         break;
//       default:
//         break;
//     }
//     setState(() {});
//   }
//
//   static sendNotificationToRider(String token, context, String message, String title, String ride_request_id) async
//   {
//
//     print(" cccccc::: $token, $message, $title, $ride_request_id");
//     Map<String, String> headerMap =
//     {
//       'Content-Type': 'application/json',
//       'Authorization': serverToken,
//     };
//
//     Map notificationMap =
//     {
//       'body': message,
//       'title': title
//     };
//
//     Map dataMap =
//     {
//       'click_action': 'FLUTTER_NOTIFICATION_CLICK',
//       'id': '1',
//       'status': 'done',
//       'ride_request_id': ride_request_id,
//     };
//
//     Map sendNotificationMap =
//     {
//       "notification": notificationMap,
//       "data": dataMap,
//       "priority": "high",
//       "to": token,
//     };
//
//     var res = await http.post(Uri.parse("https://fcm.googleapis.com/fcm/send"),
//       headers: headerMap,
//       body: jsonEncode(sendNotificationMap),
//     );
//     print(" cccccc 1::: $res");
//   }
//
// }
