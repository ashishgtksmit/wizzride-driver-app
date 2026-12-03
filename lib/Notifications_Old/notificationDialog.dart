// import 'dart:async';
//
// import 'package:assets_audio_player/assets_audio_player.dart';
// import 'package:intl/intl.dart';
// import 'package:wizzridedriverapp/AllScreens/newRideScreen.dart';
// import 'package:wizzridedriverapp/AllScreens/registerationScreen.dart';
// import 'package:wizzridedriverapp/Assistants/assistantMethods.dart';
// import 'package:wizzridedriverapp/Models/rideDetails.dart';
// import 'package:wizzridedriverapp/configMaps.dart';
// import 'package:wizzridedriverapp/main.dart';
// import 'package:firebase_database/firebase_database.dart';
// import 'package:flutter/material.dart';
//
//
// class NotificationDialog extends StatefulWidget
// {
//   final RideDetails? rideDetails;
//
//   NotificationDialog({this.rideDetails});
//
//   @override
//   _NotificationDialogState createState() => _NotificationDialogState();
// }
//
// class _NotificationDialogState extends State<NotificationDialog> {
//   final DateFormat formatter = DateFormat('E, d MMM');
//
//   @override
//   Future<void> dispose() async {
//     // TODO: implement dispose
//     super.dispose();
//     assetsAudioPlayer.pause();
//     //makeDriverOfflineNow();
//   }
//
//   @override
//   Widget build(BuildContext context)
//   {
//     const oneSecondPassed = Duration(seconds: 1);
//     var timer = Timer.periodic(oneSecondPassed, (timer) {
//
//     });
//
//     assetsAudioPlayer.open(
//         Audio("sounds/alert.mp3"),
//         loopMode: LoopMode.single
//     );
//     assetsAudioPlayer.play();
//
//
//     // newRequestsRef.child(rideDetails.ride_request_id).onValue.listen((event) {
//     //   if (event.snapshot.value.toString() != null)
//     //   {
//     //
//     //   }
//     //   else {
//     //     displayToastMessage("This request has been cancelled by the user", context);
//     //     Navigator.pop(context);
//     //   }
//     //
//     // });
//
//     return Dialog(
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.0)),
//       backgroundColor: Colors.transparent,
//       elevation: 1.0,
//       child: Container(
//         margin: EdgeInsets.all(5.0),
//         width: double.infinity,
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(5.0),
//         ),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             SizedBox(height: 15.0,),
//             Text("New Ride Request", style: TextStyle(fontWeight: FontWeight.w700, fontFamily: "Montserrat", fontSize: 20.0,),),
//             SizedBox(height: 15.0,),
//             Padding(
//               padding: const EdgeInsets.only(left: 20.0),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.start,
//                 children: [
//                   (widget.rideDetails!.rider_profilepic!
//                       .substring(0, 7) ==
//                       'images/')
//                       ? CircleAvatar(
//                       backgroundImage: AssetImage(
//                         widget.rideDetails!.rider_profilepic!,
//                       ))
//                       : CircleAvatar(
//                       backgroundImage: NetworkImage(
//                         widget.rideDetails!.rider_profilepic!,
//                       )),
//                   SizedBox(width: 20,),
//                   Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(widget.rideDetails!.rider_name!, overflow: TextOverflow.ellipsis, style: TextStyle( fontWeight: FontWeight.w500, fontFamily: "Montserrat", fontSize: 14.0,),),
//                       Row(
//                         children: [
//                           (widget.rideDetails!.rider_rating! < 0.5)
//                               ? Icon(Icons.star_border_purple500_sharp, color: Colors.amber, size: 15,)
//                               : (widget.rideDetails!.rider_rating! < 1)
//                               ? Icon(Icons.star_half, color: Colors.amber, size: 15,)
//                               : (widget.rideDetails!.rider_rating! >= 1)
//                               ? Icon(Icons.star, color: Colors.amber, size: 15,)
//                               : Icon(Icons.star_border_purple500_sharp),
//                           (widget.rideDetails!.rider_rating! < 1.5)
//                               ? Icon(Icons.star_border_purple500_sharp, color: Colors.amber, size: 15,)
//                               : (widget.rideDetails!.rider_rating! < 2)
//                               ? Icon(Icons.star_half, color: Colors.amber, size: 15,)
//                               : (widget.rideDetails!.rider_rating! >= 2)
//                               ? Icon(Icons.star, color: Colors.amber, size: 15,)
//                               : Icon(Icons.star_border_purple500_sharp),
//                           (widget.rideDetails!.rider_rating! < 2.5)
//                               ? Icon(Icons.star_border_purple500_sharp, color: Colors.amber, size: 15,)
//                               : (widget.rideDetails!.rider_rating! < 3)
//                               ? Icon(Icons.star_half, color: Colors.amber, size: 15,)
//                               : (widget.rideDetails!.rider_rating! >= 3)
//                               ? Icon(Icons.star, color: Colors.amber, size: 15,)
//                               : Icon(Icons.star_border_purple500_sharp),
//                           (widget.rideDetails!.rider_rating! < 3.5)
//                               ? Icon(Icons.star_border_purple500_sharp, color: Colors.amber, size: 15,)
//                               : (widget.rideDetails!.rider_rating! < 4)
//                               ? Icon(Icons.star_half, color: Colors.amber, size: 15,)
//                               : (widget.rideDetails!.rider_rating! >= 4)
//                               ? Icon(Icons.star, color: Colors.amber, size: 15,)
//                               : Icon(Icons.star_border_purple500_sharp),
//                           (widget.rideDetails!.rider_rating! < 4.5)
//                               ? Icon(Icons.star_border_purple500_sharp, color: Colors.amber, size: 15,)
//                               : (widget.rideDetails!.rider_rating! < 5)
//                               ? Icon(Icons.star_half, color: Colors.amber, size: 15,)
//                               : (widget.rideDetails!.rider_rating! >= 5)
//                               ? Icon(Icons.star, color: Colors.amber, size: 15,)
//                               : Icon(Icons.star_border_purple500_sharp, size: 15,),
//                         ],
//                       ),
//                       Text("Rating : ${widget.rideDetails!.rider_rating!.toString()} / 5 ",
//                         style: TextStyle(
//                           fontWeight: FontWeight.w700,
//                           fontSize: 10,
//                           fontFamily: 'Montserrat',
//                         ),
//                       ),
//                     ],
//                   )
//                 ],
//               ),
//             ),
//             SizedBox(height: 10.0,),
//             Padding(
//               padding: EdgeInsets.all(15.0),
//               child: Column(
//                 children: [
//
//                   Row(
//                     crossAxisAlignment: CrossAxisAlignment.center,
//                     children: [
//                       Image.asset("images/myLocation1.png", height: 26.0, width: 26.0,),
//                       SizedBox(width: 20.0,),
//                       Expanded(
//                         child: Container(child: Text(widget.rideDetails!.pickup_address!, style: TextStyle( fontFamily: "Montserrat", fontSize: 16.0,),),
//                       ),
//                       ),
//                     ],
//                   ),
//                   SizedBox(height: 15.0),
//
//                   Row(
//                     crossAxisAlignment: CrossAxisAlignment.center,
//                     children: [
//                       Image.asset("images/destination.png", height: 26.0, width: 26.0,),
//                       SizedBox(width: 20.0,),
//                       Expanded(
//                           child: Container(child: Text(widget.rideDetails!.dropoff_address!, style: TextStyle(fontFamily: "Montserrat", fontSize: 16.0,),),
//                       ),
//                       ),
//                     ],
//                   ),
//                   SizedBox(height: 15.0),
//                   Row(
//                     crossAxisAlignment: CrossAxisAlignment.center,
//                     children: [
//                       Icon(Icons.access_time, size: 26,),
//                       SizedBox(width: 20.0,),
//                       Expanded(
//                         child: Container(child: Text(
//                             (widget.rideDetails!.scheduledRideTime == null)
//                             ? "Now"
//                             : formatter.format(widget.rideDetails!.scheduledRideTime!) + ", " + widget.rideDetails!.scheduledRideTime.toString().substring(11, 16),
//                          style: TextStyle(fontWeight: FontWeight.w700, fontFamily: "Montserrat", fontSize: 16.0,),),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//
//             //SizedBox(height: 10.0),
//
//             Padding(
//               padding: EdgeInsets.all(15.0),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//
//                   ElevatedButton(
//                     // shape: RoundedRectangleBorder(
//                     //     borderRadius: BorderRadius.circular(18.0),
//                     //     side: BorderSide(color: Colors.red)),
//                     // color: Colors.red,
//                     // textColor: Colors.white,
//                     // padding: EdgeInsets.all(8.0),
//                     onPressed: ()
//                     {
//                       print("Cancel button has been pressed :::");
//                       assetsAudioPlayer.pause();
//                       rideRequestRef.set("rejected");
//                       setState(() {
//                         Navigator.pop(context);
//                       });
//
//                     },
//                     child: Padding(
//                       padding: const EdgeInsets.symmetric(horizontal: 8.0),
//                       child: Row(
//                         children: [
//                           Icon(Icons.close),
//                           Text(
//                             "Cancel".toUpperCase(),
//                             style: TextStyle(
//                               fontSize: 14.0,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//
//
//
//                   ElevatedButton(
//                     // shape: RoundedRectangleBorder(
//                     //     borderRadius: BorderRadius.circular(18.0),
//                     //     side: BorderSide(color: Colors.green)),
//                     onPressed: ()
//                     {
//                       Navigator.pop(context);
//                       print("Accept button is pressed:::");
//                       assetsAudioPlayer.pause();
//                       checkAvailabilityOfRide(context);
//                     },
//                     // color: Colors.green,
//                     // textColor: Colors.white,
//                     child: Row(
//                       children: [
//                         Icon(Icons.done),
//                         Text("Accept".toUpperCase(),
//                             style: TextStyle(fontSize: 14)),
//                       ],
//                     ),
//                   ),
//
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   void checkAvailabilityOfRide(context)
//   {
//     print("rideRequestRef ::: $rideRequestRef");
//     rideRequestRef.once().then((DatabaseEvent event){
//       String theRideId = "";
//       if(event.snapshot.value != null)
//       {
//         theRideId = event.snapshot.value.toString();
//         print("theRideId ::: $theRideId");
//       }
//       else
//       {
//         displayToastMessage("Ride does not exists.", context);
//
//       }
//       print("rideDetails.ride_request_id ::: ${widget.rideDetails!.ride_request_id}");
//
//       if(theRideId == widget.rideDetails!.ride_request_id)
//       {
//         print("theRideId == rideDetails.ride_request_id ::: DOne");
//         rideRequestRef.set("accepted");
//         AssistantMethods.disableHomeTabLiveLocationUpdates();
//
//
//         print("newRequestsRef ::: $newRequestsRef");
//
//         currentOnGoingRideAccepted = widget.rideDetails;
//         Navigator.push(context, MaterialPageRoute(builder: (context)=> NewRideScreen(rideDetails: widget.rideDetails!)));
//       }
//       else if(theRideId == "cancelled")
//       {
//         displayToastMessage("Ride has been Cancelled.", context);
//       }
//       else if(theRideId == "timeout")
//       {
//         displayToastMessage("Ride has timed out.", context);
//       }
//       else
//       {
//         displayToastMessage("Ride does not exist anymore.", context);
//       }
//     });
//   }
// }
