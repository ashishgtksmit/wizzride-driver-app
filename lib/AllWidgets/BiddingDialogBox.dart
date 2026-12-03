// import 'package:firebase_database/firebase_database.dart';
// import 'package:flutter/cupertino.dart';
// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:wizzridedriverapp/Models/address.dart';
// import 'package:wizzridedriverapp/configMaps.dart';
//
//
// class BiddingDialogBox extends StatefulWidget {
//   final BiddingRequestDetails bid;
//
//   BiddingDialogBox({Key? key, required this.bid
//   }) : super(key: key);
//
//
//   @override
//   _BiddingDialogBoxState createState() => _BiddingDialogBoxState();
// }
//
// class _BiddingDialogBoxState extends State<BiddingDialogBox> {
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
//   void initState() {
//     // TODO: implement initState
//     super.initState();
//     fetchVendorPhoneNo();
//     wRate = double.parse(widget.bid.wagonRBid);
//     iRate = double.parse(widget.bid.innovaBid);
//   }
//
//   fetchVendorPhoneNo() {
//     FirebaseDatabase.instance.ref().child("drivers").child(currentfirebaseUser!.uid).once().then((event) {
//       if (event.snapshot.value != null)
//       {
//         // bidder.bidderName = event.snapshot.value['name'];
//         // bidder.bidderPhone = event.snapshot.value['phone'];
//       }
//     });
//   }
//
//
//   submitBid(requestedBy, bidder, wagonRRate, innovaRate) async {
//
//
//     Map bidderInfo = {
//       "bidderName": bidder.bidderName,
//       "bidderPic": "https://i.picsum.photos/id/309/536/354.jpg?hmac=z_uxjXZMe4k7qei2OfJQMfgSihPcNacO9Q7TYWXju4U",
//       "bidderRating" : "4",
//       "bidderWagonRRate" : wagonRRate,
//       "bidderInnovaRate" : innovaRate,
//       "vendorTokenID" : vendorTokenID,
//     };
//
//     await FirebaseDatabase.instance.ref().child("WizzBlackBidding").child(requestedBy).child("Bids").child(bidder.bidderPhone).set(bidderInfo);
//   }
//
//
//   removeBid(requestedBy, bidder, wagonRRate, innovaRate) async {
//
//     await FirebaseDatabase.instance.ref().child("WizzBlackBidding").child(requestedBy).child("Bids").child(bidder.bidderPhone).remove();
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
//                                     Text("From : ${bid.source}",
//                                     textScaleFactor: 1,
//                                     style: GoogleFonts.montserrat(
//                                       textStyle: TextStyle(
//                                         color: Colors.white,
//                                         fontWeight: FontWeight.w400,
//                                       )
//                                     ),
//                                     ),
//                                     SizedBox(height: 10,),
//                                     Text("To       : ${bid.destination}",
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
//                                         Text("Date  : ${bid.travelDate}",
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
//                                         Text("Pickup Time : ${bid.pickUpTime}",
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
//                                         Text("Passengers  : ${bid.adultPassengers} + ${bid.infantPassengers} ",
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
//                             Row(
//                               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                               children: [
//                                 Text("WagonR  : ",
//                               textScaleFactor: 1.4,
//                               style: GoogleFonts.montserrat(
//                                   textStyle: TextStyle(
//                                     fontWeight: FontWeight.w500,
//                                   )
//                               ),
//                                 ),
//                                 // Row(
//                                 //   children: [
//                                 //     Text("\u20B9", textScaleFactor: 1.6, style: TextStyle(fontWeight: FontWeight.w500),),
//                                 //     SizedBox(width: 10,),
//                                 //     Container(
//                                 //       width: 120,
//                                 //       height: 50,
//                                 //       alignment: Alignment.center,
//                                 //       child: TextField(
//                                 //         onChanged: (temp){
//                                 //           setState(() {
//                                 //           });
//                                 //         },
//                                 //         style: GoogleFonts.montserrat(
//                                 //             textStyle: TextStyle(
//                                 //               fontSize: 16,
//                                 //               fontWeight: FontWeight.w400,
//                                 //             )
//                                 //         ),
//                                 //         textAlignVertical: TextAlignVertical.bottom,
//                                 //         textAlign: TextAlign.right,
//                                 //         textInputAction: TextInputAction.next,
//                                 //         controller: WagonRRateTextController,
//                                 //         focusNode: WagonRRateNodeController,
//                                 //         keyboardType: TextInputType.number,
//                                 //         decoration: InputDecoration(
//                                 //           fillColor: Colors.grey[200],
//                                 //           filled: true,
//                                 //           hintText: '0.00',
//                                 //           hintStyle: GoogleFonts.montserrat(
//                                 //         textStyle: TextStyle(
//                                 //           color: Colors.grey,
//                                 //           fontSize: 18,
//                                 //         fontWeight: FontWeight.w400,
//                                 //         )
//                                 //       ),
//                                 //           focusedBorder: OutlineInputBorder(
//                                 //             borderSide: BorderSide(color: Colors.grey[800], width: 1),
//                                 //           ),
//                                 //           enabledBorder: OutlineInputBorder(
//                                 //             borderSide: BorderSide(color: Colors.grey[800], width: 1),
//                                 //           ),
//                                 //         ),
//                                 //         maxLines: 1,
//                                 //       ),
//                                 //     ),
//                                 //   ],
//                                 // ),
//                                 Row(
//                                   mainAxisAlignment: MainAxisAlignment.center,
//                                   children: [
//                                     IconButton(
//                                         icon: Container(
//                                           decoration: BoxDecoration(
//                                             color: Colors.grey[800],
//                                             borderRadius: BorderRadius.only(
//                                               topLeft: Radius.circular(5),
//                                               bottomLeft: Radius.circular(5),
//                                             ),
//                                             border: Border.all(
//                                               width: 1,
//                                               color: Colors.grey[800],
//                                             ),
//                                           ),
//                                           child: Icon(Icons.remove, size: 18, color: Colors.white,),
//                                         ),
//                                         onPressed: () {
//                                           wRate = wRate - 100 ;
//                                           if (wRate < 0) wRate = 0;
//                                           setState(() {
//                                           });
//                                         }),
//                                     Container(
//                                       width: 50,
//                                       child: Text(
//                                         wRate.toStringAsFixed(0),
//                                         textScaleFactor: 1,
//                                         textAlign: TextAlign.center,
//                                         style: GoogleFonts.montserrat(
//                                           textStyle: TextStyle(
//                                             //fontSize: 20,
//                                             fontWeight: FontWeight.w700,
//                                           ),
//                                         ),
//                                       ),
//                                     ),
//                                     IconButton(
//                                       icon: Container(
//                                         decoration: BoxDecoration(
//                                           color: Colors.grey[800],
//                                           borderRadius: BorderRadius.only(
//                                             topRight: Radius.circular(5),
//                                             bottomRight: Radius.circular(5),
//                                           ),
//                                           border: Border.all(
//                                             width: 1,
//                                             color: Colors.grey[800],
//                                           ),
//                                         ),
//                                         child: Icon(Icons.add, size: 18, color: Colors.white,),
//                                       ),
//                                       onPressed: () {
//                                         wRate = wRate + 100 ;
//                                         setState(() {
//                                         });
//                                       },
//                                     ),
//                                   ],
//                                 ),
//                               ],
//                             ),
//                             Row(
//                               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                               children: [
//                                 Text("Innova  : ",
//                                   textScaleFactor: 1.4,
//                                   style: GoogleFonts.montserrat(
//                                       textStyle: TextStyle(
//                                         fontWeight: FontWeight.w500,
//                                       )
//                                   ),
//                                 ),
//                                 Row(
//                                   mainAxisAlignment: MainAxisAlignment.center,
//                                   children: [
//                                     IconButton(
//                                         icon: Container(
//                                           decoration: BoxDecoration(
//                                             color: Colors.grey[800],
//                                             borderRadius: BorderRadius.only(
//                                               topLeft: Radius.circular(5),
//                                               bottomLeft: Radius.circular(5),
//                                             ),
//                                             border: Border.all(
//                                               width: 1,
//                                               color: Colors.grey[800],
//                                             ),
//                                           ),
//                                           child: Icon(Icons.remove, size: 18, color: Colors.white,),
//                                         ),
//                                         onPressed: () {
//                                           iRate = iRate - 100 ;
//                                           if (iRate < 0) iRate = 0;
//                                           setState(() {
//                                           });
//                                         }),
//                                     Container(
//                                       width: 50,
//                                       child: Text(
//                                         iRate.toStringAsFixed(0),
//                                         textScaleFactor: 1,
//                                         textAlign: TextAlign.center,
//                                         style: GoogleFonts.montserrat(
//                                           textStyle: TextStyle(
//                                             //fontSize: 20,
//                                             fontWeight: FontWeight.w700,
//                                           ),
//                                         ),
//                                       ),
//                                     ),
//                                     IconButton(
//                                       icon: Container(
//                                         decoration: BoxDecoration(
//                                           color: Colors.grey[800],
//                                           borderRadius: BorderRadius.only(
//                                             topRight: Radius.circular(5),
//                                             bottomRight: Radius.circular(5),
//                                           ),
//                                           border: Border.all(
//                                             width: 1,
//                                             color: Colors.grey[800],
//                                           ),
//                                         ),
//                                         child: Icon(Icons.add, size: 18, color: Colors.white,),
//                                       ),
//                                       onPressed: () {
//                                         iRate = iRate + 100 ;
//                                         setState(() {
//                                         });
//                                       },
//                                     ),
//                                   ],
//                                 ),
//                               ],
//                             ),
//                             SizedBox(height: 10,),
//                             Row(
//                               mainAxisAlignment: MainAxisAlignment.center,
//                               children: [
//                                 (wRate > 0 || iRate > 0)
//                                 ? GestureDetector(
//                                   onTap: () async {
//                                     await submitBid(bid.requestedBy, bidder,  wRate.toString(), iRate.toString());
//                                     // print("bid.requestedBy :: ${bid.requestedBy}");
//                                     // print("bidder :: ${bidder.bidderName}");
//                                     print("wrate :: ${wRate}");
//                                     print("irate :: ${iRate}");
//                                       Navigator.pop(context, "${wRate}@${iRate}");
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
//                                       child: Text("Submit Bid",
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
//                                     : Card(
//                                   elevation: 2,
//                                   shape: RoundedRectangleBorder(
//                                     side: BorderSide(
//                                       color: Colors.cyan[100],
//                                     ),
//                                     borderRadius: BorderRadius.circular(15),
//                                   ),
//                                   color: Colors.cyan[100],
//                                   child: Padding(
//                                     padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 5,),
//                                     child: Text("Send Quote",
//                                       textScaleFactor: 0.9,
//                                       style: GoogleFonts.montserrat(
//                                           textStyle: TextStyle(
//                                             color: Colors.grey[500],
//                                             fontWeight: FontWeight.w400,
//                                           )
//                                       ),
//                                     ),
//                                   ),
//                                 ),
//                                 SizedBox(width: 10,),
//                                 GestureDetector(
//                                   onTap: () async {
//                                     print("removing BID *** ");
//                                     wRate = 0.00;
//                                     iRate = 0.00;
//                                     await removeBid(bid.requestedBy, bidder,  wRate.toString(), iRate.toString());
//                                     Navigator.pop(context, "${wRate}@${iRate}");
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
//                                       child: Text("Remove Bid",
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