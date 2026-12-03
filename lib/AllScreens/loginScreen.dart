
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import 'package:shimmer/shimmer.dart';
import 'package:wizzridedriverapp/AllScreens/mainscreen.dart';
import 'package:wizzridedriverapp/AllScreens/registerationScreen.dart';
import 'package:wizzridedriverapp/AllScreens/registerationVendorScreen.dart';
import 'package:wizzridedriverapp/AllWidgets/progressDialog.dart';
import 'package:wizzridedriverapp/Vendor_Pages/Vendor_Home_Page.dart';
import 'package:wizzridedriverapp/WizzShare_Home_Pages/Home_Page_Main.dart';
import 'package:wizzridedriverapp/configMaps.dart';
import 'package:wizzridedriverapp/main.dart';


class LoginScreen extends StatefulWidget
{

  @override
  _LoginScreenState createState() => _LoginScreenState();
}



class _LoginScreenState extends State<LoginScreen>
{
  TextEditingController emailTextEditingController = TextEditingController();
  TextEditingController passwordTextEditingController = TextEditingController();

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(8.0),
          child: Column(
            children: [
              SizedBox(height: 35.0,),
              Container(
                height: 250,
                child: Padding(
                  padding: const EdgeInsets.all(30.0),
                  child: Lottie.asset(
                    'images/login.json',
                    repeat: true,
                    reverse: true,
                    animate: true,
                  ),
                ),
              ),


              Text(
                "Wizzride",
                textScaleFactor: 2,
                style: GoogleFonts.montserrat(
                  textStyle: TextStyle(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(
                height: 10,
              ),
              Text(
                "Wizzride Captain Login",
                textScaleFactor: 1,
                style: GoogleFonts.montserrat(
                  textStyle: TextStyle(
                    fontWeight: FontWeight.w400,
                  ),
                ),
                textAlign: TextAlign.center,
              ),

              Padding(
                padding: EdgeInsets.only(left: 30, right: 30),
                child: Column(
                  children: [


                    SizedBox(height: 40.0,),
                    TextField(
                      textInputAction: TextInputAction.next,
                      controller: emailTextEditingController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        enabledBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: Colors.black87),
                        ),
                        focusedBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: Colors.black87),
                        ),
                        labelText: "E-mail / UserID",
                        labelStyle: GoogleFonts.montserrat(
                          textStyle: TextStyle(
                              color: Colors.black87,
                              fontSize: 12.0,
                              fontWeight: FontWeight.w400,
                          ),
                        ),
                        //hintText: "Enter your registered email ID",
                        hintStyle: TextStyle(
                          color: Colors.grey,
                          fontWeight: FontWeight.w400,
                          fontSize: 14.0,
                        ),
                      ),
                      style: TextStyle(fontSize: 14.0),
                    ),

                    SizedBox(height: 10.0,),
                    TextField(
                      textInputAction: TextInputAction.done,
                      controller: passwordTextEditingController,
                      obscureText: true,
                      decoration: InputDecoration(
                        enabledBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: Colors.black87),
                        ),
                        focusedBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: Colors.black87),
                        ),
                        labelText: "Password",
                        labelStyle:  TextStyle(
                          color: Colors.black87,
                          fontSize: 12.0,
                          fontWeight: FontWeight.w400,
                        ),
                        hintStyle: TextStyle(
                          color: Colors.grey,
                          fontSize: 10.0,
                        ),
                      ),
                      style: TextStyle(fontSize: 14.0),
                    ),
                    SizedBox(height: 60.0,),

                    MaterialButton(
                      //elevation: 10,
                      onPressed: () {
                        if(!emailTextEditingController.text.contains("@"))
                        {
                          displayToastMessage("Email address is not Valid.", context);
                        }
                        else if(passwordTextEditingController.text.isEmpty)
                        {
                          displayToastMessage("Password is mandatory.", context);
                        }
                        else
                        {
                          loginAndAuthenticateUser(context);
                        }
                      },
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(5.0)),
                      padding: EdgeInsets.all(0.0),
                      child: Ink(
                        decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Colors.deepPurple, Colors.pink],
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                            ),
                            borderRadius: BorderRadius.circular(5.0)
                        ),
                        child: Shimmer.fromColors(
                          period: Duration(seconds: 2),
                          baseColor: Colors.white,
                          //baseColor: Colors.grey[300],
                          highlightColor: Colors.grey[800]!,
                          child: Container(
                            constraints: BoxConstraints(
                                maxWidth: 300.0, minHeight: 50.0),
                            alignment: Alignment.center,
                            child: Text(
                              "Login",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  color: Colors.white
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),


                  ],
                ),
              ),
              SizedBox(
                height: 30,
              ),
              TextButton(
                onPressed: ()
                {
                  Navigator.pushNamedAndRemoveUntil(context, RegisterationScreen.idScreen, (route) => false);
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Do not have an Account? ",
                      style: GoogleFonts.montserrat(
                        textStyle:  TextStyle(
                          color: Colors.black87,
                          fontSize: 12.0,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                    Text(
                      "Register Here",
                      style: GoogleFonts.montserrat(
                        textStyle: TextStyle( color: Colors.red, fontSize: 12,),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 30,
              ),
              // FlatButton(
              //   onPressed: ()
              //   {
              //     Navigator.pushNamedAndRemoveUntil(context, RegisterationVendorScreen.idScreen, (route) => false);
              //   },
              //   child: Row(
              //     mainAxisAlignment: MainAxisAlignment.center,
              //     children: [
              //       Text(
              //         "Do not have an Account? ",
              //         style: GoogleFonts.montserrat(
              //           textStyle:  TextStyle(
              //             color: Colors.black87,
              //             fontSize: 12.0,
              //             fontWeight: FontWeight.w400,
              //           ),
              //         ),
              //       ),
              //       Text(
              //         "Register Here",
              //         style: GoogleFonts.montserrat(
              //           textStyle: TextStyle( color: Colors.red, fontSize: 12,),
              //         ),
              //       ),
              //     ],
              //   ),
              // ),
            ],
          ),
        ),
      ),
    );
  }

  // final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  void loginAndAuthenticateUser(BuildContext context) async
  {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context)
      {
        return ProgressDialog(message: "Authenticating, Please wait...",);
      }
    );

    // final firebaseUser = (await _firebaseAuth
    //     .signInWithEmailAndPassword(
    //     email: emailTextEditingController.text,
    //     password: passwordTextEditingController.text
    // ).catchError((errMsg){
    //   Navigator.pop(context);
    //   displayToastMessage("Error: " + errMsg.toString(), context);
    // })).user;
    //
    // if(firebaseUser != null)
    // {
    //   driversRef.child(firebaseUser.uid).once().then((DatabaseEvent event){
    //     for (final child in event.snapshot.children) {
    //
    //       final data = child.value as Map<dynamic, dynamic>;
    //           //appId = firebaseUser;
    //           if (data["type"] == "reserved")
    //           {
    //             driverType = "reserved";
    //             //Navigator.pushNamedAndRemoveUntil(context, MainScreen.idScreen, (route) => false);
    //             displayToastMessage("You have successfully logged in.", context);
    //           }
    //           else if (data["type"] == "shared"){
    //             Map<dynamic, dynamic> values = data["car_details"];
    //             values.forEach((key, value) async {
    //               if (key == "car_number")
    //               {
    //                 print("lllll:: $value");
    //                 CarNo = value;
    //               }
    //             });
    //
    //             driverType = "shared";
    //             Navigator.push(context, MaterialPageRoute(builder: (context) => HomePageMain()));
    //             displayToastMessage("You have successfully logged in.", context);
    //           }
    //           else if (data["type"] == "vendor"){
    //
    //
    //             driverType = "vendor";
    //             //Navigator.push(context, MaterialPageRoute(builder: (context) => VendorHomePageMain()));
    //             displayToastMessage("You have successfully logged in.", context);
    //           }
    //     }
    //
    //     // else
    //     // {
    //     //   Navigator.pop(context);
    //     //   _firebaseAuth.signOut();
    //     //   displayToastMessage("No record exists for this user. Please create new account.", context);
    //     // }
    //   });
    // }
    // else
    // {
    //   Navigator.pop(context);
    //   displayToastMessage("Error occurred, can not Sign-in.", context);
    // }
  }
}
