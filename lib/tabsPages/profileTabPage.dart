// import 'dart:convert';
// import 'dart:io';
//
// //import 'package:image_picker/image_picker.dart';
// import 'package:smooth_star_rating/smooth_star_rating.dart';
// import 'package:wizzridedriverapp/AllScreens/loginScreen.dart';
// import 'package:wizzridedriverapp/configMaps.dart';
// import 'package:wizzridedriverapp/main.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_geofire/flutter_geofire.dart';
//
// class ProfileTabPage extends StatefulWidget {
//
//   @override
//   _ProfileTabPageState createState() => _ProfileTabPageState();
// }
//
// class _ProfileTabPageState extends State<ProfileTabPage> {
//   File _image;
//
//   Future<File> imageFile;
//   Image imageFromPreferences;
//
//
//
//
//   static final String uploadEndPoint =
//       'https://www.wizzride.com/app/api/getSrcDestPickDrop.php';
//   String status = '';
//   String base64Image;
//   File tmpFile;
//   String errMessage = 'Error Uploading Image';
//   var visible = null;
//
//
//   Future chooseImage() async {
//     File image;
//     //PickedFile pickedFile = await ImagePicker().getImage(source: ImageSource.gallery, imageQuality: 10,);
//     // print('tttt : $pickedFile');
//     // if (pickedFile != null) {
//     //   image = File(pickedFile.path);
//     // } else {
//     //   print('No image selected.');
//     // }
//
//     tmpFile = image;
//     base64Image = base64Encode(tmpFile.readAsBytesSync());
//     startUpload();
//
//     setState(() {
//
//     });
//   }
//
//   startUpload() {
//     print('uu1');
//     //setStatus('Uploading Image...');
//     if (null == tmpFile) {
//       //setStatus(errMessage);
//       print('pressing upload without new picture');
//       return;
//     }
//     String fileName = tmpFile.path.split('/').last;
//     upload(fileName);
//   }
//   upload(String fileName) async {
//     print('uu2');
//     setState(() {
//       visible = 'PLEASE WAIT';
//     });
//
//     print('DATA FOR WALLET UPDATE : 2');
//
//
//     print('this is the upload data uploadEndPoint : $uploadEndPoint');
//     print('base64Image : $base64Image');
//     print('this is the upload data fileName : $fileName');
//
//     var url = Uri.parse('https://www.wizzride.com/app/api/getSrcDestPickDrop.php');
//
//     //Store all data with Param Name.
//     // var data = {
//     //   "page": "profilepageupload",
//     //   "name": fileName,
//     //   "image" : base64Image,
//     //   "APPID": globals.userProfile['phone']
//     // };
//
//
//
//
//
//     // print('DATA FOR WALLET UPDATE : ${data}');
//     // // Starting Web API Call.
//     // var response = await http.post(url, body: json.encode(data));
//     // print('CHECK RESPONSE 2: ${response.body}');
//     // // Getting Server response into variable.
//     // var message = jsonDecode(response.body);
//
//     // status = response.body;
//     // if(message != null)
//     // {
//     //   print('this is the response : $message');
//     //   globals.userProfile = {
//     //     "name": globals.userProfile['name'],
//     //     "picture": {
//     //       "data": {
//     //         "height": 960,
//     //         "is_silhouette": false,
//     //         "url": message,
//     //         "width": 960
//     //       }
//     //     },
//     //     "gender": globals.userProfile['gender'],
//     //     "email": globals.userProfile['email'],
//     //     "id": 'Logedin',
//     //     "phone": globals.userProfile['phone'],
//     //     "referCode": globals.userProfile['referCode'],
//     //     "referrerCode": globals.userProfile['referrerCode'],
//     //     "refBalance": globals.userProfile['refBalance'],
//     //     "refEarningsITD": globals.userProfile['refEarningsITD'],
//     //   };
//     //
//     //   SharedPreferences prefs = await SharedPreferences.getInstance();
//     //   prefs.setString('profilePic', message);
//     //
//     //
//     // }
//     setState(() {
//       visible = null;
//     });
//
//   }
//
//   showImage() {
//     if (visible == 'PLEASE WAIT')
//     {
//       return Container(
//         alignment: Alignment.center,
//         child: GestureDetector(
//           onTap: (){
//             //chooseImage();
//           },
//           child: Stack(
//               alignment: Alignment.center,
//               children: [
//                 Container(
//                   decoration: BoxDecoration(
//                     color: Colors.white,
//                     shape: BoxShape.circle,
//                     boxShadow: [BoxShadow(blurRadius: 5, color: Colors.grey[700], spreadRadius: 5)],
//                   ),
//                   child: CircleAvatar(
//                     radius: 32,
//                     backgroundColor: Colors.teal,
//                     child: CircleAvatar(
//                       radius: 31,
//                       backgroundColor: Colors.grey[600],
//                       child: (base64Image == null)
//                           ? CircleAvatar(
//                           radius: 30,
//                           backgroundImage: AssetImage(
//                             'images/profilepic_male.png',
//                           ))
//                           : CircleAvatar(
//                           radius: 30,
//                           backgroundImage: NetworkImage(
//                             base64Image,
//                           )),
//                     ),
//                   ),
//                 ),
//                 CircleAvatar(
//                   radius: 30,
//                   backgroundColor: Colors.black.withOpacity(0.6),
//
//                 ),
//                 Column(
//                   children: [
//                     SizedBox(height: 30,),
//                     Text('Saving your Profile Image..',
//                       textScaleFactor: 0.9,
//                       style: TextStyle(color: Colors.white, fontFamily: 'Montserrat', fontWeight: FontWeight.w600),
//                     ),
//                     SizedBox(height: 30,),
//                     SizedBox(
//                       height: 20,
//                       width: 20,
//                       child: CircularProgressIndicator(
//                         strokeWidth: 2,
//                         valueColor:AlwaysStoppedAnimation<Color>(Colors.white),),
//                     ),
//                   ],
//                 ),
//               ]
//
//           ),
//         ),
//       );
//     }
//     else {
//       return Container(
//         alignment: Alignment.center,
//         child: GestureDetector(
//           onTap: (){
//             chooseImage();
//           },
//           child: Container(
//             decoration: BoxDecoration(
//               color: Colors.white,
//               shape: BoxShape.circle,
//               boxShadow: [BoxShadow(blurRadius: 5, color: Colors.grey[700], spreadRadius: 2)],
//             ),
//             child: CircleAvatar(
//               radius: 32,
//               backgroundColor: Colors.teal,
//               child: CircleAvatar(
//                 radius: 31,
//                 backgroundColor: Colors.white,
//                 child: CircleAvatar(
//                   radius: 30,
//                   backgroundColor: Colors.grey[600],
//                   child: (base64Image == null )
//                       ? CircleAvatar(
//                       radius: 30,
//                       backgroundImage: AssetImage(
//                         'images/profilepic_male.png',
//                       ))
//                       : CircleAvatar(
//                       radius: 30,
//                       backgroundImage: NetworkImage(
//                         base64Image,
//                       )),
//                 ),
//               ),
//             ),
//           ),
//         ),
//       );
//     }
//
//   }
//
//   @override
//   Widget build(BuildContext context)
//   {
//     return Scaffold(
//       //backgroundColor: Colors.black87,
//       body: SingleChildScrollView(
//         child: Padding(
//           padding: const EdgeInsets.all(26.0),
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//             SizedBox(
//             height: 60,
//             ),
//
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   GestureDetector(
//                     onTap: () {
//                       //_showPicker(context);
//                     },
//                     child: showImage(),
//                   ),
//                   SizedBox(width: 20),
//                   Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         driversInformation.name,
//                         style: TextStyle(
//                           fontSize: 25.0,
//                           color: Colors.black87,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//
//                       SizedBox(
//                         height: 5,
//                       ),
//
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           SmoothStarRating(
//                             isReadOnly: true,
//                             rating: starCounter,
//                             color: Colors.amberAccent,
//                             spacing: -5,
//                           ),
//                           SizedBox(width: 5,),
//                           Text("(${starCounter.toString()})",
//                             style: TextStyle(
//                               fontWeight: FontWeight.w500,
//                               color: Colors.black87,
//                             ),
//                           ),
//                         ],
//                       ),
//
//                       Text(
//                         title ,
//                         style: TextStyle(
//                             fontSize: 15.0,
//                             color: Colors.blueGrey[200],
//                             fontWeight: FontWeight.bold,
//                             fontFamily: 'Montserrat'
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//
//
//
//
//               SizedBox(height: 30.0,),
//
//               // Card(
//               //   child: Padding(
//               //     padding: const EdgeInsets.all(16.0),
//               //     child: Row(
//               //       children: [
//               //         Text(
//               //           "Rides completed till date : "
//               //         ),
//               //         Text(
//               //             ridesTillDate.toString(),
//               //         ),
//               //       ],
//               //     ),
//               //   ),
//               // ),
//               //
//               // Card(
//               //   child: Padding(
//               //     padding: const EdgeInsets.all(16.0),
//               //     child: Row(
//               //       children: [
//               //         Text(
//               //           "Earnings till date : "
//               //         ),
//               //         Text(
//               //           "\u{20B9} ${earningsTillDate.toStringAsFixed(2)}",
//               //         ),
//               //       ],
//               //     ),
//               //   ),
//               // ),
//
//               Card(
//                 child: Padding(
//                   padding: const EdgeInsets.all(16.0),
//                   child: Row(
//                     children: [
//                       (driversInformation.car_type.toLowerCase() == "bike")
//                           //? Icon(Icons.directions_bike_outlined)
//                           ? Icon(Icons.star)
//                           : Icon(Icons.local_taxi),
//                       SizedBox(width: 10,),
//                       Text("Category : ${driversInformation.car_type.substring(0,1).toUpperCase() + driversInformation.car_type.substring(1)}"),
//                     ],
//                   ),
//                 ),
//               ),
//               Card(
//                 child: Padding(
//                   padding: const EdgeInsets.all(16.0),
//                   child: Row(
//                     children: [
//                       (driversInformation.car_type.toLowerCase() == "bike")
//                       //? Icon(Icons.directions_bike_outlined)
//                           ? Icon(Icons.star)
//                           : Icon(Icons.local_taxi),
//                       SizedBox(width: 10,),
//                       Text("Vehicle Model: ${driversInformation.car_model}"),
//                     ],
//                   ),
//                 ),
//               ),
//               Card(
//                 child: Padding(
//                   padding: const EdgeInsets.all(16.0),
//                   child: Row(
//                     children: [
//                       (driversInformation.car_type.toLowerCase() == "bike")
//                           //? Icon(Icons.directions_bike_outlined)
//                           ? Icon(Icons.star)
//                           : Icon(Icons.local_taxi),
//                       SizedBox(width: 10,),
//                       Text("Vehicle Color: ${driversInformation.car_color}"),
//                     ],
//                   ),
//                 ),
//               ),
//
//               Card(
//                 child: Padding(
//                   padding: const EdgeInsets.all(16.0),
//                   child: Row(
//                     children: [
//                       (driversInformation.car_type.toLowerCase() == "bike")
//                       //? Icon(Icons.directions_bike_outlined)
//                           ? Icon(Icons.star)
//                           : Icon(Icons.local_taxi),
//                       SizedBox(width: 10,),
//                       Text("Vehicle Reg. No.: ${driversInformation.car_number}"),
//                     ],
//                   ),
//                 ),
//               ),
//               Card(
//                 child: Padding(
//                   padding: const EdgeInsets.all(16.0),
//                   child: Column(
//                     children: [
//                       Row(
//                         children: [
//                           Icon(Icons.call),
//                           SizedBox(width: 10,),
//                           Text("Driver Contact : ${driversInformation.phone}"),
//                         ],
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//               Card(
//                 child: Padding(
//                   padding: const EdgeInsets.all(16.0),
//                   child: Column(
//                     children: [
//
//                       Row(
//                         children: [
//                           Icon(Icons.email),
//                           SizedBox(width: 10,),
//                           Text("Email : ${driversInformation.email}"),
//                         ],
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//
//
//
//
//               SizedBox(
//                 height: 50,
//               ),
//
//               GestureDetector(
//                 onTap: ()
//                 {
//                   Geofire.removeLocation(currentfirebaseUser.uid);
//                   rideRequestRef.onDisconnect();
//                   rideRequestRef.remove();
//                   rideRequestRef = null;
//
//                   FirebaseAuth.instance.signOut();
//                   Navigator.pushNamedAndRemoveUntil(context, LoginScreen.idScreen, (route) => false);
//                 },
//
//                 child: Container(
//                   decoration: BoxDecoration(
//                       color: Colors.red,
//                     borderRadius: BorderRadius.circular(5)
//                   ),
//
//                   height: 45,
//                   width: double.infinity,
//                   alignment: Alignment.center,
//                   //margin: EdgeInsets.symmetric(vertical: 10.0, horizontal: 110.0),
//                   child: Text(
//                     "Sign Off",
//                     textAlign: TextAlign.center,
//                     style: TextStyle(
//                       fontWeight: FontWeight.w700,
//                       color: Colors.white,
//                       fontSize: 18.0,
//                       fontFamily: 'Montserrat',
//                     ),
//                   ),
//                 ),
//               ),
//
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// class InfoCard extends StatelessWidget
// {
//   final String text;
//   final IconData icon;
//   Function onPressed;
//
//   InfoCard({this.text, this.icon, this.onPressed,});
//
//   @override
//   Widget build(BuildContext context)
//   {
//     return GestureDetector(
//       onTap: onPressed,
//       child: Card(
//         color: Colors.white,
//         margin: EdgeInsets.symmetric(vertical: 10.0, horizontal: 25.0),
//         child: ListTile(
//           leading: Icon(
//             icon,
//             color: Colors.black87,
//           ),
//           title: Text(
//             text,
//             style: TextStyle(
//               color: Colors.black87,
//               fontSize: 16.0,
//               fontFamily: 'Brand Bold',
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
//
