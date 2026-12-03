// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_geofire/flutter_geofire.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:url_launcher/url_launcher.dart';
// import 'package:http/http.dart' as http;
// import 'package:wizzridedriverapp/AllScreens/loginScreen.dart';
// import 'package:wizzridedriverapp/AllScreens/registerationScreen.dart';
// import 'package:wizzridedriverapp/Vendor_Pages/Vendor_Confirmed_Bookings.dart';
// import 'package:wizzridedriverapp/WizzShare_Home_Pages/Reviews_Sharing.dart';
// import 'dart:convert';
//
// import 'package:wizzridedriverapp/configMaps.dart';
//
// import '../main.dart';
//
// class VendorDrawer extends StatefulWidget {
//
//   VendorDrawer({Key? key,}) : super(key: key);
//
//
//   @override
//   _VendorDrawerState createState() => _VendorDrawerState();
// }
//
// class _VendorDrawerState extends State<VendorDrawer> {
//
//
//   var visible = null;
//
//   Future<void>? _launched;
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
//                             child: Text("driverName",
//                             textScaleFactor: 1,
//                             style: TextStyle(
//                               color: Colors.white,
//                             ),
//                             ),
//                           )
//                         ],
//                       ),
//                       Text("driverPhone",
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
//                       title: Text('My Bookings'),
//                       subtitle: Text('List of all Bookings that you Accepted'),
//                       contentPadding: EdgeInsets.symmetric(vertical: 0.0, horizontal:
//                       16.0),
//                       dense:true,
//                       onTap: () {
//                         Navigator.pop(context);
//                         Navigator.push(context, MaterialPageRoute(builder: (context) => VendorConfirmedBookings()));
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
//                           _launched = _makePhoneCall('tel:$_phone');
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
