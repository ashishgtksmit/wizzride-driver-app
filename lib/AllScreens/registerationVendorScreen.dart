// import 'package:flutter/cupertino.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:lottie/lottie.dart';
// import 'package:shimmer/shimmer.dart';
// import 'package:wizzridedriverapp/AllScreens/carInfoScreen.dart';
// import 'package:wizzridedriverapp/AllScreens/registerationScreen.dart';
// import 'package:wizzridedriverapp/Vendor_Pages/Vendor_Home_Page.dart';
// import 'package:wizzridedriverapp/configMaps.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';
// import 'package:fluttertoast/fluttertoast.dart';
// import 'package:wizzridedriverapp/AllScreens/loginScreen.dart';
// import 'package:wizzridedriverapp/AllScreens/mainscreen.dart';
// import 'package:wizzridedriverapp/AllWidgets/progressDialog.dart';
// import 'package:wizzridedriverapp/main.dart';
//
//
// class RegisterationVendorScreen extends StatefulWidget
// {
//   static const String idScreen = "registerVendor";
//
//   @override
//   _RegisterationVendorScreenState createState() => _RegisterationVendorScreenState();
// }
//
// class _RegisterationVendorScreenState extends State<RegisterationVendorScreen> {
//   TextEditingController nameTextEditingController = TextEditingController();
//
//   TextEditingController emailTextEditingController = TextEditingController();
//
//   TextEditingController phoneTextEditingController = TextEditingController();
//
//   TextEditingController passwordTextEditingController = TextEditingController();
//
//   int lengthOfVal = 0;
//
//   bool nextLetterUpperCase = true;
//
//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: () {
//         FocusScopeNode currentFocus = FocusScope.of(context);
//
//         if (!currentFocus.hasPrimaryFocus) {
//           currentFocus.unfocus();
//         }
//       },
//       child: Scaffold(
//         backgroundColor: Colors.white,
//         appBar: AppBar(
//           centerTitle: true,
//           title: Text("Vendor Partner",
//               textScaleFactor: 0.9,
//             style: GoogleFonts.montserrat(
//               textStyle: TextStyle(
//                 fontWeight: FontWeight.w400,
//                 color: Colors.black87,
//               ),
//             ),
//           ),
//           backgroundColor: Colors.transparent,
//           shadowColor: Colors.transparent,
//           leading: IconButton(
//             icon: Icon(Icons.arrow_back, color: Colors.black87,),
//             onPressed: (){
//               Navigator.pushNamedAndRemoveUntil(context, LoginScreen.idScreen, (route) => false);
//             },
//           ),
//         ),
//         body: SingleChildScrollView(
//           child: Padding(
//             padding: EdgeInsets.only(left: 30, right: 30),
//             child: Column(
//               children: [
//                 SizedBox(height: 30.0,),
//                 Container(
//                   width: MediaQuery.of(context).size.width - 100,
//                   child: Lottie.asset(
//                     'images/handshake.json',
//                     repeat: true,
//                     reverse: true,
//                     animate: true,
//                   ),
//                 ),
//
//                 SizedBox(height: 30.0,),
//
//
//                 Padding(
//                   padding: EdgeInsets.all(20.0),
//                   child: Column(
//                     children: [
//
//                       SizedBox(height: 1.0,),
//                       TextField(
//                         textInputAction: TextInputAction.next,
//                         controller: nameTextEditingController,
//                         keyboardType: TextInputType.text,
//                         decoration: InputDecoration(
//                           enabledBorder: UnderlineInputBorder(
//                             borderSide: BorderSide(color: Colors.black87),
//                           ),
//                           focusedBorder: UnderlineInputBorder(
//                             borderSide: BorderSide(color: Colors.black87),
//                           ),
//                           labelText: "Full Name",
//                           labelStyle: GoogleFonts.montserrat(
//                             textStyle: TextStyle(
//                               color: Colors.black87,
//                               fontSize: 12.0,
//                             ),
//                           ),
//                         ),
//                         onChanged: (val){
//
//                         },
//                         style: GoogleFonts.montserrat(
//                           textStyle: TextStyle(
//                             color: Colors.black87,
//                             fontSize: 14.0,
//                           ),
//                         ),
//                       ),
//
//                       SizedBox(height: 1.0,),
//                       TextField(
//                         textInputAction: TextInputAction.next,
//                         controller: emailTextEditingController,
//                         keyboardType: TextInputType.emailAddress,
//                         decoration: InputDecoration(
//                           enabledBorder: UnderlineInputBorder(
//                             borderSide: BorderSide(color: Colors.black87),
//                           ),
//                           focusedBorder: UnderlineInputBorder(
//                             borderSide: BorderSide(color: Colors.black87),
//                           ),
//                           labelText: "Email",
//                           labelStyle: GoogleFonts.montserrat(
//                             textStyle: TextStyle(
//                               color: Colors.black87,
//                               fontSize: 12.0,
//                             ),
//                           ),
//                         ),
//                         style: GoogleFonts.montserrat(
//                           textStyle: TextStyle(
//                             color: Colors.black87,
//                             fontSize: 14.0,
//                           ),
//                         ),
//                       ),
//
//                       SizedBox(height: 1.0,),
//                       TextField(
//                         textInputAction: TextInputAction.next,
//                         controller: phoneTextEditingController,
//                         keyboardType: TextInputType.phone,
//                         decoration: InputDecoration(
//                           enabledBorder: UnderlineInputBorder(
//                             borderSide: BorderSide(color: Colors.black87),
//                           ),
//                           focusedBorder: UnderlineInputBorder(
//                             borderSide: BorderSide(color: Colors.black87),
//                           ),
//                           labelText: "Phone",
//                           labelStyle: GoogleFonts.montserrat(
//                             textStyle: TextStyle(
//                               color: Colors.black87,
//                               fontSize: 12,
//                             ),
//                           ),
//                         ),
//                         style: GoogleFonts.montserrat(
//                           textStyle: TextStyle(
//                             color: Colors.black87,
//                             fontSize: 14.0,
//                           ),
//                         ),
//                       ),
//
//                       SizedBox(height: 1.0,),
//                       TextField(
//                         textInputAction: TextInputAction.next,
//                         controller: passwordTextEditingController,
//                         obscureText: true,
//                         decoration: InputDecoration(
//                           enabledBorder: UnderlineInputBorder(
//                             borderSide: BorderSide(color: Colors.black87),
//                           ),
//                           focusedBorder: UnderlineInputBorder(
//                             borderSide: BorderSide(color: Colors.black87),
//                           ),
//                           labelText: "Password",
//                           labelStyle: GoogleFonts.montserrat(
//                             textStyle: TextStyle(
//                               color: Colors.black87,
//                               fontSize: 12,
//                             ),
//                           ),
//                         ),
//                         style: GoogleFonts.montserrat(
//                           textStyle: TextStyle(
//                             color: Colors.black87,
//                             fontSize: 14.0,
//                           ),
//                         ),
//                       ),
//
//                       SizedBox(height: 50.0,),
//
//
//                       ButtonTheme(
//                         height: 45,
//                         padding: EdgeInsets.all(0),
//                         child: MaterialButton(
//                           // elevation: 10,
//                           onPressed: () {
//                             if(nameTextEditingController.text.length < 3)
//                             {
//                               displayToastMessage("Name must be at least 3 Characters.", context);
//                             }
//                             else if(!emailTextEditingController.text.contains("@"))
//                             {
//                               displayToastMessage("Email address is not Valid.", context);
//                             }
//                             else if(phoneTextEditingController.text.isEmpty)
//                             {
//                               displayToastMessage("Phone Number is mandatory.", context);
//                             }
//                             else if(passwordTextEditingController.text.length < 6)
//                             {
//                               displayToastMessage("Password must be at least 6 Characters.", context);
//                             }
//                             else
//                             {
//                               registerNewVendor(context);
//                             }
//                           },
//                           shape: RoundedRectangleBorder(
//                               borderRadius: BorderRadius.circular(5.0)),
//                           padding: EdgeInsets.all(0.0),
//                           child: Ink(
//                             decoration: BoxDecoration(
//                                 gradient: LinearGradient(
//                                   colors: [Colors.deepPurple, Colors.pink],
//                                   begin: Alignment.centerLeft,
//                                   end: Alignment.centerRight,
//                                 ),
//                                 borderRadius: BorderRadius.circular(5.0)
//                             ),
//                             child: Shimmer.fromColors(
//                               period: Duration(seconds: 2),
//                               baseColor: Colors.white,
//                               //baseColor: Colors.grey[300],
//                               highlightColor: Colors.grey[800]!,
//                               child: Container(
//                                 constraints: BoxConstraints(
//                                     maxWidth: 300.0, minHeight: 50.0),
//                                 alignment: Alignment.center,
//                                 child: Text(
//                                   "Create Account",
//                                   textAlign: TextAlign.center,
//                                   style: TextStyle(
//                                       color: Colors.white
//                                   ),
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ),
//
//
//                       ),
//
//                     ],
//                   ),
//                 ),
//
//                 TextButton(
//                   onPressed: ()
//                   {
//                     Navigator.pushNamedAndRemoveUntil(context, LoginScreen.idScreen, (route) => false);
//                   },
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       Text(
//                         "Already have an Account? ",
//                         style: GoogleFonts.montserrat(
//                           textStyle: TextStyle(
//                             color: Colors.black87,
//                             fontSize: 12.0,
//                           ),
//                         ),
//                       ),
//                       Text(
//                         "LogIn ",
//                         style: GoogleFonts.montserrat(
//                           textStyle: TextStyle(
//                             color: Colors.red,
//                             fontSize: 12.0,
//                           ),
//                         ),
//                       ),
//
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
//
//   void registerNewVendor(BuildContext context) async
//   {
//     showDialog(
//         context: context,
//         barrierDismissible: false,
//         builder: (BuildContext context)
//         {
//           return ProgressDialog(message: "Registering, Please wait...",);
//         }
//     );
//
//     final User? firebaseUser = (await _firebaseAuth.createUserWithEmailAndPassword(email: emailTextEditingController.text,
//         password: passwordTextEditingController.text).catchError((errMsg){
//       Navigator.pop(context);
//       displayToastMessage("Error: " + errMsg.toString(), context);
//     })).user;
//
//     if(firebaseUser != null) //user created
//     {
//       //save user info to database
//       Map userDataMap = {
//         "name": nameTextEditingController.text.trim(),
//         "email": emailTextEditingController.text.trim(),
//         "phone": phoneTextEditingController.text.trim(),
//         "type" : "vendor",
//       };
//
//
//       driversRef.child(firebaseUser.uid).set(userDataMap);
//
//       currentfirebaseUser = firebaseUser;
//       print("kkkkkj:: ${currentfirebaseUser!.uid}");
//       driverType = "vendor";
//
//       displayToastMessage("Congratulations, your account has been created.", context);
//
//       Navigator.pushNamedAndRemoveUntil(context, VendorHomePageMain.idScreen, (route) => false);
//     }
//     else
//     {
//       Navigator.pop(context);
//       //error occured - display error msg
//       displayToastMessage("New user account has not been Created.", context);
//     }
//   }
// }
//
