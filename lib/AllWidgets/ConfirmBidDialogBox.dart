// import 'package:assets_audio_player/assets_audio_player.dart';
// import 'package:firebase_database/firebase_database.dart';
// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:flutter/cupertino.dart';
// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:smooth_star_rating/smooth_star_rating.dart';
// import 'package:wizzridedriverapp/Models/address.dart';
// import 'package:wizzridedriverapp/configMaps.dart';
//
//
// class ConfirmBidDialogBox extends StatefulWidget {
//   RemoteMessage message;
//
//   ConfirmBidDialogBox({Key key, this.message
//   }) : super(key: key);
//
//
//   @override
//   _ConfirmBidDialogBoxState createState() => _ConfirmBidDialogBoxState(message);
// }
//
// class _ConfirmBidDialogBoxState extends State<ConfirmBidDialogBox> {
//   RemoteMessage message;
//   _ConfirmBidDialogBoxState(this.message);
//
//   FocusNode WagonRRateNodeController = FocusNode();
//   TextEditingController WagonRRateTextController = TextEditingController();
//   FocusNode InnovaRateNodeController = FocusNode();
//   TextEditingController InnovaRateTextController = TextEditingController();
//
//   var wRate = 0.00, iRate = 0.00;
//
//   double rating = 5.0;
//
//   BidderDetails bidder = BidderDetails();
//
//   @override
//   void dispose() {
//     // TODO: implement dispose
//     super.dispose();
//     assetsAudioPlayer.pause();
//   }
//   @override
//   void initState() {
//     // TODO: implement initState
//     super.initState();
//
//     assetsAudioPlayer.open(
//         Audio("sounds/alert.mp3"),
//         loopMode: LoopMode.single
//     );
//     assetsAudioPlayer.play();
//     fetchVendorPhoneNo();
//   }
//
//   fetchVendorPhoneNo() {
//     FirebaseDatabase.instance.reference().child("drivers").child(currentfirebaseUser.uid).once().then((value) {
//       if (value.value != null)
//       {
//         bidder.bidderName = value.value['name'];
//         bidder.bidderPhone = value.value['phone'];
//       }
//     });
//   }
//
//
//   confirmBooking(requestedBy,) async {
//     print("uuuuu::: ${message.data['RequestedBy']}");
//     await FirebaseDatabase.instance.reference().child("WizzBlackBidding").child(requestedBy).child("Bids").child(bidder.bidderPhone).child("locked").set("Accepted");
//
//     Map confirmedBookingData = {
//       'RequestedBy' : requestedBy,
//       'Src' : message.data['Src'],
//       'Dest' : message.data['Dest'],
//       'PickUpPoint' : message.data['Pick'],
//       'DropPoint' : message.data['Drop'],
//       'TravelDate' : message.data['TravelDate'],
//       'PickUpTime' : message.data['PickUpTime'],
//       'Passengers' : message.data['Passengers'],
//       'Infants' : message.data['Infants'],
//       'Status' : "Confirmed",
//     };
//     await FirebaseDatabase.instance.reference().child("drivers").child(currentfirebaseUser.uid).child("MyBookings").push().set(confirmedBookingData);
//     await FirebaseDatabase.instance.reference().child("WizzBlackBidding").child(requestedBy).remove();
//   }
//
//
//   removeBid(requestedBy) async {
//
//     await FirebaseDatabase.instance.reference().child("WizzBlackBidding").child(requestedBy).child("Bids").child(bidder.bidderPhone).remove();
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
//                 height: 450,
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
//                           color: Colors.grey[600],
//                           width: 0.6,
//                         ),
//                         borderRadius: BorderRadius.all(Radius.circular(10)),
//                       ),
//                     child: Padding(
//                       padding: const EdgeInsets.only( bottom: 15),
//                       child: Padding(
//                         padding: const EdgeInsets.symmetric( horizontal: 10),
//                         child: Column(
//                           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                           children: [
//                             SizedBox(height: 30,),
//                             Container(
//                               decoration: BoxDecoration(
//                                 color: Colors.grey[900],
//                                 borderRadius: BorderRadius.circular(8),
//                               ),
//                               child: Padding(
//                                 padding: const EdgeInsets.all(15),
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     Text("From : ${message.data['Src']}",
//                                     textScaleFactor: 1,
//                                     style: GoogleFonts.montserrat(
//                                       textStyle: TextStyle(
//                                         color: Colors.white,
//                                         fontWeight: FontWeight.w400,
//                                       )
//                                     ),
//                                     ),
//                                     SizedBox(height: 10,),
//                                     Text("To       : ${message.data['Dest']}",
//                                       textScaleFactor: 1,
//                                       style: GoogleFonts.montserrat(
//                                           textStyle: TextStyle(
//                                             color: Colors.white,
//                                             fontWeight: FontWeight.w400,
//                                           )
//                                       ),
//                                     ),
//                                     SizedBox(height: 20,),
//                                     Row(
//                                       children: [
//                                         Icon(CupertinoIcons.calendar, color: Colors.white, size: 18),
//                                         SizedBox(width: 10,),
//                                         Text("Date  : ${message.data['TravelDate']}",
//                                           textScaleFactor: 1,
//                                           style: GoogleFonts.montserrat(
//                                               textStyle: TextStyle(
//                                                 color: Colors.white,
//                                                 fontWeight: FontWeight.w400,
//                                               )
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                     SizedBox(height: 10,),
//                                     Row(
//                                       children: [
//                                         Icon(CupertinoIcons.clock, color: Colors.white, size: 18),
//                                         SizedBox(width: 10,),
//                                         Text("Pickup Time : ${message.data['PickUpTime']}",
//                                           textScaleFactor: 1,
//                                           style: GoogleFonts.montserrat(
//                                               textStyle: TextStyle(
//                                                 color: Colors.white,
//                                                 fontWeight: FontWeight.w400,
//                                               )
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                     SizedBox(height: 10,),
//                                     Row(
//                                       children: [
//                                         Icon(CupertinoIcons.person, color: Colors.white, size: 18),
//                                         SizedBox(width: 10,),
//                                         Text("Passengers  : ${message.data['Passengers']} + ${message.data['Infants']}",
//                                           textScaleFactor: 1,
//                                           style: GoogleFonts.montserrat(
//                                               textStyle: TextStyle(
//                                                 color: Colors.white,
//                                                 fontWeight: FontWeight.w400,
//                                               )
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             ),
//                             SizedBox(height: 10,),
//                             Text("Passenger is waiting...",
//                             style: GoogleFonts.montserrat(
//                               textStyle: TextStyle(
//                                 fontWeight: FontWeight.w500,
//                               ),
//                             ),
//                             ),
//                             SizedBox(height: 10,),
//                             Row(
//                               mainAxisAlignment: MainAxisAlignment.center,
//                               children: [
//                                 GestureDetector(
//                                   onTap: () async {
//                                     confirmBooking(message.data['RequestedBy']);
//                                     // print("bid.requestedBy :: ${bid.requestedBy}");
//                                     // print("bidder :: ${bidder.bidderName}");
//                                     Navigator.pop(context);
//                                   },
//                                   child: Card(
//                                     elevation: 2,
//                                     shape: RoundedRectangleBorder(
//                                       side: BorderSide(
//                                         color: Colors.green[700],
//                                       ),
//                                       borderRadius: BorderRadius.circular(15),
//                                     ),
//                                     color: Colors.green[700],
//                                     child: Padding(
//                                       padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10,),
//                                       child: Text("Confirm Booking",
//                                         textScaleFactor: 0.9,
//                                         style: GoogleFonts.montserrat(
//                                             textStyle: TextStyle(
//                                               color: Colors.white,
//                                               fontWeight: FontWeight.w400,
//                                             )
//                                         ),
//                                       ),
//                                     ),
//                                   ),
//                                 ),
//                                 SizedBox(width: 10,),
//                                 GestureDetector(
//                                   onTap: () async {
//                                     print("removing BID *** ");
//                                     await removeBid(message.data['RequestedBy']);
//                                     Navigator.pop(context);
//                                   },
//                                   child: Card(
//                                     elevation: 2,
//                                     shape: RoundedRectangleBorder(
//                                       side: BorderSide(
//                                         color: Colors.red[700],
//                                       ),
//                                       borderRadius: BorderRadius.circular(15),
//                                     ),
//                                     color: Colors.red[700],
//                                     child: Padding(
//                                       padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10,),
//                                       child: Text("Reject Booking",
//                                         textScaleFactor: 0.9,
//                                         style: GoogleFonts.montserrat(
//                                             textStyle: TextStyle(
//                                               color: Colors.white,
//                                               fontWeight: FontWeight.w400,
//                                             )
//                                         ),
//                                       ),
//                                     ),
//                                   ),
//                                 )
//                               ],
//                             ),
//                           ],
//                         ),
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