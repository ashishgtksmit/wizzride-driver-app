import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wizzridedriverapp/Utility/Transition_Page.dart';
import 'package:wizzridedriverapp/WizzShare_Login_Pages/SignUp_Page.dart';
import 'package:wizzridedriverapp/globals/globals.dart' as globals;
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:wizzridedriverapp/WizzShare_Home_Pages/Home_Page_Main.dart';

class CreatePasswordPage extends StatefulWidget {
  final String phoneNumber;

  CreatePasswordPage({ required this.phoneNumber}) ;

  @override
  _CreatePasswordPageState createState() =>
      _CreatePasswordPageState();
}

class _CreatePasswordPageState extends State<CreatePasswordPage> {

  String? visible;
  String? token;

  final  _FirstPasswordController = TextEditingController();
  final  _SecondPasswordController = TextEditingController();
  final  _FirstPasswordNodeController = FocusNode();
  final  _SecondPasswordNodeController = FocusNode();

  String? errorfield;

  @override
  Widget build(BuildContext context) {
    if (visible == 'PLEASE WAIT...UPDATING PASSWORD..' ||
        visible == 'PLEASE WAIT...CHECKING CREDENTIALS..') {
      return TransitionPage();
    } else {
      return GestureDetector(
        onTap: () {
          FocusScopeNode currentFocus = FocusScope.of(context);

          if (!currentFocus.hasPrimaryFocus) {
            currentFocus.unfocus();
          }

        },
        child: Scaffold(
          appBar: AppBar(
            iconTheme: const IconThemeData(color: Colors.black),
            shadowColor: Colors.transparent,
            backgroundColor: Colors.white, systemOverlayStyle: SystemUiOverlayStyle.dark,
          ),
          body: SingleChildScrollView(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.only(
                      left: 30.0, right: 30.0, top: 30.0, bottom: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Create Password.',
                            textScaleFactor: 2,
                            style: GoogleFonts.montserrat(
                              textStyle: TextStyle(
                                color: Colors.grey[800],
                                fontWeight: FontWeight.w700,
                                fontFamily: 'Montserrat'),
                          ),
                          ),
                          const SizedBox(height: 10,),
                          Text('Please enter your new Password.',
                            textScaleFactor: 1,
                            style: GoogleFonts.montserrat(
                              textStyle: TextStyle(
                                color: Colors.grey[700],
                                fontWeight: FontWeight.w500,
                                fontFamily: 'Montserrat'),
                          ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(
                      left: 30.0, right: 30.0, top: 30.0, bottom: 20),
                  child: Form(
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 16.0),
                          child: Container(
                            height: 50,
                            decoration: BoxDecoration(
                              color: Colors.grey[200],
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric( horizontal: 15),
                              child: TextFormField(
                                style: GoogleFonts.montserrat(
                                  textStyle: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[700],
                                    fontWeight: FontWeight.w400,
                                    fontFamily: 'Montserrat'),),
                                obscureText: true,
                                controller: _FirstPasswordController,
                                focusNode: _FirstPasswordNodeController,
                                textInputAction: TextInputAction.next,
                                showCursor: true,
                                onChanged: (pass) {
                                  setState(() {
                                    errorfield = '';
                                  });
                                },
                                onFieldSubmitted: (ss) {
                                  if (_FirstPasswordController.text.length < 6) {
                                    setState(() {
                                      errorfield = 'PasswordTooShort';
                                      _FirstPasswordNodeController.requestFocus();
                                    });
                                  }
                                },
                                decoration: InputDecoration(
                                  border: InputBorder.none,
                                  hintText: (errorfield == 'Password1')
                                      ? 'Enter New Password'
                                      : ((errorfield == 'Password1TooShort')
                                      ? 'Password should be at least 6 characters'
                                      : 'Enter your new password'),
                                  hintStyle: GoogleFonts.montserrat(
                                    textStyle: TextStyle(
                                      fontSize: 12,
                                      color: (errorfield == 'Password1')
                                          ? Colors.red
                                          : ((errorfield == 'Password1TooShort')
                                          ? Colors.red
                                          : Colors.grey[400]),
                                      fontWeight: FontWeight.w400,
                                      fontFamily: 'Montserrat'),),
                                  labelText: 'New Password',
                                  labelStyle: GoogleFonts.montserrat(
                                    textStyle: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w400,
                                      color: Colors.grey[800],
                                      fontFamily: 'Montserrat'),),
                                  // errorText: (errorfield == 'Password1')
                                  //     ? 'Enter New Password'
                                  //     : ((errorfield == 'PasswordTooShort')
                                  //     ? 'Password should be at least 6 characters'
                                  //     : null),
                                  errorStyle:  GoogleFonts.montserrat(
                                    textStyle: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w400,
                                        color: Colors.red,
                                        fontFamily: 'Montserrat'),),
                                ),

                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Container(
                          height: 50,
                          decoration: BoxDecoration(
                            color: Colors.grey[200],
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric( horizontal: 15),
                            child: TextFormField(
                              style: GoogleFonts.montserrat(
                                textStyle: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[700],
                                  fontWeight: FontWeight.w400,
                                  ),),
                              obscureText: true,
                              controller: _SecondPasswordController,
                              focusNode: _SecondPasswordNodeController,
                              decoration: InputDecoration(
                                border: InputBorder.none,
                                hintText: (errorfield == 'Password2')
                                    ? 'Re-enter New Password'
                                    : ((errorfield == 'Password2TooShort')
                                    ? 'Password should be at least 6 characters'
                                    : (errorfield == 'PasswordNotMatched')? 'Entered Passwords should match.' : 'Re-enter your new Password'),
                                hintStyle: GoogleFonts.montserrat(
                                  textStyle: TextStyle(
                                    fontSize: 12,
                                    color: (errorfield == 'Password2')
                                        ? Colors.red
                                        : ((errorfield == 'Password2TooShort')
                                        ? Colors.red
                                        : (errorfield == 'PasswordNotMatched')? Colors.red : Colors.grey[400]),


                                    fontWeight: FontWeight.w400,
                                    ),),
                                labelText: 'Confirm New Password',
                                labelStyle: GoogleFonts.montserrat(
                                  textStyle: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[900],
                                    fontWeight: FontWeight.w400,
                                    fontFamily: 'Montserrat'),),
                                // errorText: (errorfield == 'Password2')
                                //     ? 'Re-Enter New Password'
                                //     : ((errorfield == 'PasswordNotMatched')
                                //         ? 'Enter Matching Passwords'
                                //         : null),
                                errorStyle:  GoogleFonts.montserrat(
                                  textStyle: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w400,
                                      color: Colors.red,
                                      ),),
                              ),
                              onChanged: (pass) {
                                setState(() {
                                  errorfield = '';
                                });
                              },
                              onFieldSubmitted: (ps) {
                                {
                                  errorfield = checkErrorFields(
                                      _FirstPasswordController.text,
                                      _SecondPasswordController.text);
                                  if (errorfield == null) {
                                    print('ttttttt');
                                    updatePassword(widget.phoneNumber,
                                        _FirstPasswordController.text);
                                  } else {
                                    setState(() {});
                                  }
                                }
                                ;
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Container(
                  margin: const EdgeInsets.symmetric(
                      vertical: 40.0, horizontal: 30),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      fixedSize: const Size(1000, 50),
                      elevation: 10,
                      padding: EdgeInsets.zero,
                      backgroundColor: Colors.black,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      )
                    ),
                    onPressed: () {
                      errorfield = checkErrorFields(
                          _FirstPasswordController.text,
                          _SecondPasswordController.text);
                      print("bbbb:: $errorfield");
                      if (errorfield == null) {
                        print('ttttttt');
                        updatePassword(
                            widget.phoneNumber, _FirstPasswordController.text);
                      } else {
                        setState(() {});
                      }
                    },
                    child: Center(
                        child: Text(
                      "Proceed",
                      textScaleFactor: 1.2,
                      style: GoogleFonts.montserrat(
                        textStyle: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.w500),),
                    )),
                  ),

                ),
              ],
            ),
          ),
        ),
      );
    }
  }

  String? checkErrorFields(Pass1, Pass2) {
    if (Pass1 == '') {
      errorfield = 'Password1';
      _FirstPasswordController.text = "";
      _FirstPasswordNodeController.requestFocus();
      setState(() {

      });
    }
    else if (Pass2 == '') {
      errorfield = 'Password2';
      _SecondPasswordController.text = "";
      _SecondPasswordNodeController.requestFocus();
    }
    else if (Pass1.toString().length < 6) {
      errorfield = 'Password1TooShort';
      _FirstPasswordController.text = "";
      _FirstPasswordNodeController.requestFocus();
      setState(() {
      });
    }
    else if (Pass2.toString().length < 6) {
      errorfield = 'Password2TooShort';
      _SecondPasswordController.text = "";
      _SecondPasswordNodeController.requestFocus();
      setState(() {
      });
    }
    else if (Pass1 != Pass2) {
      errorfield = 'PasswordNotMatched';
      _SecondPasswordController.text = "";
      _SecondPasswordNodeController.requestFocus();
    }
    else {
      errorfield = null;
    }
    return errorfield;
  }

  updatePassword(phone, password) async {
    setState(() {
      visible = 'PLEASE WAIT...UPDATING PASSWORD..';
    });

    // SERVER API URL
    var url = Uri.parse('https://www.wizzride.com/app/api/getSrcDestPickDrop.php');

    // Store all data with Param Name.
    var data = {'page': 'updatepassword', 'phone': phone, 'password': password};

    // Starting Web API Call.
    var response = await http.post(url, body: json.encode(data));
    print('CHECK UPDATE PASSWORD RESPONSE : ${response.body}');
    // Getting Server response into variable.
    var message = jsonDecode(response.body);

    // If the Response Message is Matched.
    if (message == 'SUCCESS') {
      print('Json - Password Update Success $message');
      setState(() {
        logintoWizzride(phone, password);
      });
    } else if (message == 'USER_PRESENT') {
      setState(() {
        visible = 'User is already Registered';
      });

      // Showing Alert Dialog with Response JSON Message.
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: new Text(
              'User is already Registered',
              textScaleFactor: 0.7,
              style: GoogleFonts.montserrat(
              textStyle: const TextStyle(fontWeight: FontWeight.w400),),
            ),
            actions: <Widget>[
              TextButton(
                child: new Text("OK"),
                onPressed: () {
                  Navigator.of(context).pop();
                },
              ),
            ],
          );
        },
      );
    } else {
      setState(() {
        visible = 'Json- Error while Sign Up';
      });

      // Showing Alert Dialog with Response JSON Message.
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: new Text(
              'Json- Error while Sign Up',
              textScaleFactor: 0.7,
              style: GoogleFonts.montserrat(
              textStyle: const TextStyle(fontWeight: FontWeight.w400),),
            ),
            actions: <Widget>[
              TextButton(
                child: new Text("OK"),
                onPressed: () {
                  Navigator.of(context).pop();
                },
              ),
            ],
          );
        },
      );
    }
  }

  logintoWizzride(phone, password) async {
    var status = '';
    var fname = '';
    var lname = '';
    var profilePic = '';
    var carNo = '';
    var carType = '';
    var trips = '';
    var bloodGroupType = '';
    var joiningDate = '';
    var alternateNo = '';
    var address = '';
    var dlNo = '';
    var emergencyName = "";
    var emergencyRelation = "";
    var emergencyNo = "";

    //check the login credentials
    setState(() {
      visible = 'PLEASE WAIT...CHECKING CREDENTIALS..';
    });

    // SERVER API URL
    var url = Uri.parse('https://www.wizzride.com/app/api/getSrcDestPickDrop.php');
    // await Firebase.initializeApp();   // this can be removed i guess.
    token = await FirebaseMessaging.instance.getToken(); // will be used while Notifications
    print('TOKENNNN1 : $token');  // addition

    // Store all data with Param Name.
    var data = {'page': 'driverlogin', 'phone': phone, 'password': password, 'token': token};
    print('CHECK LOGIN DATA : ${data}');
    // Starting Web API Call.
    var response = await http.post(url, body: json.encode(data));
    // Getting Server response into variable.
    var message = jsonDecode(response.body);
    print('CHECK LOGIN message22 : ${message}');
    if (message[0] == 'LOGIN_SUCCESS' || message[0] == 'ALREADY_LOGGEDIN') {
      status = message[0];
      fname = message[1][0]['FIRSTNAME'];
      lname = message[1][0]['LASTNAME'];
      profilePic = message[1][0]['IMAGE'];
      carNo = message[1][0]['CARNUMBER'];
      carType = message[1][0]['CARTYPE'];

      trips = message[1][0]['TRIPS'].toString();
      bloodGroupType = message[1][0]['BLOODGROUP'].toString();
      joiningDate = message[1][0]['JOININGDATE'].toString();
      alternateNo = message[1][0]['ALTERNATENUMBER'].toString();
      address = message[1][0]['ADDRESS'].toString();
      dlNo = message[1][0]['DRIVINGLICENSENO'].toString();

      emergencyName = message[1][0]['EMERGENCYCONTACTNAME'].toString();
      emergencyRelation = message[1][0]['EMERGENCYCONTACTRELATION'].toString();
      emergencyNo = message[1][0]['EMERGENCYCONTACTNUMBER'].toString();
    }
    else {
      status = message;
      print('Status: ${status}');
    }
    print('CHECK LOGIN RESPONSE : ${status}');
    // If the Response Message is Matched.
    if (status == 'LOGIN_SUCCESS' || status == 'ALREADY_LOGGEDIN') {
      print('Json - Login Success $message');
      globals.isLoggedIn = true;
      globals.firstTime = false;
      if (profilePic == 'NA')
      {
        profilePic = "images/profilepic_male.png";
      }

      globals.userProfile = {
        "phone": phone,
        "name": '$fname $lname',
        "picture": {
          "data": {
            "height": 960,
            "is_silhouette": false,
            "url": profilePic,
            "width": 960
          }
        },
        "id": 'Loggedin',
        "carNo": carNo,
        "carType": carType,
        "trips" : trips,
        "bloodGroupType" : bloodGroupType,
        "joiningDate" : joiningDate,
        "alternateNo" : alternateNo,
        "address" : address,
        "dlNo" : dlNo,
        "emergencyName" : emergencyName,
        "emergencyRelation" : emergencyRelation,
        "emergencyNo" : emergencyNo,
      };

      SharedPreferences prefs = await SharedPreferences.getInstance();
      prefs.setString('phone', phone);
      prefs.setString('name', '$fname $lname');
      prefs.setString('firstTime', 'false');
      prefs.setString('carNo', carNo);
      prefs.setString('carType', carType);
      prefs.setString('profilePic', profilePic);
      prefs.setString('trips', trips);
      prefs.setString('bloodGroupType', bloodGroupType);
      prefs.setString('joiningDate', joiningDate);
      prefs.setString('alternateNo', alternateNo);
      prefs.setString('address', address);
      prefs.setString('dlNo', dlNo);
      prefs.setString('emergencyName', emergencyName);
      prefs.setString('emergencyRelation', emergencyRelation);
      prefs.setString('emergencyNo', emergencyNo);

      visible = null;
      Navigator.pushReplacement(context,
          MaterialPageRoute(builder: (context) => HomePageMain()));
    }
    else if (status == 'NOT_REGISTERED') {
      setState(() {
        visible = null;
        showDialogBoxWithMessage('This user is not Registered. Contact Wizzride Admin.');
      });

      // Showing Alert Dialog with Response JSON Message.

    }
    // else if (status == 'ALREADY_LOGGEDIN') {
    //   setState(() {
    //     visible = null;
    //     showDialog(
    //       context: context,
    //       builder: (BuildContext context) {
    //         return AlertDialog(
    //           title: new Text(
    //             'Already Logged In',
    //             textScaleFactor: 0.7,
    //             style: TextStyle(fontWeight: FontWeight.w400),
    //           ),
    //           actions: <Widget>[
    //             TextButton(
    //               child: new Text("OK"),
    //               onPressed: () {
    //                 Navigator.pop(context);
    //               },
    //             ),
    //           ],
    //         );
    //       },
    //     );
    //   });
    // }
    else if (message.toString() == "USERNAME OR PASSWORD WRONG") {
      setState(() {
        visible = null;
        showDialogBoxWithMessage("Incorrect Password");
      });

      // Showing Alert Dialog with Response JSON Message.

    }
    else {
      // Showing Alert Dialog with Response JSON Message.
      setState(() {
        visible = null;
        showDialogBoxWithMessage(message);
      });
    }
    //if login credentials match

    //if login credentials do NOT match.
  }

  showDialogBoxWithMessage(message) async {
    await showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
            builder: (context, setState) {
              return Center(
                child: Container(
                  height: 250,
                  width:
                  MediaQuery.of(context).size.width -
                      40,
                  child: Card(
                    color: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(
                            alignment: Alignment.topRight,
                            child: IconButton(
                                icon: SizedBox(
                                  height: 30,
                                  child: Lottie.asset(
                                    'images/cross.json',
                                    repeat: true,
                                    reverse: true,
                                    animate: true,
                                  ),
                                ),
                                onPressed: (){
                                  Navigator.pop(context);
                                }),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
                            child: Column(
                              mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Text(
                                  'Note',
                                  textScaler: const TextScaler.linear(1.8),
                                  style: TextStyle(
                                      color: Colors.grey[700],
                                      fontWeight: FontWeight.w700,
                                      fontFamily: 'quicksand'),
                                ),
                                Padding(
                                  padding: const EdgeInsets
                                      .only(

                                    left: 20,
                                    right: 20,

                                  ),
                                  child:  Text(message,
                                    textScaler: const TextScaler.linear(1),
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.quicksand(
                                      textStyle: TextStyle(
                                        color: Colors.grey[700],
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),

                                ),
                                MaterialButton(
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  elevation: 3,
                                  padding: EdgeInsets.zero,
                                  onPressed: ()  {
                                    Navigator.pop(context);
                                  },

                                  child: Ink(
                                    decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(10)
                                    ),
                                    child: Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(10),
                                        color: Colors.grey[900],
                                      ),
                                      width: MediaQuery.of(context).size.width, height: 45.0,
                                      alignment: Alignment.center,
                                      child: Text(
                                          "OK",
                                          textScaler: TextScaler.linear(1.1),
                                          textAlign: TextAlign.center,
                                          style: GoogleFonts.quicksand(
                                            fontWeight: FontWeight.w600,
                                            color: Colors.white,
                                          )
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ]
                    ),
                  ),
                ),
              );
            });
      },
    );
  }
}
