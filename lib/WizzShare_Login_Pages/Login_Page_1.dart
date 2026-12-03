import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:lottie/lottie.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shimmer_animation/shimmer_animation.dart';
import 'package:http/http.dart' as http;
import 'package:wizzridedriverapp/Models/DialogBox.dart';
import 'package:wizzridedriverapp/Utility/OTP_Authentication_Page.dart';
import 'package:wizzridedriverapp/Utility/Transition_Page.dart';
import 'package:wizzridedriverapp/WizzShare_Home_Pages/Home_Page_Main.dart';
import 'package:wizzridedriverapp/WizzShare_Login_Pages/Create_Password_Page.dart';
import 'package:wizzridedriverapp/WizzShare_Login_Pages/SignUp_Page.dart';
import 'package:wizzridedriverapp/globals/globals.dart' as globals;
import 'dart:convert';

class LogInPage1 extends StatefulWidget {
  @override
  _LogInPage1State createState() => _LogInPage1State();
}

class _LogInPage1State extends State<LogInPage1> {
  String? token;
  var visible = null; // Shows CircularProgressIndicator
  final TextEditingController _PhoneController = TextEditingController();
  final TextEditingController _PasswordController = TextEditingController();
  final  _PhoneFocusNode = FocusNode();
  final  _PasswordFocusNode = FocusNode();
  String? errorfield;

  bool hidePassword = true;


