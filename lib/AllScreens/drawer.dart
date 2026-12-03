// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_geofire/flutter_geofire.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:url_launcher/url_launcher.dart';
// import 'package:http/http.dart' as http;
// import 'package:wizzridedriverapp/AllScreens/loginScreen.dart';
// import 'package:wizzridedriverapp/AllScreens/registerationScreen.dart';
// import 'package:wizzridedriverapp/WizzShare_Home_Pages/Reviews_Sharing.dart';
// import 'dart:convert';
//
// import 'package:wizzridedriverapp/configMaps.dart';
//
// import '../main.dart';
//
// class MyDrawer extends StatefulWidget {
//   bool switchControl;
//
//   MyDrawer({Key? key, required this.switchControl}) : super(key: key);
//
//
//   @override
//   _MyDrawerState createState() => _MyDrawerState();
//
// }
//
// class _MyDrawerState extends State<MyDrawer> {
//
//
//
//   var visible = null;
//
//   String _phone = '+917478493874';
//
//   Future<void> _makePhoneCall(String url) async {
//     if (await canLaunch(url)) {
//       await launch(url);
//     } else {
//       throw 'Could not launch $url';
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     if (visible != null) {
//       return Center(
//         child: CircularProgressIndicator(),
//       );
//     } else
//       return Drawer(
//         elevation: 50,
//         child: Column(
//           children: [
//             Container(
//               height: 180,
//               color: Colors.black,
//               child: DrawerHeader(
//                 child: Padding(
//                   padding: const EdgeInsets.symmetric(horizontal: 8.0),
//                   child: Column(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     crossAxisAlignment: CrossAxisAlignment.end,
//                     children: [
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         crossAxisAlignment: CrossAxisAlignment.end,
//                         children: [
//                           CircleAvatar(
//                               radius: 40,
//                               backgroundImage: (driverProfilePic != null)
//                               ? NetworkImage(driverProfilePic!)
//                                   : AssetImage(
//                                 'images/profilepic_male.png',
//                               )),
//                           Padding(
//                             padding: const EdgeInsets.only(bottom: 8.0),
//                             child: Text(driverName!,
//                             textScaleFactor: 1,
//                             style: TextStyle(
//                               color: Colors.white,
//                             ),
//                             ),
//                           )
//                         ],
//                       ),
//                       Text(driverPhone!,
//                         textScaleFactor: 0.9,
//                         style: TextStyle(
//                           color: Colors.white,
//                           fontWeight: FontWeight.w500,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//             Expanded(
//               child: ListView(
//                 shrinkWrap: true,
//                 padding: EdgeInsets.zero,
//                 children: [
//                   ListTile(
//                       leading: Padding(
//                           padding: const EdgeInsets.only(top: 5.0),
//                           child: Icon(Icons.comment)
//                       ),
//                       title: Text('Driver Reviews'),
//                       subtitle: Text('What customers are saying ?'),
//                       contentPadding: EdgeInsets.symmetric(vertical: 0.0, horizontal:
//                       16.0),
//                       dense:true,
//                       onTap: () {
//                         Navigator.pop(context);
//                         Navigator.push(context, MaterialPageRoute(builder: (context) => SharingReviewsPage()));
//                         //Navigator.pop(context);
//                       }),
//                   ListTile(
//                       leading: Padding(
//                         padding: const EdgeInsets.only(top: 5.0),
//                         child: Icon(Icons.call)
//                       ),
//                       title: Text('Call SOS Emergency'),
//                       subtitle: Text('Call for any Emergency'),
//                       contentPadding: EdgeInsets.symmetric(vertical: 0.0, horizontal:
//                       16.0),
//                       dense:true,
//                       onTap: () {
//                         Navigator.pop(context);
//                         setState(() {
//                           _makePhoneCall('tel:$_phone');
//                         });
//                         //Navigator.pop(context);
//                       }),
//                   ListTile(
//                     leading: Padding(
//                       padding: const EdgeInsets.only(top: 5.0),
//                       child: Icon(Icons.logout),
//                     ),
//                     title: Text('Logout'),
//                     subtitle: Text('SignOff from this Account'),
//                     contentPadding: EdgeInsets.symmetric(vertical: 0.0, horizontal:
//                     16.0),
//                     dense:true,
//                     onTap: () async {
//                       if (widget.switchControl == true)
//                         {
//                           homeTabPageStreamSubscription!.cancel();
//                           Geofire.removeLocation(currentfirebaseUser!.uid);
//                           displayToastMessage("You are Offline Now.", context);
//                           setState(() {
//                             widget.switchControl = false;
//                           });
//                           print('I am not Available.');
//                           // rideRequestRef.onDisconnect();
//                           // rideRequestRef.remove();
//                           // rideRequestRef = null;
//                         }
//
//
//                       FirebaseAuth.instance.signOut();
//                       Navigator.pushNamedAndRemoveUntil(context, LoginScreen.idScreen, (route) => false);
//                     },
//                   ),
//                 ],
//               ),
//             ),
//
//           ],
//         ),
//       );
//   }
//
// }
