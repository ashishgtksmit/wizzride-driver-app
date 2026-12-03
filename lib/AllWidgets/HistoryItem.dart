// import 'package:wizzridedriverapp/Assistants/assistantMethods.dart';
// import 'package:wizzridedriverapp/Models/history.dart';
// import 'package:flutter/material.dart';
//
// class HistoryItem extends StatelessWidget
// {
//   final History history;
//   HistoryItem({this.history});
//
//
//   @override
//   Widget build(BuildContext context)
//   {
//     return Padding(
//       padding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
//       child: Column(
//         children: [
//           Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//
//               Container(
//                 child: Row(
//                   children: <Widget>[
//
//                     Icon(Icons.trip_origin, size: 20,),
//                     SizedBox(width: 18,),
//                     Expanded(child: Container(child: Text(history.pickup, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 14),))),
//                     SizedBox(width: 5,),
//
//
//                   ],
//                 ),
//               ),
//
//               SizedBox(height: 8,),
//
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Expanded(
//                     child: Row(
//                       mainAxisSize: MainAxisSize.max,
//                       children: <Widget>[
//                         Padding(
//                           padding: const EdgeInsets.all(2.0),
//                           child: Container(color: Colors.black87, height: 15, width: 15,),
//                         ),
//                         SizedBox(width: 18,),
//                         Expanded(child: Container(child: Text(history.dropOff, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 14),))),
//                         SizedBox(width: 5,),
//                       ],
//                     ),
//                   ),
//                   Text('\u{20B9} ${history.fares}', style: TextStyle(fontWeight: FontWeight.w700, fontFamily: 'Montserrat', fontSize: 20, color: Colors.black87),),
//                 ],
//               ),
//
//               SizedBox(height: 15,),
//
//               Text(AssistantMethods.formatTripDate(history.createdAt), style: TextStyle(fontWeight: FontWeight.w600, color: Colors.grey[500]),),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
// }
