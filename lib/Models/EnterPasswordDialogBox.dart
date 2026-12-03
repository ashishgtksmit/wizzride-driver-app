import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:lottie/lottie.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wizzridedriverapp/WizzShare_Login_Pages/Login_Page_1.dart';

import 'package:wizzridedriverapp/globals/globals.dart' as globals;
import 'dart:convert';

class EnterPasswordDialogBox extends StatefulWidget {
  const EnterPasswordDialogBox({super.key});

  @override
  State<EnterPasswordDialogBox> createState() => _EnterPasswordDialogBoxState();
}

class _EnterPasswordDialogBoxState extends State<EnterPasswordDialogBox> {
  final passwordController = TextEditingController();
  final reasonController = TextEditingController();
  final passwordNode = FocusNode();
  bool deleting = false;

  bool hidePassword = true;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    passwordNode.requestFocus();
  }

  logout(phone) async {

    // SERVER API URL
    var url = Uri.parse(globals.apiUrl);

    // Store all data with Param Name.
    var data = {'page': 'logout', 'userAppId': phone};
    print('Json SEDING DATA - Logout  $data');
    // Starting Web API Call.
    var response = await http.post(url, body: json.encode(data));
    print('CHECK RESPONSE : ${response.body}');
    // Getting Server response into variable.
    var message = jsonDecode(response.body);
    print('CHECK RESPONSE : ${message}');
    // If the Response Message is Matched.
    if (message[0] == 'LOGOUT_SUCCESS') {
      print('Json - Logout Success $message');



      SharedPreferences prefs = await SharedPreferences.getInstance();
      prefs.remove('email');
      prefs.remove('phone');
      prefs.remove('name');
      prefs.remove('gender');
      prefs.remove('profilePic');
      prefs.remove('referCode');
      prefs.remove('referrerCode');
      prefs.remove('refBalance');
      prefs.remove('refEarningsITD');

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => LogInPage1()),
            (Route<dynamic> route) => false, // Removes all previous routes
      );
    } else {


      // Showing Alert Dialog with Response JSON Message.
      await showDialogBoxWithMessage("Error while Logging Out");
    }
  }

  deletePermanentlyUser() async{
    setState(() {
      deleting = true;
    });
    var url = Uri.parse(globals.apiUrl);
    // Store all data with Param Name.
    var data = {
      'page': 'deletedriverappuser',
      'userAppId' : globals.userProfile?['phone'],
      'password' : passwordController.text.trim(),
      'deletionReason' : reasonController.text.trim(),
    };


    print("==>> data  $data");
    // Starting Web API Call.
    var response = await http.post(url, body: json.encode(data));

    // Getting Server response into variable.
    var message = jsonDecode(response.body);

    print("==>> $message");

    if (message == "DELETED") {
      var res = await showDialogBoxWithMessage("Your Account has been permanently deleted.");
      var phone = globals.userProfile?['phone'];
      //globals.isLoggedIn = false;
      globals.userProfile = null;
      print('LOGGED OUT');
      logout(phone);
    }
    else {
      showDialogBoxWithMessage(message);
    }

    setState(() {
      deleting = false;
    });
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


  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("Confirm Password to Delete Your Account",
              textScaler: TextScaler.linear(1),
              textAlign: TextAlign.center,
              style: GoogleFonts.quicksand(
                fontWeight: FontWeight.w700,
                color: Colors.grey[800],
              ),
            ),
            SizedBox(height: 30,),
            Row(
              children: [
                Text("Password",
                  textScaler: TextScaler.linear(0.8),
                  style: GoogleFonts.quicksand(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: Colors.grey[200],
              ),
              child: Stack(
                children: [
                  TextFormField(
                    focusNode: passwordNode,
                    controller: passwordController,
                    style: GoogleFonts.quicksand(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: Colors.grey[900],
                    ),
                    obscureText: hidePassword,
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(horizontal: 15,),
                      hintText: "Enter you password",
                      hintStyle: GoogleFonts.quicksand(
                        fontWeight: FontWeight.w500,
                        fontSize: 14,
                      ),
                    ),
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
                  ),
                ],
              ),
            ),
            SizedBox(height: 20,),
            Row(
              children: [
                Text("Reason",
                  textScaler: TextScaler.linear(0.8),
                  style: GoogleFonts.quicksand(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: Colors.grey[200],
              ),
              child: TextFormField(
                controller: reasonController,
                maxLines: 5,
                textCapitalization: TextCapitalization.sentences,
                style: GoogleFonts.quicksand(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  color: Colors.grey[900],
                ),
                decoration: InputDecoration(
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                  hintText: "Enter reason for Deleting Account",
                  hintStyle: GoogleFonts.quicksand(
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
            SizedBox(height: 20,),
            MaterialButton(
              minWidth: MediaQuery.of(context).size.width,
              onPressed: () {
                deletePermanentlyUser();
              },
              color: Colors.red[800],
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              height: 45,
              padding: EdgeInsets.symmetric(horizontal: 20),
              child:
              (deleting == true)
                  ? SizedBox(height: 10, width: 10, child: CircularProgressIndicator( strokeWidth: 1, color: Colors.white, backgroundColor: Colors.transparent,))
                  : Text("Confirm Delete", textScaler: TextScaler.linear(1.1), style: GoogleFonts.quicksand(
                fontWeight: FontWeight.w600, color: Colors.white,
              ),),
            )
          ],
        ),
      ),
    );
  }
}
