import 'dart:developer';
import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
//import 'package:qrscan/qrscan.dart' as scanner;
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shimmer_animation/shimmer_animation.dart';
import 'package:smooth_star_rating_null_safety/smooth_star_rating_null_safety.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:wizzridedriverapp/WizzShare_Home_Pages/QRScanner.dart';
import '../configMaps.dart';
import '../main.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:wizzridedriverapp/globals/globals.dart' as globals;

class ViewPassengerList extends StatefulWidget {
  @override
  _ViewPassengerListState createState() => _ViewPassengerListState();
}

class _ViewPassengerListState extends State<ViewPassengerList>  with SingleTickerProviderStateMixin{

  String? qrCodeResult ;
  var visible = '';
  List<List> MyList = [];
  List finalList = [];
  var statusToBeShown;

  int? index1;

  var status = 'PENDING';


  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri launchUri = Uri(
      scheme: 'tel',
      path: phoneNumber,
    );
    await launchUrl(launchUri);
  }


  Offset position = Offset(20, 100); // initial position
  late AnimationController _controller;
  late Animation<Offset> _animation;

  @override
  void initState()  {
    // TODO: implement initState
    super.initState();
    index1 = -1;
    _controller =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 300));

    viewPassengerList();
  }

  void _snapToSide(Size screenSize) {
    const double margin = 16; // keep some padding from screen edge

    // Check middle of the screen
    final double screenMiddle = screenSize.width / 2;

    // Decide nearest horizontal side (left or right)
    double targetX =
    (position.dx < screenMiddle) ? margin : screenSize.width - margin - 56;

    // Clamp Y so button doesn’t go out of screen
    double targetY = position.dy.clamp(
      margin,
      screenSize.height - margin - 56,
    );

    // Animate to target position
    _animation =
        Tween<Offset>(begin: position, end: Offset(targetX, targetY)).animate(
          CurvedAnimation(parent: _controller, curve: Curves.easeOut),
        );

    _controller.reset();
    _controller.forward();

    _controller.addListener(() {
      setState(() {
        position = _animation.value;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;


    return Scaffold(
        body: Stack(
          children: [
            (visible == 'PLEASE WAIT..FETCHING LIST')
            ? Center(child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
            Text("Passenger List",
              textScaler: TextScaler.linear(1.2),
              style: GoogleFonts.quicksand(
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 5,),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text("Loading",
                  textScaler: TextScaler.linear(1.5),
                  style: GoogleFonts.quicksand(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(width: 10,),
                LoadingAnimationWidget.progressiveDots(color: Colors.black, size: 20),
              ],
            ),
            SizedBox(height: 20,),
            LoadingAnimationWidget.staggeredDotsWave(color: Colors.black, size: 80),
                  ],
                ))
            : (finalList.isEmpty)
                ? Center(
                child: Text("No List Available",
              textScaler: TextScaler.linear(1.5),
              style: GoogleFonts.quicksand(
                fontWeight: FontWeight.w700,
              ),
            ))
            : ListView.separated(
            padding: const EdgeInsets.all(8),
            //itemCount: MyList.length,
            itemCount: finalList.length,
            itemBuilder: (context, index) {
              if (finalList[index]["BOARDINGSTATUS"] == null)
              {
                finalList[index]["BOARDINGSTATUS"] = 'PENDING';
              }
              return Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(width: 1, color: Colors.grey[200]!),
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      blurRadius: 3,
                      color: Colors.grey[100]!,
                      offset: Offset(0, 1),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20.0, horizontal: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('${index+1}.',
                                          textScaleFactor: 1.1,
                                          style: GoogleFonts.quicksand(
                                              fontWeight: FontWeight.w600,
                                          )
                                      ),
                                      SizedBox(width: 5,),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(finalList[index]["PASSENGERNAME"],
                                              textScaleFactor: 1.1,
                                              overflow: TextOverflow.ellipsis,
                                              style: GoogleFonts.quicksand(
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            SizedBox(height: 5,),
                                            Row(
                                              children: [
                                                SmoothStarRating(
                                                  color: Colors.amber,
                                                  borderColor: Colors.amber,
                                                  rating: double.parse((finalList[index]["CUSTOMERRATING"] == null) ? "0" : finalList[index]["CUSTOMERRATING"].toString()) - 0.1,
                                                  allowHalfRating: true,
                                                  size: 18, spacing: -2,
                                                ),
                                                SizedBox(width: 5,),
                                                Text("${(finalList[index]["CUSTOMERRATING"] == null) ? "NA" : NumberFormat("0.#").format(double.parse(finalList[index]["CUSTOMERRATING"].toString()))} / 5",
                                                  textScaler: TextScaler.linear(1),
                                                  style: GoogleFonts.quicksand(
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                )
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(width: 10,),
                                (index1 == index)
                                    ? SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: LoadingAnimationWidget.staggeredDotsWave(color: Colors.red, size: 20),
                                )
                                    : (finalList[index]["CUSTOMERREVIEW"] == "Y")
                                    ? Text(
                                  'DROPPED',
                                  textScaler: TextScaler.linear(1),
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.quicksand(
                                    color: Colors.black,
                                    fontWeight: FontWeight.w900,
                                  ),
                                )
                                : Text(
                                  '${finalList[index]["BOARDINGSTATUS"]}',
                                  textScaler: TextScaler.linear(1),
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.quicksand(
                                    color: (finalList[index]["BOARDINGSTATUS"] == "BOARDED")
                                        ? Colors.green
                                        : Colors.red,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),

                              ],
                            ),
                            SizedBox(
                              height: 20,
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  width: MediaQuery.of(context).size.width / 4,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('Pickup Point',
                                        textScaler: TextScaler.linear(0.9),
                                        style: GoogleFonts.quicksand(
                                          fontWeight: FontWeight.w600,
                                          color: Colors.grey[800],
                                        ),
                                      ),
                                      SizedBox(height: 5,),
                                      Text('Pickup Time',
                                        textScaler: TextScaler.linear(0.9),
                                        style: GoogleFonts.quicksand(
                                          fontWeight: FontWeight.w600,
                                          color: Colors.grey[800],
                                        ),
                                      ),
                                      SizedBox(height: 5,),
                                      Text('Seat No.',
                                        textScaler: TextScaler.linear(0.9),
                                        style: GoogleFonts.quicksand(
                                          fontWeight: FontWeight.w600,
                                          color: Colors.grey[800],
                                        ),
                                      ),
                                      SizedBox(height: 5,),
                                      Text('PNR',
                                        textScaler: TextScaler.linear(0.9),
                                        style: GoogleFonts.quicksand(
                                          fontWeight: FontWeight.w600,
                                          color: Colors.grey[800],
                                        ),
                                      ),
                                      SizedBox(height: 5,),
                                      Text('Drop Point',
                                        textScaler: TextScaler.linear(0.9),
                                        style: GoogleFonts.quicksand(
                                          fontWeight: FontWeight.w600,
                                          color: Colors.grey[800],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(width: 5,),
                                Column(
                                  children: [
                                    Text(':',
                                      overflow: TextOverflow.ellipsis,
                                      textScaler: TextScaler.linear(0.9),
                                      style: GoogleFonts.quicksand(
                                        fontWeight: FontWeight.w600,
                                        color: Colors.grey[800],
                                      ),
                                    ),
                                    SizedBox(height: 5,),
                                    Text(':',
                                      overflow: TextOverflow.ellipsis,
                                      textScaler: TextScaler.linear(0.9),
                                      style: GoogleFonts.quicksand(
                                        fontWeight: FontWeight.w600,
                                        color: Colors.grey[800],
                                      ),
                                    ),
                                    SizedBox(height: 5,),
                                    Text(':',
                                      overflow: TextOverflow.ellipsis,
                                      textScaler: TextScaler.linear(0.9),
                                      style: GoogleFonts.quicksand(
                                        fontWeight: FontWeight.w600,
                                        color: Colors.grey[800],
                                      ),
                                    ),
                                    SizedBox(height: 5,),
                                    Text(':',
                                      overflow: TextOverflow.ellipsis,
                                      textScaler: TextScaler.linear(0.9),
                                      style: GoogleFonts.quicksand(
                                        fontWeight: FontWeight.w600,
                                        color: Colors.grey[800],
                                      ),),
                                    SizedBox(height: 5,),
                                    Text(':',
                                      overflow: TextOverflow.ellipsis,
                                      textScaler: TextScaler.linear(0.9),
                                      style: GoogleFonts.quicksand(
                                        fontWeight: FontWeight.w600,
                                        color: Colors.grey[800],
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(width: 5,),
                                Expanded(
                                  child: Container(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisAlignment: MainAxisAlignment.start,
                                      children: [
                                        Text("${finalList[index]["PICKUPLOC"]}",
                                          overflow: TextOverflow.ellipsis,
                                          textScaler: TextScaler.linear(0.9),
                                          style: GoogleFonts.quicksand(
                                            fontWeight: FontWeight.w600,
                                            color: Colors.grey[800],
                                          ),
                                        ),
                                        SizedBox(height: 5,),
                                        Text(finalList[index]["DEPARTURETIME"],
                                          overflow: TextOverflow.ellipsis,
                                          textScaler: TextScaler.linear(0.9),
                                          style: GoogleFonts.quicksand(
                                            fontWeight: FontWeight.w600,
                                            color: Colors.grey[800],
                                          ),
                                        ),
                                        SizedBox(height: 5,),
                                        Text(finalList[index]["SEATNO"],
                                          overflow: TextOverflow.ellipsis,
                                          textScaler: TextScaler.linear(0.9),
                                          style: GoogleFonts.quicksand(
                                            fontWeight: FontWeight.w600,
                                            color: Colors.grey[800],
                                          ),
                                        ),
                                        SizedBox(height: 5,),
                                        Text(finalList[index]["PNR"],
                                          overflow: TextOverflow.ellipsis,
                                          textScaler: TextScaler.linear(0.9),
                                          style: GoogleFonts.quicksand(
                                            fontWeight: FontWeight.w600,
                                            color: Colors.grey[800],
                                          ),
                                        ),
                                        SizedBox(height: 5,),
                                        Text(finalList[index]["DROPLOC"],
                                          overflow: TextOverflow.ellipsis,
                                          textScaler: TextScaler.linear(0.9),
                                          style: GoogleFonts.quicksand(
                                            fontWeight: FontWeight.w600,
                                            color: Colors.grey[800],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      (finalList[index]["CUSTOMERREVIEW"] == "N")
                      ? Column(
                        children: [
                          SizedBox(height: 30,),
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(width: 1, color: Colors.grey[300]!),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    children: [
                                      IconButton(
                                        padding: EdgeInsets.zero,
                                        icon: CircleAvatar(
                                          backgroundColor: Colors.green[900],
                                          child: Icon(Icons.call,
                                            color: Colors.white,
                                            size: 20,
                                          ),
                                        ),
                                        onPressed: () async {
                                          setState(() {
                                            _makePhoneCall('${finalList[index]["PASSENGERNUM"]}');
                                          });
                                        },
                                      ),
                                      Text('Primary',
                                        textScaler: TextScaler.linear(0.9),
                                        style: GoogleFonts.quicksand(
                                          color: Colors.grey[900],
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Column(
                                    children: [
                                      IconButton(
                                        padding: EdgeInsets.zero,
                                        icon: CircleAvatar(
                                          backgroundColor: Colors.green[600],
                                          child: Icon(Icons.call,
                                            color: Colors.white,
                                            size: 20,
                                          ),
                                        ),
                                        onPressed: (){
                                          setState(() {
                                            _makePhoneCall('${finalList[index]["PASSENGERALTNUM"]}');
                                          });
                                        },
                                      ),
                                      Text('Alternate',
                                        textScaler: TextScaler.linear(0.9),
                                        style: GoogleFonts.quicksand(
                                          color: Colors.grey[900],
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Column(
                                    children: [
                                      IconButton(
                                        padding: EdgeInsets.zero,
                                        icon: CircleAvatar(
                                          backgroundColor: (finalList[index]["BOARDINGSTATUS"] != "BOARDED" && sendingEmailIndex == -1) ? Colors.red[900] :  Colors.red[300],
                                          child: (sendingEmailIndex == index) ? Container(height: 20, width: 20, child: CircularProgressIndicator( strokeWidth: 2, color: Colors.white, backgroundColor: Colors.transparent,)) : Icon(Icons.close,
                                            color: Colors.white,
                                            size: 20,
                                          ),
                                        ),
                                        onPressed: () async {
                                          if (sendingEmailIndex == -1) {
                                            if (finalList[index]["BOARDINGSTATUS"] != "BOARDED") {
                                              await requestNoShow(index, finalList[index]);
                                              showDialogBoxWithMessage("Message sent for NO-SHOW.");
                                            }
                                            else {
                                              showDialogBoxWithMessage("This passenger has already boarded.");
                                            }
                                          }
                                          else {
                                            showDialogBoxWithMessage("NO Show has been sent already.");
                                          }
                                        },
                                      ),
                                      Text('No Show',
                                        textScaler: TextScaler.linear(0.9),
                                        style: GoogleFonts.quicksand(
                                          color: Colors.grey[900],
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                  (finalList[index]["BOARDINGSTATUS"] == "BOARDED")
                                  ? Column(
                                    children: [
                                      IconButton(
                                        padding: EdgeInsets.zero,
                                        icon: CircleAvatar(
                                          backgroundColor: Colors.black,
                                          child: Icon(Icons.done,
                                            color: Colors.white,
                                            size: 20,
                                          ),
                                        ),
                                        onPressed: () async {
                                          var res = await giveReviewToPassenger(finalList[index], context);
                                          if (res == "UPDATED") {
                                            setState(() {
                                              finalList[index]["CUSTOMERREVIEW"] = "Y";
                                            });
                                          }
                                        },
                                      ),
                                      Text('Drop',
                                        textScaler: TextScaler.linear(0.9),
                                        style: GoogleFonts.quicksand(
                                          color: Colors.grey[900],
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  )
                                  : Column(
                                    children: [
                                      IconButton(
                                        padding: EdgeInsets.zero,
                                        icon: CircleAvatar(
                                          backgroundColor: (finalList[index]["BOARDINGSTATUS"] != "BOARDED") ? Colors.blue[900] : Colors.blue[300],
                                          child: Icon(Icons.qr_code,
                                            color: Colors.white,
                                            size: 20,
                                          ),
                                        ),
                                        onPressed: () async {
                                          if (finalList[index]["BOARDINGSTATUS"] != "BOARDED") {
                                            var stat = await Permission.camera.status;
                                            if (stat.isGranted) {
                                              qrCodeResult = await Navigator.push(context, MaterialPageRoute(builder: (context)=> QRViewExample()));
                                              print("check this qr code -- $qrCodeResult vs ${finalList[index]["PNR"]}");
                                              if (qrCodeResult != null) {
                                                if (finalList[index]["PNR"] == qrCodeResult) {
                                                  setState(() {
                                                    index1 = index;
                                                  });
                                                  status = await updatePassengerStatus(qrCodeResult, 'BOARDED');
                                                  setState(() {
                                                    index1 = -1;
                                                  });
                                                  print("Status: ${status}");
                                                  if (status == "DONE")
                                                  {
                                                    print("hope its working :: ${finalList[index]["PASSENGERNUM"]}");

                                                    finalList[index]["BOARDINGSTATUS"] = 'BOARDED';
                                                    print(
                                                        "boarded setstate2 ::: $status ");
                                                    setState(() {
                                                    });
                                                  }
                                                }
                                                else {
                                                  showDialogBoxWithMessage("Ticket Not Matched");
                                                }
                                              }
                                            }
                                            else
                                            {
                                              showDialogBoxAskingPermission("You need to grant permission for Camera.");
                                            }
                                          }
                                          else {
                                            showDialogBoxWithMessage("This passenger has already boarded.");
                                          }
                                        },
                                      ),
                                      Text('Scan',
                                        textScaler: TextScaler.linear(0.9),
                                        style: GoogleFonts.quicksand(
                                          color: Colors.grey[900],
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ) : Container(),
                    ],
                  ),
                ),
              );
            },
            separatorBuilder: (context, index) {
              return SizedBox(height: 15);
            }
                ),


            Positioned(
              right: position.dx,
              bottom: position.dy,
              child: GestureDetector(
                onPanUpdate: (details) {
                  setState(() {
                    position -= details.delta; // update position while dragging
                  });
                },
                onPanEnd: (_) {
                  _snapToSide(screenSize);
                },
                child: MaterialButton(
                    onPressed: () {
                      viewPassengerList();
                    },
                    elevation: 10,
                    highlightColor: Colors.cyan[100],
                    shape: RoundedRectangleBorder(
                      side: BorderSide(width: 2, color: Colors.cyan[800]!),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    color: Colors.cyan[600],
                    minWidth: 65,
                    height: 65,
                    padding: EdgeInsets.zero,
                    child: (visible == "PLEASE WAIT..FETCHING LIST") ? LoadingAnimationWidget.fourRotatingDots(color: Colors.white, size: 30) : Icon(Icons.refresh_rounded, color: Colors.white, size: 35,)
                ),
              ),
            ),
          ],
        ),
    );
  }


  List category = ["Good", "Average", "Bad",];
  List questionList = [
    "What did you like about this passenger ?",
    "What did you NOT like about this passenger ?",
    "What makes this passenger worst ?",
  ];
  List traitsList = [
    ["Good Behaviour", "Boarded On Time", "Flexible", "Others"],
    ["Rude Behaviour", "NOT on Time", "Not Flexible", "Unnecessary Demands", "Others"],
    ["Worst Behaviour", "Not Flexible", "BLOCK this Passenger", "Others"],
  ];

  List selectedIndexList = [];
  bool submittingRating = false;

  Future<String> giveReviewToPassenger(pickUp, context) async {
    submittingRating = false;
    var rating = 0.0;
    var fixedValue = 0.0;
    categoryIndex = -1;
    var res = await showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        builder: (BuildContext context) {
          return StatefulBuilder(
              builder: (context, setState) {
                return Container(
                  color: Colors.white,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(height: 20,),
                        Text("${pickUp["PASSENGERNAME"]}",
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          textScaler: TextScaler.linear(1.6),
                          style: GoogleFonts.quicksand(
                            fontWeight: FontWeight.w900,
                            color: Colors.grey[900],
                          ),
                        ),
                        SizedBox(height: 30,),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 50,
                              child: Text("${fixedValue.toStringAsFixed(1)}",
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                textScaler: TextScaler.linear(2),
                                style: GoogleFonts.quicksand(
                                  fontWeight: FontWeight.w700,
                                  color: Colors.grey[900],
                                ),
                              ),
                            ),
                            SizedBox(width: 10,),
                            Icon(FontAwesomeIcons.solidStar),
                          ],
                        ),
                        SizedBox(height: 10,),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Shimmer(
                              colorOpacity: 0.5,
                              duration: Duration(seconds: 2),
                              color: Colors.white,
                              child: SmoothStarRating(
                                rating: rating,
                                size: 60,
                                filledIconData: Icons.star,
                                halfFilledIconData: Icons.star_half,
                                defaultIconData: Icons.star_border,
                                color: Colors.amber[900],
                                borderColor: Colors.yellow[900]!,
                                starCount: 5,
                                allowHalfRating: true,
                                spacing: 2.0,
                                onRatingChanged: (value) async {
                                  if (value < 0.5) value = 0.4;
                                  fixedValue = _roundToHalf(value);
                                  categoryIndex = await decideCategoryBased(fixedValue);
                                  selectedIndexList = [];
                                  for (var i = 0; i < traitsList[categoryIndex].length; i++) {
                                    selectedIndexList.add(0);
                                  }
                                  setState(() {
                                    rating = value; // <- keeps 0.5, 1.5, etc.
                                  });
                                },
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 30,),
                        Text((categoryIndex != -1) ?questionList[categoryIndex] : "",
                          textScaler: TextScaler.linear(1),
                          style: GoogleFonts.quicksand(
                            fontWeight: FontWeight.w600,
                            color: Colors.grey[800],
                          ),
                        ),
                        SizedBox(height: 20,),
                        (categoryIndex != -1)
                        ? Padding(
                          padding: const EdgeInsets.only(bottom: 20),
                          child: SizedBox(
                            height: 40,
                            child: ListView.separated(
                                shrinkWrap: true,
                                padding: EdgeInsets.zero,
                                scrollDirection: Axis.horizontal,
                                itemBuilder: (context, index) {
                                  return  GestureDetector(
                                    onTap: () {
                                      if (selectedIndexList[index] == 1)
                                      selectedIndexList[index] = 0;
                                      else selectedIndexList[index] = 1;
                                      setState(() {
                                      });
                                    },
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: selectedIndexList[index] == 1 ? Colors.grey[300] : Colors.white,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(width: 1, color: selectedIndexList[index] == 1 ? Colors.grey[400]! : Colors.grey[200]!),
                                      ),
                                      child: Center(
                                        child: Padding(
                                          padding: EdgeInsets.symmetric(horizontal: 15,),
                                          child: Text(traitsList[categoryIndex][index],
                                            textScaler: TextScaler.linear(0.9),
                                            style: GoogleFonts.quicksand(
                                              fontWeight: FontWeight.w600,
                                              color: Colors.grey[800],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                },
                                separatorBuilder: (context, index) {
                                  return SizedBox(width: 10,);
                                },
                                itemCount: traitsList[categoryIndex].length,
                            ),
                          ),
                        )
                        : SizedBox(height: 60,),
                        MaterialButton(
                          onPressed: (fixedValue == 0) ? null : () async {


                            String comments = "";
                            for (var i = 0; i < selectedIndexList.length; i++) {
                              if (selectedIndexList[i] == 1) {
                                if (comments == "") comments = traitsList[categoryIndex][i];
                                else comments = comments + ", " + traitsList[categoryIndex][i];
                              }
                            }
                            setState(() {
                              submittingRating = true;
                            });
                            var url = Uri.parse('https://www.wizzride.com/app/api/getSrcDestPickDrop.php');

                            // Store all data with Param Name.
                            var data = {
                              'page': 'insertreviewandupdatedropstatus',
                              'PNR': pickUp["PNR"],
                              'rating': rating.toString(),
                              'comments': comments,
                            };

                            // Starting Web API Call.
                            var response = await http.post(url, body: json.encode(data));
                            print('HAHA1 data : ${data}');
                            // Getting Server response into variables.
                            var message = jsonDecode(response.body);
                            print('HAHA result : ${message}');
                            if (message == "UPDATED") {
                              Navigator.pop(context, "UPDATED");
                              showDialogBoxWithMessage("Rating Submitted");
                            }
                            else if (message == "ERROR_REVIEW_EXISTS") {
                              Navigator.pop(context, "UPDATED");
                              showDialogBoxWithMessage("Rating has been submitted already.");
                            }
                            else  {
                              Navigator.pop(context);
                              showDialogBoxWithMessage(message);
                            }
                            setState(() {
                              submittingRating = false;
                            });
                          },
                          disabledColor: Colors.grey.shade400,
                          disabledTextColor: Colors.black45,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: EdgeInsets.symmetric(vertical: 15),
                          minWidth: MediaQuery.of(context).size.width,
                          color: Colors.grey[900],
                          elevation: 0,
                          child: (submittingRating) ? SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white, backgroundColor: Colors.transparent,))
                              : Text("Submit",
                            textScaler: TextScaler.linear(1.2),
                            style: GoogleFonts.quicksand(
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        SizedBox(height: 30,),
                      ],
                    ),
                  ),
                );
              });
        });

    return res;
  }

  double _roundToHalf(double value) {
    if (value == 0) return 0;
    else if (value <= 0.5) return 0.5;
    else if (value <= 1) return 1;
    else if (value <= 1.5) return 1.5;
    else if (value <= 2) return 2;
    else if (value <= 2.5) return 2.5;
    else if (value <= 3) return 3;
    else if (value <= 3.5) return 3.5;
    else if (value <= 4) return 4;
    else if (value <= 4.5) return 4.5;
    else return 5;
  }


  submitPassengerRating(rating, comments, pickUp, context) async {

  }


  int categoryIndex = -1;

  int decideCategoryBased(value) {
    if (value >= 4) return 0;
    else if (value >= 3) return 1;
    else if (value > 0) return 2;
    else return -1;
  }


  int sendingEmailIndex = -1;

  requestNoShow(ind, pickUp) async {
      setState(() {
        sendingEmailIndex = ind;
      });
      var url = Uri.parse('https://www.wizzride.com/app/api/getSrcDestPickDrop.php');

      // Store all data with Param Name.
      var data = {
        'page': 'sendemail',
        'message': 'ATTENTION Team !!! <br><br><br>'
      'Wizzride driver is informing about a passenger who might NOT travel.<br>'
      'Please confirm with the passenger & do a NO SHOW & release the seat.<br><br><br>'
      'Driver Details :<br><br>'
      '${globals.userProfile?["name"]}<br>'
      '${globals.userProfile?["phone"]}<br>'
      '${globals.userProfile?["carNo"]}<br>'
      '${globals.userProfile?["carType"]}<br><br><br>'
      'Pick Up Details :<br><br>'
      'PNR : ${pickUp["PNR"]}<br>'
      'Passenger Name : ${pickUp["PASSENGERNAME"]}<br>'
      'Passenger No. : ${pickUp["PASSENGERNUM"]}<br>'
      'Passenger Alt No. : ${pickUp["PASSENGERALTNUM"]}<br>'
      'Seat No. : ${pickUp["SEATNO"]}<br>'
      'Pick Up Point : ${pickUp["PICKUPLOC"]}<br>'
      'Drop Point : ${pickUp["DROPLOC"]}<br>'
      'Pick Up Time : ${pickUp["DEPARTURETIME"]}<br><br><br>'
      'Please call the passenger immediately.<br><br>'
      'Thanks & Regards,<br>'
      'Wizzy',
        'subjectname': 'URGENT- Driver says Potential NO-SHOW. Call Passenger ${pickUp["PASSENGERNAME"]}',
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

      // Starting Web API Call.
      var response = await http.post(url, body: json.encode(data));
      print('HAHA data : ${data}');
      // Getting Server response into variables.
      var message = jsonDecode(response.body);
      print('HAHA result : ${message}');
      setState(() {
        sendingEmailIndex = -2;
      });
  }

  Future<String> getPassengerToken(String phone) async {
    var url = Uri.parse('https://www.wizzride.com/app/api/getSrcDestPickDrop.php');
    var data = {
      'page': 'getpassengertokenid',
      'passengerPhone': phone,
    };

    // Starting Web API Call.

    var response = await http.post(url, body: json.encode(data));

    //Getting Server response into variable.
    var message = jsonDecode(response.body);
    return message;
  }

  static sendNotificationToRider(String token, context, String message, String title) async
  {


    Map<String, String> headerMap =
    {
      'Content-Type': 'application/json',
      'Authorization': serverToken,
    };

    Map notificationMap =
    {
      'body': message,
      'title': title
    };

    Map dataMap =
    {
      'click_action': 'FLUTTER_NOTIFICATION_CLICK',
      'id': '1',
      'status': 'done',
    };

    Map sendNotificationMap =
    {
      "notification": notificationMap,
      "data": dataMap,
      "priority": "high",
      "to": token,
    };

    var res = await http.post(Uri.parse("https://fcm.googleapis.com/fcm/send"),
      headers: headerMap,
      body: jsonEncode(sendNotificationMap),
    );
    print(" cccccc 1::: $res");
  }


  bool? firstTripCompleted ;

  viewPassengerList() async {
    setState(() {
      visible = 'PLEASE WAIT..FETCHING LIST';
    });


    // SERVER API URL
    var url = Uri.parse('https://www.wizzride.com/app/api/getSrcDestPickDrop.php');
    // Store all data with Param Name.
    var data = {
      'page': 'fetchpassengerlist',
      'driverID': globals.userProfile?["phone"],
      //'requestTime': '2021-04-03 04:21:35.819115'
    };

    // Starting Web API Call.

    var response = await http.post(url, body: json.encode(data));

    //Getting Server response into variable.
    var message = jsonDecode(response.body);
    print('Third :: ${message}');


    // If the Response Message is Matched.
    if (message != null && message.length > 0) {

      List fullList = [];
      int listIndex = 0;
      fullList = message;
      MyList = [];

      for(var i = 0; i < fullList.length; i++) {
        if (i == 0) {
          MyList.add([]);
          MyList[listIndex].add(fullList[i]);
        }
        else {
          if (fullList[i]["ROUTEID"] == fullList[i - 1]["ROUTEID"]) {
            MyList[listIndex].add(fullList[i]);
          }
          else {
            MyList.add([]);
            listIndex++;
            MyList[listIndex].add(fullList[i]);
          }
        }
      }
      print('Third 11::} $MyList');

      if (MyList.length == 0) {
        finalList = [];
      }
      else if (MyList.length == 1) {
        finalList = MyList[0];
      }
      else if (MyList.length == 2) {
        firstTripCompleted = true;
        for (var j = 0; j < MyList[0].length; j++) {
          print('Third 11::first ${MyList[0][j]["BOARDINGSTATUS"]} $firstTripCompleted');
          if (MyList[0][j]["BOARDINGSTATUS"] != "BOARDED") {
            firstTripCompleted = false;
          }
        }
        if (firstTripCompleted == true) {
          print('Third 11::inside ${MyList[1]}');
          finalList = MyList[1];
        }
        else {
          finalList = MyList[0];
        }
      }

      print("FinalList : ${finalList}");
    }
    else  {
      showDialogBoxWithMessage("List Not Found");
    }

    if (mounted) {
      setState(() {
        visible = '';
      });
    };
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

  showDialogBoxAskingPermission(message) {
    showDialog(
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
                                  style: GoogleFonts.quicksand(
                                      color: Colors.grey[700],
                                      fontWeight: FontWeight.w700,
                                  ),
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
                                        color: Colors.grey[700],
                                        fontWeight: FontWeight.w600,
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
                                    openAppSettings();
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
                                          "Grant Camera Permission",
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

  Future<String> updatePassengerStatus(PNR, status) async
  {
    var toBeRetured = '';
    // Showing CircularProgressIndicator.
    setState(() {
      visible = 'PLEASE WAIT..CHECKING PNR';
    });

    // SERVER API URL
    var url = Uri.parse('https://www.wizzride.com/app/api/getSrcDestPickDrop.php');
    // Store all data with Param Name.
    var data = {
      'page': 'updateboadringstatus',
      'PNR': PNR,
      'status': status,
      'driverID': globals.userProfile?["phone"]
    };

    // Starting Web API Call.

    var response = await http.post(url, body: json.encode(data));

    // Getting Server response into variable.
    var message = jsonDecode(response.body);
    // If the Response Message is Matched.
    if (message == 'UPDATED') {
      await showDialogBoxWithMessage("Status Updated");
      return "DONE";
    }
    else if (message == 'WRONG_CAR')
    {
      showDialogBoxWithMessage("This Ticket is not for this Car");
    }
    else if (message == 'NOT_FOUND')
    {
      showDialogBoxWithMessage("Invalid Ticket");
    }
    return toBeRetured;
  }
}

displayTransitionMessage(String message, int delay, BuildContext context)
{
  //Navigator.push(context, MaterialPageRoute(builder: (context) => TransitionsMessagePage(message)));
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext context) {
      return StatefulBuilder(
          builder: (context, setState) {
            return Scaffold(
              backgroundColor: Colors.transparent,
              body: Container(
                color: Colors.black.withOpacity(0.7),
                //color: Colors.grey[300],
                width: MediaQuery.of(context).size.width,
                height: MediaQuery.of(context).size.height,
                child: Padding(
                  padding: const EdgeInsets.only(
                      top: 60.0, left: 0, right: 0, bottom: 10),
                  child: Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      Center(child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(message, textScaleFactor: 1.5, style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900),),
                          SizedBox(height: 10),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 100),
                            child: LinearProgressIndicator(
                              minHeight: 3,
                              backgroundColor: Colors.black,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          ),
                        ],
                      )),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          // Padding(
                          //   padding: const EdgeInsets.only( right: 2,),
                          //   child: Image.asset(
                          //     'images/logo_Wizzride.png',
                          //     width: 150,
                          //     height: 30,
                          //     fit: BoxFit.fitWidth,
                          //   ),
                          // ),
                          Padding(
                            padding: const EdgeInsets.only(top: 10, right: 15.0, bottom: 10),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Icon(Icons.copyright_outlined, color: Colors.white, size: 10,),
                                Text(
                                  ' Powered by Wizzride Technologies',
                                  textScaleFactor: 0.6,
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w400, fontFamily: 'Montserrat'),
                                ),
                              ],
                            ),
                          ),
                        ],
                      )
                    ],
                  ),
                ),
              ),
            );
          });
    },
  );
  if (delay != 0)
  {
    Future.delayed(Duration(seconds: delay), () {
      Navigator.pop(context);
    });
  }

}