  @override
  Widget build(BuildContext context) {
    if (visible != null) {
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
          backgroundColor: Colors.white,
          body: SafeArea(
            child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: constraints.maxHeight),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 30,),
                        child: IntrinsicHeight(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Column(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          crossAxisAlignment: CrossAxisAlignment.center,
                                          children: [
                                            Text('Wizzride Driver Login',
                                                textScaler: const TextScaler.linear(1.8),
                                                style: GoogleFonts.quicksand(
                                                  textStyle: TextStyle(
                                                    color: Colors.grey[800],
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                )
                                            ),
                                            const SizedBox(height: 10,),
                                            Text('Already have an account? Log In',
                                                textScaler: const TextScaler.linear(1),
                                                style: GoogleFonts.quicksand(
                                                  textStyle: TextStyle(
                                                    color: Colors.grey[700],
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                )
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              Expanded(child: SizedBox(height: 20)),
                              SizedBox(
                                width: MediaQuery.of(context).size.width,
                                //height: 250,
                                child: Image.asset(
                                  'images/wizzride_crysta.png',
                                  fit: BoxFit.fitHeight,
                                    alignment: Alignment.centerLeft,
                                ),
                              ),
                              Expanded(child: SizedBox(height: 40)),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 40),
                                child: Column(
                                  children: [
                                    Card(
                                      color: Colors.grey[100],
                                      elevation: (_PhoneFocusNode.hasFocus)
                                          ? 2 : 0,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.only(left: 8.0),
                                        child: IntlPhoneField(
                                          style: GoogleFonts.quicksand(
                                            textStyle: TextStyle(
                                              fontSize: 15,
                                              color: Colors.grey[700],
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          disableLengthCheck: true,
                                          initialCountryCode: 'IN',
                                          controller: _PhoneController,
                                          focusNode: _PhoneFocusNode,
                                          keyboardType: TextInputType.phone,
                                          textInputAction: TextInputAction.next,
                                          decoration: InputDecoration(
                                              border: InputBorder.none,
                                              focusedBorder: InputBorder.none,
                                              enabledBorder: InputBorder.none,
                                              errorBorder: InputBorder.none,
                                              disabledBorder: InputBorder.none,
                                              contentPadding:
                                              const EdgeInsets.only(left: 15, bottom: 18, top: 18, right: 15),
                                              hintText: 'Enter Phone Number',
                                              hintStyle: (errorfield == 'Phone')
                                                  ? GoogleFonts.quicksand(
                                                    fontSize: 14,
                                                    color: Colors.red,
                                                    fontWeight: FontWeight.w400,

                                              )
                                                  : GoogleFonts.quicksand(
                                                  fontSize: 14,
                                                  color: Colors.grey[400],
                                                  fontWeight: FontWeight.w400,
                                              )
                                          ),
                                          onChanged: (phone) {
                                            setState(() {
                                              errorfield = '';
                                            });
                                          },
                                          onSubmitted: (phone) {
                                            setState(() {
                                              if (_PhoneController.text != '')
                                              {
                                                _PhoneController.text =
                                                    _PhoneController.text.replaceAll(" ", "");
                                                _PasswordFocusNode.requestFocus();
                                              }

                                            });
                                          },
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 10,),
                                    Card(
                                      color: (_PasswordFocusNode.hasFocus)
                                          ? Colors.grey[100]
                                          :Colors.grey[100],
                                      elevation: (_PasswordFocusNode.hasFocus)
                                          ? 2 : 0,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.only(left: 10.0),
                                        child: Stack(
                                            alignment: Alignment.center,
                                            children: [
                                              TextFormField(
                                                style: TextStyle(
                                                  fontSize: 14,
                                                  color: Colors.grey[700],
                                                  fontWeight: FontWeight.w600,
                                                ),
                                                textAlignVertical: TextAlignVertical.top,
                                                // textAlign: TextAlign.center,
                                                textInputAction: TextInputAction.next,
                                                obscureText: hidePassword,
                                                controller: _PasswordController,
                                                focusNode: _PasswordFocusNode,
                                                decoration: InputDecoration(
                                                  border: InputBorder.none,
                                                  focusedBorder: InputBorder.none,
                                                  enabledBorder: InputBorder.none,
                                                  errorBorder: InputBorder.none,
                                                  disabledBorder: InputBorder.none,
                                                  contentPadding:
                                                  EdgeInsets.only(left: 15, bottom: 18, top: 18, right: 15),
                                                  hintText: 'Enter your Password',

                                                  hintStyle: (errorfield == 'Password')
                                                      ? GoogleFonts.quicksand(
                                                      fontSize: 14,
                                                      color: Colors.red,
                                                      fontWeight: FontWeight.w400,
                                                  )
                                                      : GoogleFonts.quicksand(
                                                      fontSize: 14,
                                                      color: Colors.grey[400],
                                                      fontWeight: FontWeight.w400,
                                                  ),
                                                ),
                                                onChanged: (phone) {
                                                  setState(() {
                                                    errorfield = '';
                                                  });
                                                },
                                                onFieldSubmitted: (password) {
                                                  logintoWizzride(_PhoneController.text,
                                                      _PasswordController.text);
                                                },
                                              ),
                                              Padding(
                                                padding: const EdgeInsets.only(right: 8.0),
                                                child: Container(
                                                    alignment: Alignment.bottomRight,
                                                    child: IconButton(
                                                      icon: Icon(
                                                        //Icons.remove_red_eye_sharp,
                                                        (hidePassword == true) ? FontAwesomeIcons.eye : FontAwesomeIcons.eyeSlash,
                                                        size: 18,
                                                        color: Colors.grey[700],
                                                      ),
                                                      onPressed: (){

                                                        setState(() {
                                                          if (hidePassword == true)  hidePassword = false;
                                                          else if (hidePassword == false) hidePassword = true;
                                                        });

                                                      },
                                                    )),
                                              )
                                            ]
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 20),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 30),
                                child: Column(
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        Text(
                                          "Forgot Password ?  ",
                                          textScaler: const TextScaler.linear(0.9),
                                          style: GoogleFonts.quicksand(
                                            textStyle: TextStyle(color: Colors.grey[700]),
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        MaterialButton(
                                          onPressed: () async {
                                            if (_PhoneController.text == '') {
                                              await showDialogBoxWithMessage("Enter Phone Number");
                                              setState(() {
                                                errorfield = 'Phone';
                                                _PhoneFocusNode.requestFocus();
                                              });
                                            }
                                            else {
                                              checkPhoneNumber(_PhoneController.text);
                                            }
                                          },
                                          padding: EdgeInsets.zero,
                                          minWidth: 60,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(12),
                                            side: BorderSide(width: 1, color: Colors.red[100]!,),
                                          ),
                                          color: Colors.white,
                                          height: 22,
                                          elevation: 0,
                                          child: Text(
                                            "Reset",
                                            textScaler: const TextScaler.linear(0.9),
                                            style: GoogleFonts.quicksand(
                                              textStyle: TextStyle(color: Colors.red[500]),
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    // Row(
                                    //   mainAxisAlignment: MainAxisAlignment.end,
                                    //   children: [
                                    //     Text(
                                    //       "No Wizzride Driver LogIn Account Yet ?  ",
                                    //       textScaler: const TextScaler.linear(0.9),
                                    //       style: GoogleFonts.quicksand(
                                    //         textStyle: TextStyle(color: Colors.grey[800]),
                                    //         fontWeight: FontWeight.w600,
                                    //       ),
                                    //     ),
                                    //     MaterialButton(
                                    //       onPressed: () {
                                    //         Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => SignUpPage()));
                                    //       },
                                    //       padding: EdgeInsets.zero,
                                    //       minWidth: 60,
                                    //       height: 22,
                                    //       shape: RoundedRectangleBorder(
                                    //         borderRadius: BorderRadius.circular(12),
                                    //         side: BorderSide(width: 1, color: Colors.red[100]!,),
                                    //       ),
                                    //       child: Text(
                                    //         "SignUp",
                                    //         textScaler: const TextScaler.linear(0.9),
                                    //         style: GoogleFonts.quicksand(
                                    //           textStyle: TextStyle(color: Colors.red[500]),
                                    //           fontWeight: FontWeight.w700,
                                    //         ),
                                    //       ),
                                    //     ),
                                    //   ],
                                    // ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 20),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 30),
                                child: MaterialButton(
                                  padding: EdgeInsets.zero,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  elevation: 1,
                                  color: Colors.grey[900],
                                  onPressed: () {
                                    errorfield = checkErrorFields(
                                      _PhoneController.text,
                                      _PasswordController.text,
                                    );
                                    if (errorfield == null) {
                                      logintoWizzride(
                                          _PhoneController.text, _PasswordController.text);
                                    } else {
                                      setState(() {});
                                    }
                                  },


                                  child: Container(
                                    width: MediaQuery.of(context).size.width,
                                    height: 48,
                                    alignment: Alignment.center,
                                    child: Text(
                                      "LogIn",
                                      textScaler: TextScaler.linear(1.1),
                                      textAlign: TextAlign.center,
                                      style: GoogleFonts.quicksand(
                                        textStyle: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }
            ),
          ),
        ),
      );
    }
  }

  checkPhoneNumber(phone) async {

    setState(() {
      visible = 'PLEASE WAIT...CHECKING USER ID..';
    });
    var url = Uri.parse('https://www.wizzride.com/app/api/getSrcDestPickDrop.php');

    // Store all data with Param Name.
    var data = {'page': 'forgotpassword', 'phone': phone};

    // Starting Web API Call.
    var response = await http.post(url, body: json.encode(data));
    print('CHECK USER ID PRESENT RESPONSE : ${response.body}');
    // Getting Server response into variable.
    var message = jsonDecode(response.body);

    if (message.toString() == 'REGISTERED') {
      print('Json - Forgot Password Success ${message}');
      setState(() {
        visible = null;
      });
      gotoSendOTPScreen(phone);
    } else if (message.toString() == 'NOT REGISTERED') {
      setState(() {
        visible = null;

        showDialogBoxWithMessage("This user is not Registered. Contact Wizzride Admin.");

      });

      // Showing Alert Dialog with Response JSON Message.

    } else {
      setState(() {
        visible = null;
        showDialogBoxWithMessage(message);
      });

      // Showing Alert Dialog with Response JSON Message.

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
      profilePic = message[1][0]['IMAGE'].toString();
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
      prefs.setString('profilePic', profilePic.toString());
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

  String? checkErrorFields(Phone, Pass) {
    if (Phone == '') {
      errorfield = 'Phone';
      _PhoneFocusNode.requestFocus();
    } else if (Phone.toString().substring(0, 3) == '+91') {
      _PhoneController.text = Phone.toString().substring(3);
    } else if (Pass == '') {
      errorfield = 'Password';
      _PasswordFocusNode.requestFocus();
    } else {
      errorfield = null;
    }
    return errorfield;
  }

  gotoSendOTPScreen(phone) async {
    var result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => OtpAuthenticationPage(phone: phone)),
    );
    print('this is crossing $result');
    if (result == true) {
      setState(() {
        visible = null;
      });
      Navigator.push(context, MaterialPageRoute(
          builder: (context) => CreatePasswordPage(phoneNumber: phone)));
    }
  }

}
