// import 'dart:async';
// //import 'package:location/location.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_animarker/widgets/animarker.dart';
// import 'package:location/location.dart';
// import 'package:provider/provider.dart';
// import 'package:shimmer/shimmer.dart';
// import 'package:wizzridedriverapp/AllScreens/newRideScreen.dart';
// import 'package:wizzridedriverapp/AllScreens/registerationScreen.dart';
// import 'package:wizzridedriverapp/AllWidgets/progressDialog.dart';
// import 'package:wizzridedriverapp/Assistants/assistantMethods.dart';
// import 'package:wizzridedriverapp/DataHandler/appData.dart';
// import 'package:wizzridedriverapp/Models/drivers.dart';
// import 'package:wizzridedriverapp/Notifications/pushNotificationService.dart';
// import 'package:wizzridedriverapp/configMaps.dart';
// import 'package:wizzridedriverapp/main.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:firebase_database/firebase_database.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_geofire/flutter_geofire.dart';
// import 'package:geolocator/geolocator.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart';
//
// import 'package:flutter/services.dart' show rootBundle;
//
//
//
//
// class HomeTabPage extends StatefulWidget with WidgetsBindingObserver
// {
//   static final CameraPosition _kGooglePlex = CameraPosition(
//     target: LatLng(37.42796133580664, -122.085749655962),
//     zoom: 12,
//   );
//
//   @override
//   _HomeTabPageState createState() => _HomeTabPageState();
// }
//
// class _HomeTabPageState extends State<HomeTabPage> with WidgetsBindingObserver{
//   AppLifecycleState _notification;
//
//   String _mapStyle;
//
//
//   Completer<GoogleMapController> _controllerGoogleMap = Completer();
//   GoogleMapController newGoogleMapController;
//
//
//   var geoLocator = Geolocator();
//
//   //Location location = new Location();
//   //LocationData currentLocationData;
//
//   String driverStatusText = "Offline Now - Go Online ";
//
//   bool isloading = false;
//
//   Color driverStatusColor = Colors.black;
//
//   bool isDriverAvailable = false;
//
//   Set<Marker> markersSet = {};
//   Set<Circle> circlesSet = {};
//
//
//   DatabaseReference usersRef = FirebaseDatabase.instance.reference().child(
//       "users");
//   DatabaseReference driversRef = FirebaseDatabase.instance.reference().child(
//       "drivers");
//   DatabaseReference newRequestsRef = FirebaseDatabase.instance.reference()
//       .child("Ride Requests");
//   DatabaseReference rideRequestRef = FirebaseDatabase.instance.reference()
//       .child("drivers").child(currentfirebaseUser.uid)
//       .child("newRide");
//
//   @override
//   void didChangeAppLifecycleState(AppLifecycleState state) {
//
//     if (state == AppLifecycleState.resumed) {
//       //displayToastMessage("foreground", context);
//       setState(() {
//         _notification = state;
//         newGoogleMapController.setMapStyle("[]");
//       });
//     }
//
//     switch(state){
//       case AppLifecycleState.resumed:
//         print("app in resumed");
//         break;
//       case AppLifecycleState.inactive:
//         print("app in inactive");
//         break;
//       case AppLifecycleState.paused:
//         print("app in paused");
//         break;
//       case AppLifecycleState.detached:
//         print("app in detached");
//         break;
//     }
//
//     // SystemChannels.lifecycle.setMessageHandler((msg){
//     //   debugPrint('SystemChannels> $msg');
//     //   if(msg == AppLifecycleState.resumed.toString())
//     //     setState((){
//     //       _notification = state;
//     //       newGoogleMapController.setMapStyle("[]");
//     //     });
//     //   return null;
//     // });
//     setState(() {
//
//     });
//   }
//
//
//
//   @override
//   void initState() {
//     super.initState();
//     //locatePosition();
//     WidgetsBinding.instance.addObserver(this);
//     rootBundle.loadString('images/map_style.txt').then((string) {
//       _mapStyle = string;
//     });
//
//     // rideRequestRef.once().then((value) {
//     //   if (value.value == "accepted")
//     //     {
//     //       newRequestsRef.once().then((snapshot) {
//     //         Map<dynamic, dynamic> values = snapshot.value;
//     //         values.forEach((key, value) {
//     //           print("/// ::: $key");
//     //           if(value["driver_id"] == currentfirebaseUser.uid)
//     //           {
//     //             print("/// :: ${value["pickup_address"]}");
//     //             currentOnGoingRideAccepted.pickup_address = value["pickup_address"].toString();
//     //             currentOnGoingRideAccepted.dropoff_address = value["dropoff_address"];
//     //             currentOnGoingRideAccepted.pickup = LatLng(double.parse(value["pickup"]["latitude"]), double.parse(value["pickup"]["longitude"]));
//     //             currentOnGoingRideAccepted.dropoff = LatLng(double.parse(value["dropoff"]["latitude"]), double.parse(value["dropoff"]["longitude"]));
//     //             currentOnGoingRideAccepted.ride_request_id = key;
//     //             currentOnGoingRideAccepted.payment_method = value["payment_method"];
//     //             currentOnGoingRideAccepted.rider_name = value["rider_name"];
//     //             currentOnGoingRideAccepted.rider_phone = value["rider_phone"];
//     //             currentOnGoingRideAccepted.rider_rating = double.parse(value["rider_rating"]);
//     //             currentOnGoingRideAccepted.rider_profilepic = value["rider_profilepic"];
//     //             //currentOnGoingRideAccepted.carType = value["pickup_address"];
//     //             if (value["scheduled_ride_time"].toString().toUpperCase() == "NOW")
//     //               currentOnGoingRideAccepted.scheduledRideTime = DateTime.parse(value["created_at"]);
//     //               else
//     //               currentOnGoingRideAccepted.scheduledRideTime = DateTime.parse(value["scheduled_ride_time"]);
//     //             Navigator.push(context, MaterialPageRoute(builder: (context) => NewRideScreen(rideDetails: currentOnGoingRideAccepted,)));
//     //           }
//     //         });
//     //       });
//     //     }
//     // });
//
//
//     bool showingOnAvailableDriversMap = false;
//     locationRef.once().then((snapshot) {
//       if (snapshot.value != null)
//         {
//           print("locationRef ::: ${snapshot.value}");
//           Map<dynamic, dynamic> values = snapshot.value;
//           values.forEach((key, value) {
//             if(currentfirebaseUser.uid == key)
//             {
//               showingOnAvailableDriversMap = true;
//               print(":::::::111 :: found one matching :: ${currentfirebaseUser.uid}");
//             }
//           });
//           if (showingOnAvailableDriversMap == true)
//           {
//             print(":::::::111 :: ${currentfirebaseUser.uid}");
//             setState(() {
//               isloading = false;
//               driverStatusColor = Colors.green;
//               driverStatusText = "Online Now ";
//               isDriverAvailable = true;
//             });
//             getLocationLiveUpdates();
//           }
//           else {
//             print(":::::::111 FALSE :: ${currentfirebaseUser.uid}");
//             setState(() {
//               isloading = false;
//               driverStatusColor = Colors.black;
//               driverStatusText = "Offline Now - Go Online ";
//               isDriverAvailable = false;
//             });
//           }
//         }
//
//     });
//
//     // locationRef.once().then((DataSnapshot snapshot) {
//     //   print("locationRef ::: ${snapshot.value}");
//     //   print("locationRef ::: ${snapshot.value}");
//     //   Map<dynamic, dynamic> values = snapshot.value;
//     //   bool showingOnAvailableDriversMap = false;
//     //   values.forEach((key, value) {
//     //     print(":::::::111 $key ${value}");
//     //     if(currentfirebaseUser.uid == key)
//     //       {
//     //         showingOnAvailableDriversMap = true;
//     //         return;
//     //       }
//     //     // SavedAddress saveAdd = SavedAddress();
//     //     // saveAdd.label = key;
//     //     // saveAdd.latitude = value["latitude"];
//     //     // saveAdd.longitude = value["longitude"];
//     //     // saveAdd.placeName = value["placeName"];
//     //     // savedAddressList.add(saveAdd);
//     //   });
//     //   if (showingOnAvailableDriversMap == true)
//     //     {
//     //       setState(() {
//     //         isloading = false;
//     //         driverStatusColor = Colors.green;
//     //         driverStatusText = "Online Now ";
//     //         isDriverAvailable = true;
//     //       });
//     //     }
//     //   else {
//     //     setState(() {
//     //       isloading = false;
//     //       driverStatusColor = Colors.black;
//     //       driverStatusText = "Offline Now - Go Online ";
//     //       isDriverAvailable = false;
//     //     });
//     //   }
//     // });
//     // // rideRequestRef.once().then((DataSnapshot snapshot) {
//     // //   if (snapshot.value != null) {
//     // //     if (snapshot.value == "searching" || snapshot.value == "rejected") {
//     // //       setState(() {
//     // //         isloading = true;
//     // //         driverStatusColor = Colors.green;
//     // //         driverStatusText = "Online Now ";
//     // //         isDriverAvailable = true;
//     // //       });
//     // //       getLocationLiveUpdates();
//     // //     }
//     // //     else if (snapshot.value == "offline") {
//     // //       setState(() {
//     // //         isloading = false;
//     // //         driverStatusColor = Colors.black;
//     // //         driverStatusText = "Offline Now - Go Online ";
//     // //         isDriverAvailable = false;
//     // //       });
//     // //     }
//     // //   }
//     // // });
//     getCurrentDriverInfo();
//   }
//
//
//   @override
//   Future<void> dispose() {
//     // TODO: implement dispose
//     WidgetsBinding.instance.removeObserver(this);
//     super.dispose();
//     //makeDriverOfflineNow();
//   }
//
//
//   getRideType() {
//     driversRef.child(currentfirebaseUser.uid).child("car_details")
//         .child("type")
//         .once()
//         .then((DataSnapshot snapshot) {
//       if (snapshot.value != null) {
//         setState(() {
//           rideType = snapshot.value.toString();
//         });
//       }
//     });
//   }
//
//   getRatings() {
//     //update ratings
//
//     driversRef.child(currentfirebaseUser.uid).child("history").once().then((
//         DataSnapshot dataSnapshot) {
//       if (dataSnapshot.value != null) {
//         print("jjjjj:::: ${dataSnapshot.value.length}");
//         ridesTillDate = int.parse(dataSnapshot.value.length.toString());
//       }
//       else
//         ridesTillDate = 0;
//     });
//     driversRef.child(currentfirebaseUser.uid).child("ratings").once().then((
//         DataSnapshot dataSnapshot) {
//       if (dataSnapshot.value != null) {
//         double ratings = double.parse(dataSnapshot.value.toString());
//         setState(() {
//           starCounter = ratings;
//         });
//
//         if (starCounter <= 1.5) {
//           setState(() {
//             title = "Very Bad";
//           });
//           return;
//         }
//         if (starCounter <= 2.5) {
//           setState(() {
//             title = "Bad";
//           });
//
//           return;
//         }
//         if (starCounter <= 3.5) {
//           setState(() {
//             title = "Good";
//           });
//
//           return;
//         }
//         if (starCounter <= 4.5) {
//           setState(() {
//             title = "Very Good";
//           });
//           return;
//         }
//         if (starCounter <= 5.0) {
//           setState(() {
//             title = "Excellent";
//           });
//
//           return;
//         }
//       }
//     });
//   }
//
//   void locatePosition() async {
//     print("Inside locatePosition :::");
//     Position position = await Geolocator.getCurrentPosition();
//
//     // Stream<Position> position = Geolocator.getPositionStream(
//     //
//     // );
//     // currentLocationData = await location.getLocation();
//     currentPosition = position;
//     print("This is your position :: $position");
//     LatLng latlngPosition = LatLng(position.latitude, position.longitude);
//     print("This is your position2 :: $latlngPosition");
//     CameraPosition cameraPosition = new CameraPosition(
//       target: latlngPosition, zoom: 12,);
//     print("This is your position3 :: $cameraPosition");
//     newGoogleMapController.animateCamera(
//         CameraUpdate.newCameraPosition(cameraPosition));
//   }
//
//   // void getLastKnownPosition() async {
//   //   LatLng latlngPosition;
//   //   Marker myLocationMarker;
//   //
//   //   Position position = await Geolocator.getLastKnownPosition();
//   //   //Position position = globals.lastKnownLocation;
//   //   if (position != null) {
//   //     currentPosition = position;
//   //     print("This is your LAST KNOWN position :: $position");
//   //     latlngPosition = LatLng(currentPosition.latitude, currentPosition.longitude);
//   //     print("This is your LAST KNOWN position2 :: $latlngPosition");
//   //     CameraPosition cameraPosition = new CameraPosition(target: latlngPosition, zoom: 14, );
//   //     print("This is your LAST KNOWN position3 :: $cameraPosition");
//   //     newGoogleMapController.animateCamera(CameraUpdate.newCameraPosition(cameraPosition));
//   //   }
//   //
//   //
//   //   // pickUpAddress = await AssistantMethods.searchCoordinateAddress(position, context);
//   //   //
//   //   // print("This is your Current Location address :: ${pickUpAddress.placeName}");
//   //
//   // }
//
//   void getCurrentDriverInfo() async
//   {
//     print("Inside getCurrentDriverInfo ::: ${currentfirebaseUser.uid}");
//     currentfirebaseUser = await FirebaseAuth.instance.currentUser;
//     print("rideRequestRef11 ::: $rideRequestRef");
//     driversRef.child(currentfirebaseUser.uid).once().then((
//         DataSnapshot dataSnapShot) {
//       if (dataSnapShot.value != null) {
//         print("THIS IS IT::: ${dataSnapShot.value}");
//         driversInformation = Drivers.fromSnapshot(dataSnapShot);
//       }
//     });
//
//     Provider
//         .of<AppData>(context, listen: false)
//         .tripHistoryKeys
//         .clear();
//     Provider
//         .of<AppData>(context, listen: false)
//         .tripHistoryDataList
//         .clear();
//     AssistantMethods.retrieveHistoryInfo(context);
//     getRatings();
//     getRideType();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     print("kkkkkk::: $isDriverAvailable");
//
//     return Stack(
//       children: [
//
//         // GoogleMap(
//         //   mapType: MapType.normal,
//         //   myLocationButtonEnabled: true,
//         //   initialCameraPosition: HomeTabPage._kGooglePlex,
//         //   //myLocationEnabled: true,
//         //   markers: markersSet,
//         //   circles: circlesSet,
//         //   onMapCreated: (GoogleMapController controller)
//         //   async {
//         //     _controllerGoogleMap.complete(controller);
//         //     newGoogleMapController = await _controllerGoogleMap.future;
//         //     getLastKnownPosition();
//         //     locatePosition();
//         //     setState(() {
//         //     });
//         //
//         //   },
//         // ),
//
//         Animarker(
//           curve: Curves.ease,
//           mapId: _controllerGoogleMap.future.then<int>((value) => value.mapId), //Grab Google Map Id
//           duration: Duration(milliseconds: 200),
//           child: GoogleMap(
//             //indoorViewEnabled: true,
//             //buildingsEnabled: true,
//               compassEnabled: true,
//               //polylines: polylineSet,
//               markers: markersSet,
//               //circles: circlesSet,
//               tiltGesturesEnabled: true,
//               initialCameraPosition: (currentPosition != null)
//                   ? CameraPosition(
//                   bearing: 0,
//                   target: LatLng(
//                       double.parse(currentPosition.latitude.toString()),
//                       double.parse(currentPosition.longitude.toString())),
//                   zoom: 14)
//                   : HomeTabPage._kGooglePlex,
//               mapType: MapType.terrain,
//               myLocationButtonEnabled: true,
//               myLocationEnabled: true,
//               zoomGesturesEnabled: true,
//               zoomControlsEnabled: false,
//               rotateGesturesEnabled: true,
//               onMapCreated: (GoogleMapController controller) async {
//                 _controllerGoogleMap.complete(controller);
//                 newGoogleMapController = await _controllerGoogleMap.future;
//                 newGoogleMapController.setMapStyle(_mapStyle);
//                 //getLastKnownPosition();
//                 locatePosition();
//
//                 setState(() {
//
//                 });
//               }
//           ),
//         ),
//
//         //online offline driver Container
//         Container(
//           height: 140.0,
//           width: double.infinity,
//           color: Colors.black87,
//         ),
//
//         Positioned(
//           top: 60.0,
//           left: 0.0,
//           right: 0.0,
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Padding(
//                 padding: EdgeInsets.symmetric(horizontal: 16.0),
//                 child: ElevatedButton(
//                   //shape: new RoundedRectangleBorder(
//                     //borderRadius: new BorderRadius.circular(24.0),
//                   //),
//                   onPressed: () async {
//                     if (isDriverAvailable != true) {
//                       checkAdminApproval();
//                     }
//                     else {
//                       print("mmmmmmmmm");
//                       makeDriverOfflineNow();
//                       setState(() {
//                         isloading = false;
//                         driverStatusColor = Colors.black;
//                         driverStatusText = "Offline Now - Go Online ";
//                         isDriverAvailable = false;
//                       });
//                     }
//                   },
//                   //color: driverStatusColor,
//                   child: Padding(
//                     padding: EdgeInsets.all(17.0),
//                     child: Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         Text(driverStatusText, style: TextStyle(fontSize: 20.0,
//                             fontWeight: FontWeight.bold,
//                             color: Colors.white),),
//                         (isloading == true)
//                             ? CircularProgressIndicator()
//                             : Icon(Icons.online_prediction, color: Colors.white,
//                           size: 26.0,),
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//
//       ],
//     );
//   }
//
//   void getLastKnownPosition() async {
//     Position position = await Geolocator.getLastKnownPosition();
//     //Position position = globals.lastKnownLocation;
//
//     if (position != null) {
//       currentPosition = position;
//       print("This is your LAST KNOWN position :: $position");
//       LatLng latlngPosition = LatLng(
//           currentPosition.latitude, currentPosition.longitude);
//       print("This is your LAST KNOWN position2 :: $latlngPosition");
//       CameraPosition cameraPosition = new CameraPosition(
//         target: latlngPosition, zoom: 14,);
//       print("This is your LAST KNOWN position3 :: $cameraPosition");
//       newGoogleMapController.animateCamera(
//           CameraUpdate.newCameraPosition(cameraPosition));
//
//       // Marker myLocationMarker = Marker(
//       //   icon: myLocIcon,
//       //   infoWindow: InfoWindow(
//       //     title: "My Location", //snippet: "my Location",
//       //   ),
//       //   position: LatLng(currentPosition.latitude, currentPosition.longitude),
//       //   markerId: MarkerId("MyLoc"),
//       //   rotation: currentPosition.heading,
//       // );
//       //
//       // markersSet.clear();
//       // markersSet.add(myLocationMarker);
//       // print ("MY Location Marker ::: $markersSet");
//       //
//       // pickUpAddress = await AssistantMethods.searchCoordinateAddress(currentPosition, context);
//       //
//       // print("This is your Last Known Location address :: ${pickUpAddress.placeName}");
//       // setState(() {
//       //
//       // });
//       //
//       // initGeoFireListener();
//
//     }
//
//     else {
//       currentPosition = Position(
//         //latitude: 32.2461, //SPITI
//         latitude: 26.7324,
//         //longitude: 78.0349,  //SPITI
//         longitude: 88.4176,
//         timestamp: DateTime.now(),
//         altitude: 0.0,
//         accuracy: 0.0,
//         heading: 0.0,
//         floor: 0,
//         speed: 0.0,
//         speedAccuracy: 0.0,
//         isMocked: false,
//       );
//
//       print("This is your DEFAULT position :: $position");
//       LatLng latlngPosition = LatLng(
//           currentPosition.latitude, currentPosition.longitude);
//       print("This is your DEFAULT position2 :: $latlngPosition");
//       CameraPosition cameraPosition = new CameraPosition(
//         target: latlngPosition, zoom: 14,);
//       print("This is your DEFAULT position3 :: $cameraPosition");
//       newGoogleMapController.animateCamera(
//           CameraUpdate.newCameraPosition(cameraPosition));
//
//       // Marker myLocationMarker = Marker(
//       //   icon: myLocIcon,
//       //   infoWindow: InfoWindow(
//       //     title: "My Location", //snippet: "my Location",
//       //   ),
//       //   position: LatLng(currentPosition.latitude, currentPosition.longitude),
//       //   markerId: MarkerId("MyLoc"),
//       //   rotation: currentPosition.heading,
//       // );
//       //
//       // initGeoFireListener();
//       // setState(() {
//       //   markersSet.clear();
//       //   markersSet.add(myLocationMarker);
//       //   print ("MY Location Marker ::: $markersSet");
//       //
//       // });
//       // pickUpAddress = await AssistantMethods.searchCoordinateAddress(currentPosition, context);
//       //
//       // print("This is your Default Location address :: ${pickUpAddress.placeName}");
//       setState(() {
//
//       });
//     }
//   }
//
//   void makeDriverOnlineNow() async
//   {
//     //Position position = await Geolocator.getCurrentPosition();
//     // Location location = new Location();
//     //
//     // currentLocationData = await location.getLocation();
//
//     //currentPosition = position;
//     print("DRIVER ::::: ONLINE");
//     print("DRIVER ::::: ${currentfirebaseUser.uid}");
//
//     Position position = await Geolocator.getCurrentPosition();
//     if (position != null) {
//       setState(() {
//         isloading = false;
//       });
//     }
//     getLocationLiveUpdates();
//     //Geofire.setLocation(currentfirebaseUser.uid, currentPosition.latitude, currentPosition.longitude );
//     rideRequestRef.set("searching");
//     driversRef
//         .child(currentfirebaseUser.uid)
//         .child("adminApproved")
//         .onValue
//         .listen((event) {
//       if (event.snapshot.value != "Y") {
//         makeDriverOfflineNow();
//         setState(() {
//           isloading = false;
//           driverStatusColor = Colors.black;
//           driverStatusText = "Offline Now - Go Online ";
//           isDriverAvailable = false;
//         });
//
//         displayToastMessage("you are Offline Now.", context);
//       }
//     });
//   }
//
//   void getLocationLiveUpdates() {
//     //print("INSIDE POSITION STREAMING::::: ONLINE");
//     // showDialog(
//     //   context: context,
//     //   barrierDismissible: false,
//     //   builder: (BuildContext context)=> ProgressDialog(message: "Searching your location.",),
//     // );
//     displayToastMessage("You are Online Now.", context);
//     if (homeTabPageStreamSubscription != null) {
//       homeTabPageStreamSubscription.cancel();
//     }
//     setState(() {
//       isloading = false;
//     });
//     Geofire.initialize("availableDrivers");
//     homeTabPageStreamSubscription =
//         Geolocator.getPositionStream().listen((Position position) async {
//           // location.onLocationChanged.listen((LocationData currentLocation) {
//           //   // Use current location
//           //   currentLocationData = currentLocation;
//           //Navigator.pop(context);
//           print("INSIDE POSITION STREAMING::::: 1111 ONLINE");
//
//           currentPosition = position;
//
//           if (isDriverAvailable == true) {
//             await Geofire.setLocation(
//                 currentfirebaseUser.uid, currentPosition.latitude,
//                 currentPosition.longitude);
//             //print("CONTINUE :::::");
//             // setState(() {
//             //   isloading = false;
//             // });
//           }
//           LatLng latLng = LatLng(
//               currentPosition.latitude, currentPosition.longitude);
//           CameraPosition cam = CameraPosition(target: latLng, zoom: 14.5);
//           if (mounted ) {
//             newGoogleMapController.animateCamera(CameraUpdate.newCameraPosition(cam));
//           }
//         });
//   }
//
//   void makeDriverOfflineNow() {
//     homeTabPageStreamSubscription.cancel();
//     rideRequestRef.set("offline");
//     print("DRIVER ::::: OFFLINE");
//     Geofire.removeLocation(currentfirebaseUser.uid);
//     displayToastMessage("You are Offline Now.", context);
//
//     // rideRequestRef.onDisconnect();
//     // rideRequestRef.remove();
//     // rideRequestRef= null;
//   }
//
//   void checkAdminApproval() {
//     print(
//         "currentfirebaseUser.uid value from DB ::: ${currentfirebaseUser.uid}");
//     driversRef.child(currentfirebaseUser.uid).child("adminApproved")
//         .once()
//         .then((DataSnapshot snapshot) {
//       print("adminApproved value from DB ::: ${snapshot.value}");
//       if (snapshot.value.toString() != null) {
//         adminApproved = snapshot.value.toString().toUpperCase();
//         print("adminApproved ::: $adminApproved");
//
//         if (adminApproved == "Y") {
//           makeDriverOnlineNow();
//
//           print("makeDriverOnlineNow ::: true");
//
//           setState(() {
//             isloading = true;
//             driverStatusColor = Colors.green;
//             driverStatusText = "Online Now ";
//             isDriverAvailable = true;
//           });
//         }
//         else
//           showDialog(
//               context: context,
//               builder: (BuildContext context) {
//                 return StatefulBuilder(
//                     builder: (context, setState) {
//                       return Center(
//                         child: Container(
//                           height: 250,
//                           width:
//                           MediaQuery
//                               .of(context)
//                               .size
//                               .width -
//                               40,
//                           child: Card(
//                             color: Colors.yellow[050],
//                             shape: RoundedRectangleBorder(
//                                 borderRadius: BorderRadius.circular(10)),
//                             child: Stack(
//                                 alignment: Alignment.topRight,
//                                 children: [
//                                   IconButton(
//                                       icon: Icon(Icons.close),
//                                       onPressed: () {
//                                         Navigator.pop(context);
//                                       }),
//                                   Padding(
//                                     padding: const EdgeInsets.symmetric(
//                                         horizontal: 8, vertical: 30),
//                                     child: Column(
//                                       mainAxisAlignment:
//                                       MainAxisAlignment.spaceBetween,
//                                       crossAxisAlignment: CrossAxisAlignment
//                                           .center,
//                                       children: [
//                                         Text(
//                                           'Note',
//                                           textScaleFactor: 1.8,
//                                           style: TextStyle(
//                                               color: Colors.grey[700],
//                                               fontWeight: FontWeight.w700,
//                                               fontFamily: 'Montserrat'),
//                                         ),
//                                         Padding(
//                                           padding: const EdgeInsets
//                                               .only(
//
//                                             left: 20,
//                                             right: 20,
//
//                                           ),
//                                           child: Text(
//                                             'Your account will be verified shortly, after which you will be able to receive bookings. Please try after a while.',
//                                             textScaleFactor: 1,
//                                             style: TextStyle(
//                                                 color: Colors.grey[700],
//                                                 fontWeight: FontWeight.w700,
//                                                 fontFamily: 'Montserrat'),
//                                           ),
//
//                                         ),
//                                         ButtonTheme(
//                                           height: 45,
//                                           child: ElevatedButton(
//                                             //elevation: 10,
//                                             onPressed: () {
//                                               Navigator.pop(context);
//                                             },
//                                             // shape: RoundedRectangleBorder(
//                                             //     borderRadius: BorderRadius
//                                             //         .circular(
//                                             //         5.0)),
//                                             // padding: EdgeInsets.all(0.0),
//                                             // child: Ink(
//                                             //   decoration: BoxDecoration(
//                                             //       gradient: LinearGradient(
//                                             //         colors: [
//                                             //           Colors.deepPurple,
//                                             //           Colors.pink
//                                             //         ],
//                                             //         begin: Alignment.centerLeft,
//                                             //         end: Alignment.centerRight,
//                                             //       ),
//                                             //       borderRadius: BorderRadius
//                                             //           .circular(
//                                             //           5.0)
//                                             //   ),
//                                             //   child: Shimmer.fromColors(
//                                             //     period: Duration(seconds: 2),
//                                             //     baseColor: Colors.white,
//                                             //     //baseColor: Colors.grey[300],
//                                             //     highlightColor: Colors
//                                             //         .grey[800],
//                                             //     child: Container(
//                                             //       constraints: BoxConstraints(
//                                             //           maxWidth: 300,
//                                             //           minHeight: 45.0),
//                                             //       alignment: Alignment.center,
//                                             //       child: Text(
//                                             //         "OK",
//                                             //         textAlign: TextAlign.center,
//                                             //         style: TextStyle(
//                                             //             color: Colors.white
//                                             //         ),
//                                             //       ),
//                                             //     ),
//                                             //   ),
//                                             // ),
//                                           ),
//
//
//                                         ),
//                                       ],
//                                     ),
//                                   ),
//                                 ]
//                             ),
//                           ),
//                         ),
//                       );
//                     });
//               });
//       }
//     });
//   }
//
// }