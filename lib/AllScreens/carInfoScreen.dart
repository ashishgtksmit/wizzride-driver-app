// import 'package:firebase_database/firebase_database.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:lottie/lottie.dart';
// import 'package:wizzridedriverapp/AllScreens/mainscreen.dart';
// import 'package:wizzridedriverapp/AllScreens/registerationScreen.dart';
// import 'package:wizzridedriverapp/WizzShare_Home_Pages/Home_Page_Main.dart';
// import 'package:wizzridedriverapp/configMaps.dart';
// import 'package:wizzridedriverapp/main.dart';
// import 'package:flutter/material.dart';
//
//
// class CarInfoScreen extends StatefulWidget
// {
//   static const String idScreen = "carinfo";
//
//   @override
//   _CarInfoScreenState createState() => _CarInfoScreenState();
// }
//
// class _CarInfoScreenState extends State<CarInfoScreen> {
//   TextEditingController carModelTextEditingController = TextEditingController();
//
//   TextEditingController carNumberTextEditingController = TextEditingController();
//
//   TextEditingController carColorTextEditingController = TextEditingController();
//   TextEditingController modelYearTextEditingController = TextEditingController();
//
//   List<String> carTypesList = ['sharing innova', 'bike', 'hatchback', 'sedan', 'suv', 'muv'];
//
//   String selectedCarCategory = "";
//   bool  nextLetterUpperCase = false;
//   int lengthOfVal = 0;
//   int lengthOfVal1 = 0;
//
//   @override
//   Widget build(BuildContext context)
//   {
//     return Scaffold(
//       body: SafeArea(
//         child: SingleChildScrollView(
//           child: Column(
//             children: [
//               //SizedBox(height: 22.0,),
//               Container(
//                 height: 250,
//                 child: Padding(
//                   padding: const EdgeInsets.all(0.0),
//                   child: Lottie.asset(
//                     'images/carInfoScreen.json',
//                     repeat: true,
//                     reverse: false,
//                     animate: true,
//                   ),
//                 ),
//               ),
//               Padding(
//                 padding: EdgeInsets.fromLTRB(22.0, 0, 22.0, 32.0),
//                 child: Column(
//                   children: [
//                     SizedBox(height: 12.0,),
//                     Text("Your Vehicle Details",
//                         style: GoogleFonts.montserrat(
//                           textStyle: TextStyle( color: Colors.black87, fontSize: 24.0, fontWeight: FontWeight.w600),
//                         ),
//                     ),
//
//                     SizedBox(height: 26.0,),
//                     TextField(
//                       controller: carModelTextEditingController,
//                       textInputAction: TextInputAction.next,
//                       decoration: InputDecoration(
//                         labelText: "Vehicle Type",
//                         labelStyle: GoogleFonts.montserrat(
//                           textStyle: TextStyle(fontSize: 14.0, fontWeight: FontWeight.w500, fontFamily: "Montserrat"),
//                         ),
//                         hintText: "For eg. Toyota Innova OR Maruti WagonR OR Maruti Swift Dzire, etc.",
//                         hintStyle: GoogleFonts.montserrat( textStyle: TextStyle(color: Colors.grey, fontSize: 10.0, fontFamily: "Montserrat"),),
//                       ),
//                       onChanged: (val){
//                         //displayToastMessage(val, context);
//
//                       },
//                       style: TextStyle( fontSize: 15.0),
//                     ),
//
//                     SizedBox(height: 10.0,),
//                     TextField(
//                       textInputAction: TextInputAction.next,
//                       controller: carNumberTextEditingController,
//                       decoration: InputDecoration(
//                         labelText: "Car Registration Number",
//                         labelStyle: GoogleFonts.montserrat(textStyle: TextStyle(fontSize: 14.0, fontWeight: FontWeight.w500, fontFamily: "Montserrat"),),
//                         hintText: "For eg. SK01Z9734 ",
//                         hintStyle: GoogleFonts.montserrat(textStyle: TextStyle(color: Colors.grey, fontSize: 10.0, fontFamily: "Montserrat"),),
//
//                       ),
//                       onChanged: (val){
//                         },
//                       style: TextStyle(fontSize: 15.0),
//                     ),
//
//                     SizedBox(height: 10.0,),
//                     TextField(
//                       textInputAction: TextInputAction.next,
//                       controller: carColorTextEditingController,
//                       decoration: InputDecoration(
//                         labelText: "Vehicle Color",
//                         labelStyle: GoogleFonts.montserrat(textStyle: TextStyle(fontSize: 14.0, fontWeight: FontWeight.w500, fontFamily: "Montserrat"),),
//                         hintText: "For eg. White ",
//                         hintStyle: GoogleFonts.montserrat(textStyle: TextStyle(color: Colors.grey, fontSize: 10.0, fontFamily: "Montserrat"),),
//
//                       ),
//                       onChanged: (val){
//                         //displayToastMessage(val, context);
//
//                       },
//                       style: TextStyle(fontSize: 15.0),
//                     ),
//                     SizedBox(height: 10.0,),
//                     TextField(
//                       textInputAction: TextInputAction.next,
//                       controller: modelYearTextEditingController,
//                       decoration: InputDecoration(
//                         labelText: "Model Year",
//                         labelStyle: GoogleFonts.montserrat(
//                           textStyle: TextStyle(fontSize: 14.0, fontWeight: FontWeight.w500, fontFamily: "Montserrat"),
//                         ),
//                         hintText: "For eg. 2021 ",
//                         hintStyle: GoogleFonts.montserrat(textStyle: TextStyle(color: Colors.grey, fontSize: 10.0, fontFamily: "Montserrat"),),
//
//                       ),
//                       style: TextStyle(fontSize: 15.0),
//                     ),
//
//                     SizedBox(height: 26.0,),
//
//                     Column(
//                       children: [
//                         Text("Vehicle Category : ",
//                           style: GoogleFonts.montserrat(
//                             textStyle: TextStyle( fontFamily: "Montserrat", fontSize: 14.0, fontWeight: FontWeight.w700),
//                           ),
//                         ),
//                         SizedBox(height: 10),
//                         DropdownButton(
//                           //dropdownColor: Colors.black,
//                           iconSize: 40,
//                           hint: Text('Select Category',
//                             style: GoogleFonts.montserrat(
//                               textStyle: TextStyle( fontFamily: "Montserrat", color: Colors.black87, fontSize: 12.0),
//                             ),
//                           ),
//                           //style: TextStyle(color: Colors.white),
//                           value: selectedCarCategory,
//                           onChanged: (newValue) {
//                             if (newValue != null) {
//                               setState(() {
//                                 selectedCarCategory = newValue;
//                               });
//                             }
//                           },
//                           items: carTypesList.map((car) {
//                             return DropdownMenuItem(
//                               child: Padding(
//                                 padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
//                                 child: Row(
//                                   children: [
//                                     Image.asset("${
//                                 car.toLowerCase().contains("sharing innova")
//                                         ?'images/innova1.png'
//                                         : car.toLowerCase().contains("bike")
//                                         ?'images/bike.png'
//                                         : car.toLowerCase().contains("hatchback")
//                                         ?'images/wagonR.png'
//                                         : car.toLowerCase().contains("sedan")
//                                         ?'images/sedan.png'
//                                         : car.toLowerCase().contains("suv")
//                                         ?'images/innova1.png'
//                                         : car.toLowerCase().contains("muv")
//                                         ? 'images/bolero.png'
//                                         : Text("")
//                                   }",
//                                     width: 40,
//                                     ),
//                                     SizedBox(width: 20),
//                                     new Text(car.toUpperCase(),
//                                       style: GoogleFonts.montserrat(textStyle: TextStyle( fontFamily: "Montserrat", color: Colors.black87, fontSize: 14.0, fontWeight: FontWeight.w500),),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                               value: car,
//                             );
//                           }).toList(),
//                         ),
//                       ],
//                     ),
//
//                     SizedBox(height: 42.0,),
//
//                     Padding(
//                       padding: EdgeInsets.symmetric(horizontal: 16.0),
//                       child: ElevatedButton(
//                         // shape: RoundedRectangleBorder(
//                         //   borderRadius: BorderRadius.circular(5),
//                         // ),
//                         onPressed: ()
//                         async {
//                           if(carModelTextEditingController.text.isEmpty)
//                           {
//                             displayToastMessage("Please enter the Vehicle Type.", context);
//                           }
//                           else if(carNumberTextEditingController.text.isEmpty)
//                           {
//                             displayToastMessage("Please enter the Vehicle Registration Number.", context);
//                           }
//                           else if(carColorTextEditingController.text.isEmpty)
//                           {
//                             displayToastMessage("Please enter the Vehicle Color.", context);
//                           }
//                           else if(modelYearTextEditingController.text.isEmpty)
//                           {
//                             displayToastMessage("Please enter the Vehicle Model Year.", context);
//                           }
//                           else if(selectedCarCategory == "")
//                           {
//                             displayToastMessage("Please choose a Vehicle Category.", context);
//                           }
//                           else
//                           {
//                             bool resp = await saveDriverCarInfo(context);
//
//                             if (resp == true) {
//                               //saving the admin approval by default as 'N'. The admin will have to approve this rider as 'Y'.
//                               driversRef.child(currentfirebaseUser!.uid).child("adminApproved").set("N");
//
//                               driversRef.child(currentfirebaseUser!.uid).once().then((DatabaseEvent event) {
//                                 for (final child in event.snapshot.children) {
//                                   final data = child.value as Map<dynamic, dynamic>;
//                                   if (data["type"] == "reserved")
//                                   {
//                                     driverType = "reserved";
//                                     Navigator.pushNamedAndRemoveUntil(context, MainScreen.idScreen, (route) => false);
//                                   }
//                                   else {
//                                     driverType = "shared";
//                                     CarNo = carNumberTextEditingController.text.toUpperCase().trim();
//                                     print("kkkkkk:: ${currentfirebaseUser!.uid}");
//                                     Navigator.push(context, MaterialPageRoute(builder: (context) => HomePageMain()));
//                                   }
//                                 }
//
//
//                               });
//                             }
//                           }
//                         },
//                         //color: Colors.black,
//                         child: Container(
//                           width: double.infinity,
//                           alignment: Alignment.center,
//                           child: Padding(
//                             padding: EdgeInsets.all(17.0),
//                             child: Text("Proceed", style: TextStyle(fontSize: 20.0, fontWeight: FontWeight.bold, color: Colors.white),),
//                           ),
//                         ),
//                       ),
//                     ),
//
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Future<bool> saveDriverCarInfo(context)
//   async {
//     String userId = currentfirebaseUser!.uid;
//
//     Map carInfoMap =
//     {
//       "car_color": carColorTextEditingController.text,
//       "car_number": carNumberTextEditingController.text,
//       "car_model": carModelTextEditingController.text,
//       "car_year": modelYearTextEditingController.text,
//       "type": selectedCarCategory,
//     };
//
//     await driversRef.child(userId).child("car_details").set(carInfoMap);
//     if (selectedCarCategory.toLowerCase().contains("sharing"))
//       {
//         driversRef.child(userId).child("type").set("shared");
//       }
//     else driversRef.child(userId).child("type").set("reserved");
//
//     return true;
//   }
// }
