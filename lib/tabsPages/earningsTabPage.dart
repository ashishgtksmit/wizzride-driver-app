//
// import 'package:wizzridedriverapp/AllScreens/HistoryScreen.dart';
// import 'package:wizzridedriverapp/AllScreens/mainscreen.dart';
// import 'package:wizzridedriverapp/DataHandler/appData.dart';
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:wizzridedriverapp/configMaps.dart';
//
//
// class EarningsTabPage extends StatefulWidget {
//
//   @override
//   _EarningsTabPageState createState() => _EarningsTabPageState();
// }
//
// class _EarningsTabPageState extends State<EarningsTabPage> {
// double todaysEarnings = 0 ;
//
//
//   @override
//   Widget build(BuildContext context)
//   {
//     if (Provider.of<AppData>(context, listen: false).todaysHistory != null) Provider.of<AppData>(context, listen: false).todaysHistory.clear();
//     Provider.of<AppData>(context, listen: false).tripHistoryDataList.sort((a, b) => b.createdAt.compareTo(a.createdAt));
//     Provider.of<AppData>(context, listen: false).tripHistoryDataList.forEach((element) {
//       DateTime todaysDate = DateTime.now();
//       if (element.createdAt.toString().substring(0, 10) == todaysDate.toString().substring(0, 10))
//       {
//         todaysEarnings = todaysEarnings + double.parse(element.fares);
//         Provider.of<AppData>(context, listen: false).todaysHistory.add(element);
//       }
//     });
//
//
//
//     return WillPopScope(
//       onWillPop: (){
//         Navigator.push(context, MaterialPageRoute(builder: (context) => MainScreen()));
//         return;
//       },
//       child: Column(
//         children: [
//
//           Container(
//             color: Colors.black87,
//             width: double.infinity,
//             child: Padding(
//               padding:  EdgeInsets.symmetric(vertical: 70),
//               child: Column(
//                 children: [
//                   Text('Total Earnings', style: TextStyle(color: Colors.white),),
//                   SizedBox(height: 10,),
//                   Text("\u{20B9} ${Provider.of<AppData>(context, listen: false).earnings}", style: TextStyle(color: Colors.white, fontSize: 50, fontFamily: 'Brand Bold'),)
//                 ],
//               ),
//             ),
//           ),
//
//           TextButton(
//             //padding: EdgeInsets.all(0),
//             onPressed: (){
//               //need to sort the History list by reverse of time of booking
//
//               Provider.of<AppData>(context, listen: false).tripHistoryDataList.sort((a, b) => b.createdAt.compareTo(a.createdAt));
//
//               Navigator.push(context, MaterialPageRoute(builder: (context)=> HistoryScreen()));
//             },
//             child: Padding(
//               padding:  EdgeInsets.only(left: 30, right: 30,  top: 18, bottom: 10),
//               child: Column(
//                 children: [
//                   Row(
//                     children: [
//                       (rideType.toString().toLowerCase() == "bike")
//                       ? Image.asset('images/bike.png', width: 70,)
//                       : (rideType.toString().toLowerCase() == "hatchback")
//                           ? Image.asset('images/wagonR.png', width: 70,)
//                           : (rideType.toString().toLowerCase() == "sedan")
//                           ? Image.asset('images/sedan.png', width: 70,)
//                           : (rideType.toString().toLowerCase() == "suv")
//                           ? Image.asset('images/innova1.png', width: 70,)
//                           :(rideType.toString().toLowerCase() == "muv")
//                           ? Image.asset('images/bolero.png', width: 70,)
//                           : Icon(Icons.local_taxi),
//                       SizedBox(width: 16,),
//                       Text('Total Trips till date', style: TextStyle(fontSize: 16), ),
//                       Expanded(child: Container(child: Text(Provider.of<AppData>(context, listen: false).countTrips.toString(), textAlign: TextAlign.end, style: TextStyle(fontSize: 18),))),
//                     ],
//                   ),
//                   Text("Click to view the detailed History of rides.", style: TextStyle(fontSize: 10, color: Colors.grey),)
//                 ],
//               ),
//             ),
//           ),
//
//           Divider(height: 2.0, thickness: 2.0,),
//
//           TextButton(
//             //padding: EdgeInsets.all(0),
//             onPressed: (){
//               //need to sort the History list by reverse of time of booking
//
//
//
//               Navigator.push(context, MaterialPageRoute(builder: (context)=> HistoryScreen(type: "today")));
//
//             },
//             child: Padding(
//               padding:  EdgeInsets.only(left: 30, right: 30,  top: 18, bottom: 10),
//               child: Column(
//                 children: [
//                   Row(
//                     children: [
//                       Icon(Icons.local_taxi),
//                       SizedBox(width: 16,),
//                       Text("Today's Trips", style: TextStyle(fontSize: 16), ),
//                       Expanded(child: Container(child: Text((Provider.of<AppData>(context, listen: false).todaysHistory.length).toString(), textAlign: TextAlign.end, style: TextStyle(fontSize: 18),))),
//                     ],
//                   ),
//                   Text("Click to view the detailed History of rides.", style: TextStyle(fontSize: 10, color: Colors.grey),)
//                 ],
//               ),
//             ),
//           ),
//
//           Divider(height: 2.0, thickness: 2.0,),
//
//           TextButton(
//             //padding: EdgeInsets.all(0),
//             onPressed: (){
//               //need to sort the History list by reverse of time of booking
//
//
//
//               Navigator.push(context, MaterialPageRoute(builder: (context)=> HistoryScreen(type: "today")));
//
//             },
//             child: Padding(
//               padding:  EdgeInsets.only(left: 30, right: 30,  top: 18, bottom: 10),
//               child: Column(
//                 children: [
//                   Row(
//                     children: [
//                       Icon(Icons.local_taxi),
//                       SizedBox(width: 16,),
//                       Text("Today's Earnings", style: TextStyle(fontSize: 16), ),
//                       Expanded(child: Container(child: Text("\u{20B9} $todaysEarnings", textAlign: TextAlign.end, style: TextStyle(fontSize: 18),))),
//                     ],
//                   ),
//                   Text("Click to view the detailed History of rides.", style: TextStyle(fontSize: 10, color: Colors.grey),)
//                 ],
//               ),
//             ),
//           ),
//
//           Divider(height: 2.0, thickness: 2.0,),
//         ],
//       ),
//     );
//   }
// }
