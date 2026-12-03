// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:wizzridedriverapp/Assistants/requestAssistant.dart';
// import 'package:wizzridedriverapp/DataHandler/appData.dart';
// import 'package:wizzridedriverapp/Models/address.dart';
// import 'package:wizzridedriverapp/Models/placePredications.dart';
// import 'package:wizzridedriverapp/configMaps.dart';
//
// class SearchScreen extends StatefulWidget {
//   @override
//   _SearchScreenState createState() => _SearchScreenState();
// }
//
// class _SearchScreenState extends State<SearchScreen> {
//
//   TextEditingController pickUpTextEditingController = TextEditingController();
//   TextEditingController dropOffTextEditingController = TextEditingController();
//   List<PlacePredictions> placePredictionList = [];
//
//   var visible = null;
//
//
//   @override
//   Widget build(BuildContext context) {
//
//     String placeAddress = Provider.of<AppData>(context).pickUpLocation.placeName ?? '';
//     pickUpTextEditingController.text = placeAddress;
//
//
//
//     return Scaffold(
//       body: SingleChildScrollView(
//         child: Column(
//           children: [
//             Container(
//               height: 215,
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.black,
//                     blurRadius: 6,
//                     spreadRadius: 0.5,
//                     offset: Offset(0.7, 0.7),
//                   ),
//                 ],
//               ),
//
//               child: Padding(
//                 padding: EdgeInsets.only(left: 25, right: 25, top: 40, bottom: 25),
//                 child: Column(
//                   children: [
//                     SizedBox(
//                       height: 5,
//                     ),
//                     Stack(
//                       alignment: Alignment.topLeft,
//                       children: [
//                         GestureDetector(
//                           child: Icon(
//                             Icons.arrow_back,
//                           ),
//                           onTap: (){
//                             Navigator.pop(context);
//                           },
//                         ),
//                         Center(
//                           child: Text('Set Drop Off',
//                           style: TextStyle(
//                             fontSize: 18,
//                             fontFamily: 'Montserrat',
//                             fontWeight: FontWeight.w900,
//                           ),
//                           ),
//                         ),
//                       ],
//                     ),
//                     SizedBox(height: 16,),
//                     Row(
//                       children: [
//                         Image.asset('images/swap.png',
//                           height: 16,
//                           width: 16,
//                         ),
//                         SizedBox(width: 18,),
//                         Expanded(
//                             child: Container(
//                               decoration: BoxDecoration(
//                                 color: Colors.grey[400],
//                                 borderRadius: BorderRadius.circular(5),
//                               ),
//                               child: Padding(
//                                 padding: EdgeInsets.all(3),
//                                 child: TextField(
//                                   controller: pickUpTextEditingController,
//                                   decoration: InputDecoration(
//                                     hintText: "Pick Up Location",
//                                     border: InputBorder.none,
//                                     isDense: true,
//                                     contentPadding: EdgeInsets.only(left: 11, top: 8, bottom: 8),
//                                   ),
//                                 ),
//                               ),
//                             ),
//                         ),
//                       ],
//                     ),
//
//                     SizedBox(height: 10,),
//                     Row(
//                       children: [
//                         Image.asset('images/swap.png',
//                           height: 16,
//                           width: 16,
//                         ),
//                         SizedBox(width: 18,),
//                         Expanded(
//                           child: Container(
//                             decoration: BoxDecoration(
//                               borderRadius: BorderRadius.circular(5),
//                               color: Colors.grey[400],
//                             ),
//                             child: Padding(
//                               padding: EdgeInsets.all(3),
//                               child: TextField(
//                                 onChanged: (val)
//                                 {
//
//                                     print("ON CHANGED ::: $val");
//                                     findPlace(val);
//
//
//
//                                 },
//                                 controller: dropOffTextEditingController,
//                                 decoration: InputDecoration(
//                                   hintText: "Where To ?",
//                                   border: InputBorder.none,
//                                   isDense: true,
//                                   contentPadding: EdgeInsets.only(left: 11, top: 8, bottom: 8),
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),
//
//             ),
//             (visible == "Loading")
//             ? Stack(
//               children: [
//                 LinearProgressIndicator(
//                   minHeight: 3,
//                   backgroundColor: Colors.white,
//                   //value: 0.2,
//                   //valueColor: AlwaysStoppedAnimation<Color>(Colors.black),
//                 ),
//                 (placePredictionList.length > 0)
//                     ? Padding (
//                   padding: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
//                   child: ListView.separated(
//                     padding: EdgeInsets.all(0.0),
//                     itemBuilder: (context, index)
//                     {
//                       if(PredictionTile(placePredictions: placePredictionList[index]) == null) {
//                         print('THIS IS HAPPENING');
//                       }
//                       return PredictionTile(placePredictions: placePredictionList[index]);
//                     },
//                     separatorBuilder: (BuildContext context, int index) => Divider(),
//                     itemCount: placePredictionList.length,
//                     shrinkWrap: true,
//                     physics: ClampingScrollPhysics(),
//
//                   ),
//                 )
//                     : Container(color: Colors.green,),
//               ],
//             )
//             : (placePredictionList.length > 0)
//                 ? Padding (
//               padding: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
//               child: ListView.separated(
//                 padding: EdgeInsets.all(0.0),
//                 itemBuilder: (context, index)
//                 {
//                   print("CHECK :::  ${placePredictionList.length} ");
//                   print("CHECK :::  ${placePredictionList[index].main_text} ");
//                   print("CHECK :::  ${placePredictionList[index].secondary_text} ");
//                   print(PredictionTile(
//                       placePredictions: placePredictionList[index]));
//
//                     return PredictionTile(placePredictions: placePredictionList[index]);
//
//                 },
//                 separatorBuilder: (BuildContext context, int index) => Divider(),
//                 itemCount: placePredictionList.length,
//                 shrinkWrap: true,
//                 physics: ClampingScrollPhysics(),
//
//               ),
//             )
//                 : Container(color: Colors.green,),
//
//           ],
//         ),
//       ),
//     );
//   }
//
//   void findPlace(String placeName) async {
//     if (placeName.length > 1) {
//       if (visible != "Loading")
//         {
//           setState(() {
//             visible = "Loading";
//           });
//         }
//
//
//       String autoCompleteUrl = "https://maps.googleapis.com/maps/api/place/autocomplete/json?input=$placeName&key=$mapKey&sessiontoken=1234567890&components=country:in";
//
//       var res = await RequestAssistant.getRequest(autoCompleteUrl);
//       setState(() {
//         visible = null;
//       });
//       if(res == "failed")
//         {
//             return;
//         }
//       if (res["status"] == "OK")
//         {
//           var predictions = res["predictions"];
//
//           var placesList = (predictions as List).map((e) => PlacePredictions.fromJson(e)).toList();
//
//           setState(() {
//             placePredictionList = [];
//             placePredictionList = placesList;
//           });
//         }
//     }
//   }
// }
//
// class PredictionTile extends StatelessWidget {
//
//   final PlacePredictions placePredictions;
//
//   PredictionTile({Key? key, required this.placePredictions}) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return TextButton(
//       //padding: EdgeInsets.all(0.0),
//       onPressed: (){
//         getPlaceAddressDetails(placePredictions.place_id, context);
//       },
//       child: Container(
//         child: Column(
//           children: [
//             SizedBox(height: 10,),
//             Row(
//               children: [
//                 Icon(Icons.add_location),
//                 SizedBox(width: 14,),
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(placePredictions.main_text,
//                         overflow: TextOverflow.ellipsis,
//                         style: TextStyle(
//                           fontSize: 16,
//                         ),
//                       ),
//                       SizedBox(height: 3.0,),
//                       (placePredictions.secondary_text != null)
//                       ?Text(placePredictions.secondary_text,
//                         overflow: TextOverflow.ellipsis,
//                         style: TextStyle(
//                           fontSize: 12,
//                           color: Colors.grey,
//                         ),
//                       )
//                           : Text(" "),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ]
//
//         ),
//       ),
//     );
//   }
//
//   void getPlaceAddressDetails(String placeId, context) async{
//
//     String placeDetailsUri = "https://maps.googleapis.com/maps/api/place/details/json?place_id=$placeId&key=$mapKey";
//
//     var res = await RequestAssistant.getRequest(placeDetailsUri);
//
//     //Navigator.pop(context);
//
//     if(res == 'failed'){
//       return;
//     }
//     if (res["status"] == "OK")
//       {
//         Address address = Address();
//         address.placeName = res["result"]["name"];
//         address.placeId = placeId;
//         address.latitude = res["result"]["geometry"]["location"]["lat"];
//         address.longitude = res["result"]["geometry"]["location"]["lng"];
//
//
//         Provider.of<AppData>(context, listen: false).updateDropOffLocationAddress(address);
//
//         print('This is the Drop Off Location ::');
//         print(address.placeName);
//         print(address.latitude);
//         print(address.longitude);
//
//         Navigator.pop(context, "obtainDirection");
//       }
//   }
// }
