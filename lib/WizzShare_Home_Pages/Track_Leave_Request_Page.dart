import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:lottie/lottie.dart';
import 'package:wizzridedriverapp/WizzShare_Home_Pages/Home_Page_Main.dart';
import 'dart:convert';
import 'package:wizzridedriverapp/globals/globals.dart' as globals;

class TrackLeaveRequest extends StatefulWidget {
  const TrackLeaveRequest({super.key});

  @override
  State<TrackLeaveRequest> createState() => _TrackLeaveRequestState();
}

class _TrackLeaveRequestState extends State<TrackLeaveRequest> {

  final DateFormat formatter = DateFormat('E, d MMM, yyyy');

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    fetchDriverLeaveDetails();
  }

  bool loading = false;
  List leaveList = [];

  fetchDriverLeaveDetails() async {
    setState(() {
      loading = true;
    });
    // SERVER API URL
    var url = Uri.parse('https://www.wizzride.com/app/api/getSrcDestPickDrop.php');

    // Store all data with Param Name.
    var data = {
      "page" : "getallleavefordriver",
      "driverId" : globals.userProfile?["phone"],
    };
    print('Json SEDING DATA - getallleavefordriver  $data');
    // Starting Web API Call.
    var response = await http.post(url, body: json.encode(data));
    // Getting Server response into variable.
    var message = jsonDecode(response.body);
    print('CHECK getallleavefordriverRESPONSE : ${message}');

    if (message.toString().contains("LEAVEDATE:")) {
      leaveList = message;
    }
    else {
      showDialogBoxWithMessage(message);
    }
    setState(() {
      loading = false;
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
                                  child:  Text("${message.toString()}",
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
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
          child: Column(
            children: [
              Row(
                children: [
                  IconButton(onPressed: () { Navigator.pop(context); }, icon: Icon(Icons.arrow_back_ios, size: 20,)),
                  Expanded(child: Text("Leave Request Status", textAlign: TextAlign.center, textScaler: TextScaler.linear(1.2), style: GoogleFonts.quicksand(fontWeight: FontWeight.w700),)),
                  SizedBox(width: 20,),
                ],
              ),
              SizedBox(height: 30,),
              (loading)
              ? Expanded(child: Center(child: LoadingAnimationWidget.fourRotatingDots(color: Colors.black, size: 60)))
              : (leaveList.isEmpty)
              ? Expanded(
                child: Center(
                  child: Text("No Leave Requests Found.",
                    textScaler: TextScaler.linear(1.1),
                    style: GoogleFonts.quicksand(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              )
              : Expanded(
                child: ListView.separated(
                  shrinkWrap: true,
                    padding: EdgeInsets.symmetric(horizontal: 20, ),
                    itemBuilder: (context, index) {
                      return Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(width: 1, color: Colors.grey[200]!),
                          color: Colors.grey[050],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 15),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text("Applied On : " + formatter.format(DateTime.parse(leaveList[index]["APPLIEDON"])),
                                    textScaler: TextScaler.linear(1),
                                    textAlign: TextAlign.end,
                                    style: GoogleFonts.quicksand(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(leaveList[index]["STATUS"],
                                    textScaler: TextScaler.linear(1),
                                    style: GoogleFonts.quicksand(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 10,),
                              Divider(thickness: 0.5, height: 0.5, color: Colors.grey[300],),
                              SizedBox(height: 10,),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(leaveList[index]["LEAVEDATE"],
                                    textScaler: TextScaler.linear(1),
                                    style: GoogleFonts.quicksand(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                
                                ],
                              ),
                              SizedBox(height: 15,),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text("No. of Days : ${leaveList[index]["NOOFDAYS"]}",
                                    textScaler: TextScaler.linear(1),
                                    style: GoogleFonts.quicksand(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                
                                ],
                              ),
                              SizedBox(height: 15,),
                              Text("Reason : ${leaveList[index]["REASON"]}",
                                overflow: TextOverflow.visible,
                                textScaler: TextScaler.linear(1),
                                style: GoogleFonts.quicksand(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                    separatorBuilder: (context, index) {
                      return SizedBox(height: 10,);
                    },
                    itemCount: leaveList.length,
                ),
              ),
            ],
          )
      ),
    );
  }
}
