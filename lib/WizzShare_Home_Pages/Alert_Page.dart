import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'dart:convert';
import 'package:wizzridedriverapp/globals/globals.dart' as globals;

class IncomingAlertPage extends StatefulWidget {
  String? message;
  String? tid;

  IncomingAlertPage({super.key, this.message, this.tid});

  @override
  State<IncomingAlertPage> createState() => _IncomingAlertPageState();
}

class _IncomingAlertPageState extends State<IncomingAlertPage> {

  String response1 = "";
  late AudioPlayer player = AudioPlayer();


  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    // Set the release mode to keep the source after playback has completed.
    player.setReleaseMode(ReleaseMode.loop);
    _play();
  }


  _play() async {
    print("playing2");
    player.play(
      AssetSource( 'alarm_notification.mp3'),
      volume: 1.0,
    );
  }

  _stop() async {
    print("playing2");
    player.stop();
  }


  @override
  void dispose() {
    // TODO: implement dispose
    _stop();
    player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              SizedBox(height: 30,),
              Text("Incoming Alert",
                textScaler: TextScaler.linear(2),
                style: GoogleFonts.quicksand(
                  fontWeight: FontWeight.w900,
                ),
              ),
              SizedBox(height: 20,),
              Expanded(
                child: (widget.message != null)
                ? Center(
                  child: Text("${widget.message!}",
                    //textAlign: TextAlign.center,
                    overflow: TextOverflow.visible,
                    textScaler: TextScaler.linear(1.1),
                    style: GoogleFonts.quicksand(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                )
                : Container(),
              ),
              SizedBox(height: 60,),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    MaterialButton(
                        minWidth: 80,
                        height: 80,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(50),
                        ),
                        color: Colors.red,
                        onPressed: () {
                          setState(() {
                            response1 = 'REJECTED';
                          });

                          driverResponseSend("REJECTED");
                        },
                        child: (loading && response1 == 'REJECTED')
                            ? LoadingAnimationWidget.fourRotatingDots(color: Colors.white, size: 35)
                            : Icon(Icons.close, color: Colors.white, size: 35,)
                    ),
                    SizedBox(width: 10,),
                    MaterialButton(
                        minWidth: 80,
                        height: 80,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(50),
                        ),
                        color: Colors.green,
                        onPressed: () {
                          setState(() {
                            response1 = 'ACCEPTED';
                          });

                          driverResponseSend("ACCEPTED");
                        },
                        child: (loading && response1 == 'ACCEPTED')
                        ? LoadingAnimationWidget.fourRotatingDots(color: Colors.white, size: 35)
                        : Icon(Icons.done, color: Colors.white, size: 35,)
                    ),
                  ],
                ),
              ),
              SizedBox(height: 40,),
            ],
          ),
        ),
      ),
    );
  }

bool loading = false;

  driverResponseSend(resp) async {
    setState(() {
      loading = true;
    });
    var url = Uri.parse('https://www.wizzride.com/app/api/getSrcDestPickDrop.php');

    // Store all data with Param Name.
    var data = {
      'page' : 'updatedriveralertstatus',
      'captainAlertStatus' : resp,
      'TID' : widget.tid,
    };

    print('Json SEDING DATA - Logout  $data');
    // Starting Web API Call.
    var response = await http.post(url, body: json.encode(data));
    print('CHECK RESPONSE : ${response.body}');
    // Getting Server response into variable.
    var message = jsonDecode(response.body);

    print("results : $message");

    if (message == "UPDATED") {
      Navigator.pop(context);
    }

    setState(() {
      loading = false;
    });
  }
}

