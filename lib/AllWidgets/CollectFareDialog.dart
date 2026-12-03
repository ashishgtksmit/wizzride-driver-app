// import 'package:font_awesome_flutter/font_awesome_flutter.dart';
// import 'package:wizzridedriverapp/Assistants/assistantMethods.dart';
// import 'package:wizzridedriverapp/configMaps.dart';
// import 'package:flutter/material.dart';
//
// class CollectFareDialog extends StatelessWidget
// {
//   final String paymentMethod;
//   final double fareAmount;
//
//   CollectFareDialog({required this.paymentMethod, required this.fareAmount});
//
//   @override
//   Widget build(BuildContext context) {
//     return Dialog(
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(12.0),
//       ),
//       backgroundColor: Colors.transparent,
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
//             SizedBox(height: 22.0,),
//
//             Text("Trip Completed (" + rideType.toUpperCase() + ")",  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15.0, fontFamily: "Montserrat"),),
//
//             SizedBox(height: 22.0,),
//
//             Divider(thickness: 4.0,),
//
//             SizedBox(height: 16.0,),
//
//             Text("\u{20B9} ${fareAmount.toStringAsFixed(2)}", style: TextStyle(fontWeight: FontWeight.w600, fontSize: 55.0, fontFamily: "Montserrat"),),
//
//             SizedBox(height: 16.0,),SizedBox(height: 16.0,),
//
//             Padding(
//               padding: EdgeInsets.symmetric(horizontal: 20.0),
//               child: Text("Total trip fare to be charged from passenger.", textAlign: TextAlign.center,),
//             ),
//
//             SizedBox(height: 30.0,),
//
//             Padding(
//               padding: EdgeInsets.symmetric(horizontal: 16.0),
//               child: ElevatedButton(
//                 onPressed: () async
//                 {
//                   //tbd Lehsang - rate the rider.
//                   Navigator.pop(context, "close");
//                   Navigator.pop(context, "close");
//
//                   AssistantMethods.enableHomeTabLiveLocationUpdates();
//                 },
//                 // shape: RoundedRectangleBorder(
//                 //   borderRadius: BorderRadius.circular(5),
//                 // ),
//                 // color: Colors.black,
//                 child: Padding(
//                   padding: EdgeInsets.all(17.0),
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       Text("Collect Cash", style: TextStyle(fontSize: 20.0, fontWeight: FontWeight.bold, color: Colors.white, fontFamily: "Montserrat"),),
//                       Icon(FontAwesomeIcons.rupeeSign, color: Colors.white, size: 20.0,),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//
//             SizedBox(height: 30.0,),
//           ],
//         ),
//       ),
//     );
//   }
// }
