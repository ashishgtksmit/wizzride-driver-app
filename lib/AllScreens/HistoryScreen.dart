// import 'package:wizzridedriverapp/AllWidgets/HistoryItem.dart';
// import 'package:wizzridedriverapp/DataHandler/appData.dart';
// import 'package:wizzridedriverapp/Models/history.dart';
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
//
// class HistoryScreen extends StatefulWidget {
//
//   final String type;
//
//   HistoryScreen({required this.type});
//
//   @override
//   _HistoryScreenState createState() => _HistoryScreenState();
// }
//
// class _HistoryScreenState extends State<HistoryScreen> {
//
//
//   @override
//   Widget build(BuildContext context) {
//
//     //print("ddddddd:::: ${Provider.of<AppData>(context, listen: false).tripHistoryDataList.length}");
//
//     if (widget.type == "today")
//       {
//         return Scaffold(
//
//           appBar: AppBar(
//             title: Text("Today's Trips"),
//             backgroundColor: Colors.black87,
//             centerTitle: true,
//           ),
//
//           body: (Provider.of<AppData>(context, listen: false).todaysHistory.length > 0)
//             ?ListView.separated(
//             padding: EdgeInsets.all(0),
//             itemBuilder: (context, index)
//             {
//               return HistoryItem(
//                 history: Provider.of<AppData>(context, listen: false).todaysHistory[index],
//               );
//             },
//             separatorBuilder: (BuildContext context, int index) => Divider(thickness: 2.0, height: 2.0,),
//             itemCount: Provider.of<AppData>(context, listen: false).todaysHistory.length,
//             physics: ClampingScrollPhysics(),
//             shrinkWrap: true,
//           )
//           : Center(
//             child: Text("No trips for today.",
//               style: TextStyle(
//                 fontSize: 30,
//                 fontWeight: FontWeight.w700,
//                 fontFamily: "Montserrat"
//               ),
//
//             ),
//           ),
//
//         );
//       }
//     else
//       return Scaffold(
//
//       appBar: AppBar(
//         title: Text('Trip History'),
//         backgroundColor: Colors.black87,
//         centerTitle: true,
//       ),
//
//       body: ListView.separated(
//         padding: EdgeInsets.all(0),
//         itemBuilder: (context, index)
//         {
//           if (Provider.of<AppData>(context, listen: false).tripHistoryDataList[index].pickup == null)
//             {
//               print("fffffff:::: ${Provider.of<AppData>(context, listen: false).tripHistoryDataList}");
//             }
//           return HistoryItem(
//             history: Provider.of<AppData>(context, listen: false).tripHistoryDataList[index],
//           );
//         },
//         separatorBuilder: (BuildContext context, int index) => Divider(thickness: 2.0, height: 2.0,),
//         itemCount: Provider.of<AppData>(context, listen: false).tripHistoryDataList.length,
//         physics: ClampingScrollPhysics(),
//         shrinkWrap: true,
//       ),
//
//     );
//   }
// }
