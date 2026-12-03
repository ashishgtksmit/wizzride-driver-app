import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:wizzridedriverapp/Models/DialogBox.dart';
import 'package:wizzridedriverapp/globals/globals.dart' as globals;
import 'package:http/http.dart' as http;

class OtpAuthenticationPage extends StatefulWidget {
  var phone;

  OtpAuthenticationPage({
    Key? key,
    required this.phone
  });

  @override
  State<OtpAuthenticationPage> createState() => _OtpAuthenticationPageState();
}

class _OtpAuthenticationPageState extends State<OtpAuthenticationPage> {

  final _OTP1 = TextEditingController();
  final _OTP2 = TextEditingController();
  final _OTP3 = TextEditingController();
  final _OTP4 = TextEditingController();
  final _OTP1Node = FocusNode();
  final _OTP2Node = FocusNode();
  final _OTP3Node = FocusNode();
  final _OTP4Node = FocusNode();

  bool resendOTPAllow = true;

  int _remainingSecs = 30; // Countdown time in seconds
  Timer? _timer ;
  int? systemOTP;


  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _OTP1.text = " ";
    _OTP2.text = " ";
    _OTP3.text = " ";
    _OTP4.text = " ";

    sendOTP();
  }

  sendOTP() async {
    //var url = Uri.parse('https://www.wizzride.com/app/api/getSrcDestPickDrop.php');
    setState(() {
      _OTP1.text = " ";
      _OTP2.text = " ";
      _OTP3.text = " ";
      _OTP4.text = " ";
    });
    _OTP1Node.requestFocus();

    var url = Uri.parse(globals.apiUrl);

    // Store all data with Param Name.
    var data = {'page': 'signup', 'type': 'otpcall', 'APPID': widget.phone};

    print('Json - OTP Data $data');
    // Starting Web API Call.
    var response = await http.post(url, body: json.encode(data));
    // Getting Server response into variable.
    var message = jsonDecode(response.body);
    print('Json - OTP Success1 $message');

    if(message != null) {
      _startCountdown();
      systemOTP = message;
    }
    else {
      showDialog(context: context, builder: (context) => DialogBox(message: "Error while Sending OTP"));
    }
  }

  _startCountdown() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      print("yes ${_remainingSecs}");
      if (_remainingSecs > 0) {
        if(mounted)
        {
          setState(() {
            _remainingSecs--;
          });
        }
      } else {
        _timer!.cancel(); // Stop the timer when it reaches 0
      }
    });
  }

  @override
  void dispose() {
    // TODO: implement dispose
    print("dispose");
    _timer?.cancel();
    super.dispose();
  }

  submitOTP() {
    String userOTP = _OTP1.text.trim() + _OTP2.text.trim() + _OTP3.text.trim() + _OTP4.text.trim() ;

    print("---> UserOTP : $userOTP");

    if(systemOTP != null) {
      if (systemOTP == int.parse(userOTP)) {
        //OTP matched
        if(_remainingSecs > 0) {
          _timer?.cancel();
        }
        //Navigator.push(context, MaterialPageRoute(builder: (context) => ResetPasswordPage(phone: widget.phone,)));
        Navigator.pop(context, true);
      }
      else {
        showDialog(context: context, builder: (context) => DialogBox(message: "OTP not Matching."));
      }
    }
    else {
      showDialog(context: context, builder: (context) => DialogBox(message: "Error while sending OTP to Registered Mobile No."));
    }

  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Container(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 50,),
                Row(
                  children: [
                    IconButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        icon: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              color: Colors.grey[800],
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(10),
                              child: Icon(Icons.arrow_back, color: Colors.white,),
                            ))),
                    SizedBox(
                      width: 30,
                    ),
                    Text("OTP Authentication",
                      textScaler: TextScaler.linear(1.6),
                      style: GoogleFonts.quicksand(
                        fontWeight: FontWeight.w800,
                        color: Colors.grey[800],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10,),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 30),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      //mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("A One-Time-Password (OTP) has been sent to your registered mobile number.",
                          textScaler: TextScaler.linear(1),
                          style: GoogleFonts.quicksand(
                            fontWeight: FontWeight.w600,
                            color: Colors.grey[800],
                          ),
                        ),
                        SizedBox(height: 30,),
                        Text("Check and enter the same below.",
                          textScaler: TextScaler.linear(1),
                          style: GoogleFonts.quicksand(
                            fontWeight: FontWeight.w600,
                            color: Colors.grey[800],
                          ),
                        ),
                        SizedBox(height: 40,),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            Container(
                              width:55,
                              decoration: BoxDecoration(
                                color: Colors.grey[100],
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(10),
                                child: TextFormField(
                                  keyboardType: TextInputType.number,
                                  //obscureText: (_OTP1.text.trim().length > 0) ? true : false,
                                  style: GoogleFonts.quicksand(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.grey[800],
                                  ),
                                  controller: _OTP1,
                                  focusNode: _OTP1Node,
                                  decoration: const InputDecoration(
                                      isDense: true,
                                      border: InputBorder.none,
                                      contentPadding: EdgeInsets.symmetric(horizontal: 10)
                                  ),
                                  onChanged: (digit) {
                                    var temp = digit.toString().replaceAll(" ", "");
                                    if (temp.length > 0) {
                                      setState(() {
                                        _OTP1.text = temp.substring(temp.length - 1);
                                      });
                                      _OTP2Node.requestFocus();
                                      print("sssss ${_OTP1.text}");
                                    }
                                    else if (temp.length == 0) {
                                      _OTP1.text = '';
                                    }
                                  },
                                ),
                              ),
                            ),
                            Container(
                              width:55,
                              decoration: BoxDecoration(
                                color: Colors.grey[100],
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(10),
                                child: TextFormField(
                                  keyboardType: TextInputType.number,
                                  style: GoogleFonts.quicksand(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.grey[800],
                                  ),
                                  controller: _OTP2,
                                  focusNode: _OTP2Node,
                                  decoration: InputDecoration(
                                      isDense: true,
                                      border: InputBorder.none,
                                      contentPadding: EdgeInsets.symmetric(horizontal: 10)
                                  ),
                                  onChanged: (digit) {
                                    var temp = digit.toString().replaceAll(" ", "");
                                    if (temp.length > 0) {
                                      setState(() {
                                        _OTP2.text = temp.substring(temp.length - 1);
                                      });
                                      _OTP3Node.requestFocus();
                                      print("sssss ${_OTP2.text}");
                                    }
                                    else if (temp.length == 0) {
                                      FocusScope.of(context).previousFocus();
                                      _OTP1.text = ' ';
                                      _OTP2.text = ' ';
                                    }
                                  },
                                ),
                              ),
                            ),
                            Container(
                              width:55,
                              decoration: BoxDecoration(
                                color: Colors.grey[100],
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(10),
                                child: TextFormField(
                                  keyboardType: TextInputType.number,
                                  style: GoogleFonts.quicksand(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.grey[800],
                                  ),
                                  controller: _OTP3,
                                  focusNode: _OTP3Node,
                                  decoration: InputDecoration(
                                      isDense: true,
                                      border: InputBorder.none,
                                      contentPadding: EdgeInsets.symmetric(horizontal: 10)
                                  ),
                                  onChanged: (digit) {
                                    var temp = digit.toString().replaceAll(" ", "");
                                    if (temp.length > 0) {
                                      setState(() {
                                        _OTP3.text = temp.substring(temp.length - 1);
                                      });
                                      _OTP4Node.requestFocus();
                                      print("sssss ${_OTP3.text}");
                                    }
                                    else if (temp.length == 0) {
                                      FocusScope.of(context).previousFocus();
                                      _OTP2.text = ' ';
                                      _OTP3.text = ' ';
                                    }
                                  },
                                ),
                              ),
                            ),
                            Container(
                              width:55,
                              decoration: BoxDecoration(
                                color: Colors.grey[100],
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(10),
                                child: TextFormField(
                                  keyboardType: TextInputType.number,
                                  style: GoogleFonts.quicksand(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.grey[800],
                                  ),
                                  controller: _OTP4,
                                  focusNode: _OTP4Node,
                                  decoration: InputDecoration(
                                      isDense: true,
                                      border: InputBorder.none,
                                      contentPadding: EdgeInsets.symmetric(horizontal: 10)
                                  ),
                                  onChanged: (digit) {
                                    var temp = digit.toString().replaceAll(" ", "");
                                    if (temp.length > 0) {
                                      setState(() {
                                        _OTP4.text = temp.substring(temp.length - 1);
                                      });
                                      FocusScope.of(context).unfocus();
                                      if (
                                      _OTP1.text.length > 0 &&
                                          _OTP2.text.length > 0 &&
                                          _OTP3.text.length > 0 &&
                                          _OTP4.text.length > 0
                                      )
                                      {
                                        submitOTP();
                                      }
                                      print("sssss ${_OTP4.text}");
                                    }
                                    else if (temp.length == 0) {
                                      FocusScope.of(context).previousFocus();
                                      _OTP4.text = ' ';
                                      _OTP3.text = ' ';
                                    }
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 40,),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text("Did NOT receive OTP ?",
                              textScaler: TextScaler.linear(1),
                              style: GoogleFonts.quicksand(
                                fontWeight: FontWeight.w600,
                                color: Colors.grey[800],
                              ),
                            ),
                            SizedBox(
                              height: 20,
                              child: (_remainingSecs == 0)
                                  ? MaterialButton(
                                  minWidth: 20,
                                  height: 30,
                                  color: Colors.green[200],
                                  elevation: 1,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  onPressed: () async {
                                    sendOTP();
                                  }, child: Text(
                                "Resend",
                                textScaler: TextScaler.linear(0.8),
                                style: GoogleFonts.quicksand(
                                  fontWeight: FontWeight.w700,
                                  color: Colors.grey[900],
                                ),
                              )
                              )
                                  : Container(
                                  height: 30,
                                  decoration: BoxDecoration(
                                    color: Colors.green[050],
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  padding: EdgeInsets.zero,
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 10),
                                    child: Center(
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 5),
                                        child: Text(
                                          "Resend",
                                          textScaler: TextScaler.linear(0.8),
                                          style: GoogleFonts.quicksand(
                                            fontWeight: FontWeight.w500,
                                            color: Colors.grey[500],
                                          ),
                                        ),
                                      ),
                                    ),
                                  )
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 30,),

                        (_remainingSecs > 0)
                            ? Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text("You can now Resend OTP in : ",
                              textScaler: TextScaler.linear(1),
                              style: GoogleFonts.quicksand(
                                fontWeight: FontWeight.w600,
                                color: Colors.red[800],
                              ),
                            ),
                            Text(_remainingSecs.toString() + " s",
                              textScaler: TextScaler.linear(1),
                              style: GoogleFonts.quicksand(
                                fontWeight: FontWeight.w600,
                                color: Colors.red[800],
                              ),
                            ),
                          ],
                        ) : Container(),
                      ],
                    ),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
