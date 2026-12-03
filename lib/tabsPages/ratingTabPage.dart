// import 'package:wizzridedriverapp/configMaps.dart';
// import 'package:flutter/material.dart';
// import 'package:smooth_star_rating/smooth_star_rating.dart';
//
// class RatingTabPage extends StatefulWidget {
//   @override
//   _RatingTabPageState createState() => _RatingTabPageState();
// }
//
// class _RatingTabPageState extends State<RatingTabPage> {
//   @override
//   Widget build(BuildContext context)
//   {
//     return Scaffold(
//       body: Stack(
//         alignment: Alignment.bottomCenter,
//         children : [
//           Center(
//             child: Container(
//               margin: EdgeInsets.all(5.0),
//               width: double.infinity,
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   SizedBox(height: 22.0,),
//
//                   Text(
//                     "Driver Rating",
//                     style: TextStyle(fontWeight: FontWeight.w700, fontSize: 25.0, fontFamily: "Montserrat", color: Colors.black87),
//                   ),
//
//                   SizedBox(height: 22.0,),
//
//
//                   SizedBox(height: 16.0,),
//
//                   SmoothStarRating(
//                     rating: starCounter,
//                     color: Colors.amberAccent,
//                     borderColor: Colors.amberAccent,
//                     allowHalfRating: true,
//                     starCount: 5,
//                     size: 45,
//                     isReadOnly: true,
//                   ),
//
//
//                   SizedBox(height: 14.0,),
//
//                   Text("$starCounter out of 5", style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18.0, fontFamily: "Montserrat", color: Colors.black54),),
//                   SizedBox(height: 14.0,),
//
//                   Text(title, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 30.0, fontFamily: "Montserrat", color: Colors.green),),
//
//                   SizedBox(height: 26.0,),
//                 ],
//               ),
//             ),
//           ),
//           Padding(
//             padding: const EdgeInsets.only(left: 16.0, right: 16, bottom: 16),
//             child: Text("* Eligibility for bonus & reward programmes as per rating",
//               style: TextStyle(fontWeight: FontWeight.w500, fontSize: 12.0, fontFamily: "Montserrat", color: Colors.black87),
//             ),
//           ),
//         ]
//
//       ),
//     );
//   }
// }
