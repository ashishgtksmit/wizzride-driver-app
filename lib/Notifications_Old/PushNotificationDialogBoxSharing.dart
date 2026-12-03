// import 'package:assets_audio_player/assets_audio_player.dart';
// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:wizzridedriverapp/WizzShare_Home_Pages/View_Passenger_List.dart';
// import 'package:wizzridedriverapp/configMaps.dart';
//
//
// class PushNotificationDialogBoxSharing extends StatefulWidget {
//   String body;
//   String title;
//
//
//   PushNotificationDialogBoxSharing({Key? key,
//              required this.body, required this.title
//   }) : super(key: key);
//
//
//   @override
//   _PushNotificationDialogBoxSharingState createState() => _PushNotificationDialogBoxSharingState();
// }
//
// class _PushNotificationDialogBoxSharingState extends State<PushNotificationDialogBoxSharing> {
//
// @override
//   void initState() {
//     // TODO: implement initState
//     super.initState();
//     assetsAudioPlayer.open(
//         Audio("sounds/alert.mp3"),
//         loopMode: LoopMode.single
//     );
//     assetsAudioPlayer.play();
//   }
//
//   @override
//   void dispose() {
//     // TODO: implement dispose
//     super.dispose();
//     assetsAudioPlayer.pause();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//
//     return Dialog(
//       backgroundColor: Colors.transparent,
//       elevation: 10,
//       insetAnimationDuration: Duration(seconds: 2),
//       insetAnimationCurve: Curves.bounceIn,
//       clipBehavior: Clip.hardEdge,
//       insetPadding: EdgeInsets.zero,
//       child: Container(
//         color: Colors.transparent,
//         child: Stack(
//           alignment: Alignment.topCenter,
//           children: [
//             Padding(
//               padding: const EdgeInsets.only(top: 30),
//               child: Container(
//                 height: MediaQuery.of(context).size.height / 2.5,
//                 width: MediaQuery.of(context).size.width - 50,
//                 decoration: BoxDecoration(
//                   color: Colors.white,
//                   borderRadius: BorderRadius.all(Radius.circular(10)),
//
//                 ),
//                 child: Padding(
//                   padding: const EdgeInsets.all(5),
//                   child: Container(
//                       // height: MediaQuery.of(context).size.height / 4 - 10 ,
//                       // width: MediaQuery.of(context).size.width - 50 - 10,
//                       decoration: BoxDecoration(
//                         color: Colors.white,
//                         border: Border.all(
//                           color: Colors.grey[600]!,
//                           width: 0.6,
//                         ),
//                         borderRadius: BorderRadius.all(Radius.circular(10)),
//                       ),
//                     child: Padding(
//                       padding: const EdgeInsets.only( bottom: 15),
//                       child: Column(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: [
//                           SizedBox(height: 30,),
//                           Text(title,
//                           textScaleFactor: 1.4,
//                           style: GoogleFonts.montserrat(
//                             textStyle: TextStyle(
//                               color: Colors.grey[800],
//                               fontWeight: FontWeight.w600,
//                             )
//                           ),
//                           ),
//                           Padding(
//                             padding: const EdgeInsets.symmetric(horizontal: 30),
//                             child: Text(widget.body,
//                               textScaleFactor: 1,
//                               style: GoogleFonts.montserrat(
//                                   textStyle: TextStyle(
//                                     color: Colors.grey[800],
//                                     fontWeight: FontWeight.w500,
//                                   )
//                               ),
//                             ),
//                           ),
//                           GestureDetector(
//                             onTap: (){
//                               assetsAudioPlayer.pause();
//                               Navigator.pop(context);
//                               Navigator.push(context, MaterialPageRoute(builder: (context) => ViewPassengerList()));
//                             },
//                             child: Card(
//                               elevation: 2,
//                               shape: RoundedRectangleBorder(
//                                 side: BorderSide(
//                                   color: Colors.cyan[200]!,
//                                 ),
//                                 borderRadius: BorderRadius.circular(15),
//                               ),
//                               color: Colors.cyan[200],
//                               child: Padding(
//                                 padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 5,),
//                                 child: Text("OK",
//                                   textScaleFactor: 0.9,
//                                   style: GoogleFonts.montserrat(
//                                       textStyle: TextStyle(
//                                         color: Colors.grey[900],
//                                         fontWeight: FontWeight.w400,
//                                       )
//                                   ),
//                                 ),
//                               ),
//                             ),
//                           )
//                         ],
//                       ),
//                     ),
//                   ),
//                 ),
//
//               ),
//             ),
//             Positioned(
//               child: CircleAvatar(
//                 radius: 30,
//                 backgroundColor: Colors.black,
//                 child: CircleAvatar(
//                   radius: 28,
//                   backgroundColor: Colors.white,
//                   child: CircleAvatar(
//                     radius: 26,
//                     backgroundColor: Colors.black,
//                     backgroundImage: AssetImage("images/logo_Wizzride.png"),
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }