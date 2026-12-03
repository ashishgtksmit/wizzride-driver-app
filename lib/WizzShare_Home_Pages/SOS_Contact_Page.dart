import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:lottie/lottie.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:wizzridedriverapp/Notifications/pushNotificationService.dart';
import 'package:wizzridedriverapp/globals/globals.dart' as globals;
import 'package:latlong2/latlong.dart' as latLng;

class SosContactPage extends StatefulWidget {
  const SosContactPage({super.key});

  @override
  State<SosContactPage> createState() => _SosContactPageState();
}

class _SosContactPageState extends State<SosContactPage> {

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    //delete later // only for testing
    //testNotification();
  }


  testNotification() async {
    var riderToken = await FirebaseMessaging.instance.getToken();
    var url = Uri.parse('https://www.wizzride.com/app/api/getSrcDestPickDrop.php');
    // Store all data with Param Name.
    var data = {
      'page': 'newnotification',
      'fcmToken': riderToken,
      'title': 'This is the Title',
      'body': 'This is the Test Body',
      'url': 'https://www.wizzride.com',
    };


    print("data :: $data");
    // Starting Web API Call.

    var response = await http.post(url, body: json.encode(data));

    //Getting Server response into variable.
    var message = jsonDecode(response.body);
    print("push Notification Message: $message");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.all(30),
        child: SingleChildScrollView(
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        sendSOSEmail("breakdown");
                      },
                      child: Container(
                        height: 130,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(width: 2, color: Colors.grey[300]!)
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
                          child: (sendingEmail && emailType == "breakdown") ?
                              Center(
                                child: Container(height: 40, width: 40,
                                    child: LoadingAnimationWidget.fourRotatingDots( color: Colors.black, size: 60)),
                              )
                          : Column(
                            children: [
                              Icon(Icons.build, size: 40, color: Colors.grey[800],),
                              SizedBox(height: 20,),
                              Text("Report\nBreakDown",
                                textAlign: TextAlign.center,
                                textScaler: TextScaler.linear(1.1),
                                style: GoogleFonts.quicksand(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 15,),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        sendSOSEmail("landslide");
                      },
                      child: Container(
                        height: 130,
                        decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(width: 2, color: Colors.grey[300]!)
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
                          child: (sendingEmail && emailType == "landslide") ?
                          Center(
                            child: Container(height: 40, width: 40,
                                child: LoadingAnimationWidget.fourRotatingDots( color: Colors.black, size: 60)),
                          )
                              : Column(
                            children: [
                              Icon(Icons.landslide, size: 40, color: Colors.grey[800],),
                              SizedBox(height: 20,),
                              Text("Report\nLandslides",
                                textAlign: TextAlign.center,
                                textScaler: TextScaler.linear(1.1),
                                style: GoogleFonts.quicksand(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20,),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        sendSOSEmail("future delays");
                      },
                      child: Container(
                        height: 130,
                        decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(width: 2, color: Colors.grey[300]!)
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
                          child: (sendingEmail && emailType == "future delays") ?
                          Center(
                            child: Container(height: 40, width: 40,
                                child: LoadingAnimationWidget.fourRotatingDots( color: Colors.black, size: 60)),
                          )
                              : Column(
                            children: [
                              Icon(Icons.watch_later_outlined, size: 40, color: Colors.grey[800],),
                              SizedBox(height: 20,),
                              Text("Report\nFuture Delays",
                                textAlign: TextAlign.center,
                                textScaler: TextScaler.linear(1.1),
                                style: GoogleFonts.quicksand(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 15,),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        _makePhoneCall('+917478493874');
                      },
                      child: Container(
                        height: 130,
                        decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(width: 2, color: Colors.grey[300]!)
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
                          child: Column(
                            children: [
                              Icon(Icons.support_agent, size: 40, color: Colors.grey[800],),
                              SizedBox(height: 20,),
                              Text("Customer Support Team",
                                textAlign: TextAlign.center,
                                textScaler: TextScaler.linear(1.1),
                                style: GoogleFonts.quicksand(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20,),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        _makePhoneCall('+91 90462 27830');
                      },
                      child: Container(
                        height: 130,
                        decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(width: 2, color: Colors.grey[300]!)
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
                          child: Column(
                            children: [
                              Icon(Icons.call_sharp, size: 40, color: Colors.grey[800],),
                              SizedBox(height: 20,),
                              Text("Call\nResource Team",
                                textAlign: TextAlign.center,
                                textScaler: TextScaler.linear(1.1),
                                style: GoogleFonts.quicksand(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri launchUri = Uri(
      scheme: 'tel',
      path: phoneNumber,
    );
    await launchUrl(launchUri);
  }

 bool sendingEmail = false;

  String emailType = "";

  sendSOSEmail(type) async {
    emailType = type;
    setState(() {
      sendingEmail = true;
    });
    var url = Uri.parse('https://www.wizzride.com/app/api/getSrcDestPickDrop.php');

    var data;
    if (type == "future delays")
      {
        data = {
          'page': 'sendemail',
          'message': 'ATTENTION Team !!! <br><br><br>'
              'Wizzride driver ${globals.userProfile?["name"]} is informing that he is facing delay in pick up.<br>'
              'Please ask Resource Team to check with the Driver about the cause of Delay & ETA.<br><br><br>'
              'Driver Details :<br><br>'
              '${globals.userProfile?["name"]}<br>'
              '${globals.userProfile?["phone"]}<br>'
              '${globals.userProfile?["carNo"]}<br>'
              '${globals.userProfile?["carType"]}<br><br><br>'
              'Please call the driver immediately.<br><br>'
              'Thanks & Regards,<br>'
              'Wizzy',
          'subjectname': 'URGENT- Driver ${globals.userProfile?["name"]} Reporting DELAY.',
          'fromaddress': 'customersupport@wizzride.com',
          'fromname': 'Wizzride App Notification',
          'toaddress': 'customersupport@wizzride.com',
          'toname': 'Customer Support Team',
          'ccaddress': 'attentionmail@wizzride.com',
          'ccname': 'Attention Mail',
          'bccaddress': '',
          'bccname': '',
          'attachmentname': '',
        };
      }
    else if (type == "landslide")
    {
      data = {
        'page': 'sendemail',
        'message': 'ATTENTION Team !!! <br><br><br>'
            'Wizzride driver ${globals.userProfile?["name"]} is informing that there is a Landslide.<br>'
            'Please ask Resource Team to check with the Driver about the landslide situation & ETA.<br><br><br>'
            'Driver Details :<br><br>'
            '${globals.userProfile?["name"]}<br>'
            '${globals.userProfile?["phone"]}<br>'
            '${globals.userProfile?["carNo"]}<br>'
            '${globals.userProfile?["carType"]}<br><br><br>'
            'Please call the driver immediately.<br><br>'
            'Thanks & Regards,<br>'
            'Wizzy',
        'subjectname': 'URGENT- Driver ${globals.userProfile?["name"]} Reporting LANDSLIDE.',
        'fromaddress': 'customersupport@wizzride.com',
        'fromname': 'Wizzride App Notification',
        'toaddress': 'customersupport@wizzride.com',
        'toname': 'Customer Support Team',
        'ccaddress': 'attentionmail@wizzride.com',
        'ccname': 'Attention Mail',
        'bccaddress': '',
        'bccname': '',
        'attachmentname': '',
      };
    }
    else if (type == "breakdown")
    {
      data = {
        'page': 'sendemail',
        'message': 'ATTENTION Team !!! <br><br><br>'
            'Wizzride driver ${globals.userProfile?["name"]} is informing that his CAR has a BREAKDOWN ISSUE.<br>'
            'Please ask Resource Team to check with the Driver about the breakdown & alternative measures.<br><br><br>'
            'Driver Details :<br><br>'
            '${globals.userProfile?["name"]}<br>'
            '${globals.userProfile?["phone"]}<br>'
            '${globals.userProfile?["carNo"]}<br>'
            '${globals.userProfile?["carType"]}<br><br><br>'
            'Please call the driver immediately.<br><br>'
            'Thanks & Regards,<br>'
            'Wizzy',
        'subjectname': 'URGENT- Driver ${globals.userProfile?["name"]} Reporting CAR BREAKDOWN.',
        'fromaddress': 'customersupport@wizzride.com',
        'fromname': 'Wizzride App Notification',
        'toaddress': 'customersupport@wizzride.com',
        'toname': 'Customer Support Team',
        'ccaddress': 'attentionmail@wizzride.com',
        'ccname': 'Attention Mail',
        'bccaddress': '',
        'bccname': '',
        'attachmentname': '',
      };
    }
    // Store all data with Param Name.


    // Starting Web API Call.
    var response = await http.post(url, body: json.encode(data));
    print('HAHA data : ${data}');
    // Getting Server response into variables.
    var message = jsonDecode(response.body);
    print('HAHA result : ${message}');
    setState(() {
      sendingEmail = false;
    });
    await showDialogBoxWithMessage("Email has been sent to the Support Team");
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
