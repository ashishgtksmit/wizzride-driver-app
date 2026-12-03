import 'dart:math';

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:smooth_star_rating_null_safety/smooth_star_rating_null_safety.dart';
import 'dart:convert';
import 'package:wizzridedriverapp/globals/globals.dart' as globals;

extension Precision on double {
  double toPrecision(int fractionDigits) {
    var mod = pow(10, fractionDigits.toDouble()).toDouble();
    return ((this * mod).round().toDouble() / mod);
  }
}

class SharingReviewsPage extends StatefulWidget {
  var avgRating;
  var ratingList;
  SharingReviewsPage({Key? key, this.avgRating, this.ratingList}) : super(key: key,);
  @override
  _SharingReviewsPageState createState() => _SharingReviewsPageState();
}

class _SharingReviewsPageState extends State<SharingReviewsPage> {

  bool visible = true;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    if (widget.ratingList.isEmpty) fetchReviews();
  }

  fetchReviews() async {
    setState(() {
      visible = false;
    });
    widget.ratingList = [];
    widget.avgRating = 0.00;


    var url = Uri.parse('https://www.wizzride.com/app/api/getSrcDestPickDrop.php');
    // Store all data with Param Name.
    var data = {
      'page': 'getdrivercomments',
      'driverNo': globals.userProfile?["phone"],
    };

    // Starting Web API Call.

    var response = await http.post(url, body: json.encode(data));

    //Getting Server response into variable.
    var message = jsonDecode(response.body);
    print('Final :: ${message}');

    if (message != null) {
      widget.ratingList = message;
      int index = 0;
      widget.ratingList.forEach((element) {
        index++;
        print("ggggg:: ${element["carNo"]}");
        double avg = (double.parse(element["staffRating"]) + double.parse(element["punctuality"]) + double.parse(element["cleanRating"]) + double.parse(element["condition"]))/4;
        widget.avgRating = ((widget.avgRating * (index - 1)) + avg) / index ;

      });
    }

    if (mounted){
      setState(() {
        visible = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {

    if (visible == false)
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text("Reviews List",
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
    );

    else if (widget.ratingList.isEmpty) {
      return Center(child: Text("No Reviews",
        textScaler: TextScaler.linear(1.2),
        style: GoogleFonts.quicksand(
          fontWeight: FontWeight.w600,
        ),
      ));
    }
    else {
      return Scaffold(
        backgroundColor: Colors.white,
        body: ListView.builder(
          shrinkWrap: true,
          physics: BouncingScrollPhysics(),
          itemCount: widget.ratingList.length,
          padding: EdgeInsets.zero,
          itemBuilder: (BuildContext context, int index) {
            //carNo: SK04Z0149, travelDate: 21-08-2021, staffRating: 5, punctuality: 5, cleanRating: 4, condition: 5, refreshments: YES, comments: It&#39;s an nice trip
            if (index == 0) {
              return Column(
                children: [
                  SizedBox(height: 10,),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(widget.avgRating.toStringAsFixed(2),
                        textScaler: TextScaler.linear(2),
                        style: GoogleFonts.quicksand(
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      SizedBox(width: 5,),
                      Icon(FontAwesomeIcons.solidStar, color: Colors.yellow[900],),
                      SizedBox(width: 10,),
                      Padding(
                        padding: const EdgeInsets.only(top: 5),
                        child: Text(" of ${widget.ratingList.length.toString()} Reviews",
                          textScaler: TextScaler.linear(1.2),
                          style: GoogleFonts.quicksand(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 10,),
                  Padding(
                    padding: const EdgeInsets.all(10),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(width: 1, color: Colors.grey[300]!),
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 15,
                                  backgroundColor: Colors.grey,
                                  backgroundImage: (widget.ratingList[index]['imagePath'] == null || widget.ratingList[index]['imagePath'] == 'NA')
                                      ? AssetImage("images/profilepic_male.png")
                                      : NetworkImage(widget.ratingList[index]['imagePath']),
                                ),
                                SizedBox(width: 10,),
                                Expanded(
                                  child: Text("${widget.ratingList[index]['passengerName']}",
                                    textScaleFactor: 1,
                                    style: GoogleFonts.quicksand(
                                      textStyle: TextStyle(
                                        fontWeight: FontWeight.w800,
                                        color: Colors.grey[800],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 30),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text("Car No : ${widget.ratingList[index]['carNo']}",
                                  textScaleFactor: 0.9,
                                  style: GoogleFonts.quicksand(
                                    textStyle: TextStyle(
                                      fontWeight: FontWeight.w500,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ),
                                Text("Travel Date : ${widget.ratingList[index]['travelDate']}",
                                  textScaleFactor: 0.9,
                                  style: GoogleFonts.quicksand(
                                    textStyle: TextStyle(
                                      fontWeight: FontWeight.w500,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 30),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  children: [
                                    Text("Behaviour",
                                      textScaleFactor: 0.9,
                                      style: GoogleFonts.quicksand(
                                        textStyle: TextStyle(
                                          fontWeight: FontWeight.w400,
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                    ),
                                    SizedBox(height: 10,),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        SmoothStarRating(
                                          color: Colors.amber,
                                          borderColor: Colors.amber,
                                          size: 15,
                                          spacing: -1,
                                          rating: double.parse(widget.ratingList[index]['staffRating']),
                                        ),
                                        SizedBox(width: 5,),
                                        Text("${widget.ratingList[index]['staffRating']}/5",
                                          textScaleFactor: 0.8,
                                          style: GoogleFonts.quicksand(
                                            textStyle: TextStyle(
                                              fontWeight: FontWeight.w400,
                                              color: Colors.grey[600],
                                            ),
                                          ),
                                        )
                                      ],
                                    )
                                  ],
                                ),
                                Column(
                                  children: [
                                    Text("On-Time",
                                      textScaleFactor: 0.9,
                                      style: GoogleFonts.quicksand(
                                        textStyle: TextStyle(
                                          fontWeight: FontWeight.w400,
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                    ),
                                    SizedBox(height: 10,),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        SmoothStarRating(
                                          color: Colors.amber,
                                          borderColor: Colors.amber,
                                          size: 15,
                                          spacing: -1,
                                          rating: double.parse(widget.ratingList[index]['punctuality']),
                                        ),
                                        SizedBox(width: 5,),
                                        Text("${widget.ratingList[index]['punctuality']}/5",
                                          textScaleFactor: 0.8,
                                          style: GoogleFonts.quicksand(
                                            textStyle: TextStyle(
                                              fontWeight: FontWeight.w400,
                                              color: Colors.grey[600],
                                            ),
                                          ),
                                        )
                                      ],
                                    )
                                  ],
                                ),
                                Column(
                                  children: [
                                    Text("Cleanliness",
                                      textScaleFactor: 0.9,
                                      style: GoogleFonts.quicksand(
                                        textStyle: TextStyle(
                                          fontWeight: FontWeight.w400,
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                    ),
                                    SizedBox(height: 10,),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        SmoothStarRating(
                                          color: Colors.amber,
                                          borderColor: Colors.amber,
                                          size: 15,
                                          spacing: -1,
                                          rating: double.parse(widget.ratingList[index]['cleanRating']),
                                        ),
                                        SizedBox(width: 5,),
                                        Text("${widget.ratingList[index]['cleanRating']}/5",
                                          textScaleFactor: 0.8,
                                          style: GoogleFonts.quicksand(
                                            textStyle: TextStyle(
                                              fontWeight: FontWeight.w400,
                                              color: Colors.grey[600],
                                            ),
                                          ),
                                        )
                                      ],
                                    )
                                  ],
                                ),
                              ],
                            ),
                            SizedBox(height: 20),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                Column(
                                  children: [
                                    Text("Car Condition",
                                      textScaleFactor: 0.9,
                                      style: GoogleFonts.quicksand(
                                        textStyle: TextStyle(
                                          fontWeight: FontWeight.w400,
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                    ),
                                    SizedBox(height: 10,),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        SmoothStarRating(
                                          color: Colors.amber,
                                          borderColor: Colors.amber,
                                          size: 15,
                                          spacing: -1,
                                          rating: double.parse(widget.ratingList[index]['condition']),
                                        ),
                                        SizedBox(width: 5,),
                                        Text("${widget.ratingList[index]['condition']}/5",
                                          textScaleFactor: 0.8,
                                          style: GoogleFonts.quicksand(
                                            textStyle: TextStyle(
                                              fontWeight: FontWeight.w400,
                                              color: Colors.grey[600],
                                            ),
                                          ),
                                        )
                                      ],
                                    )
                                  ],
                                ),
                                Column(
                                  children: [
                                    Text("Refreshments",
                                      textScaleFactor: 0.9,
                                      style: GoogleFonts.quicksand(
                                        textStyle: TextStyle(
                                          fontWeight: FontWeight.w400,
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                    ),
                                    SizedBox(height: 10,),
                                    Text("${widget.ratingList[index]['refreshments']}",
                                      textScaleFactor: 0.8,
                                      style: GoogleFonts.quicksand(
                                        textStyle: TextStyle(
                                          fontWeight: FontWeight.w400,
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                    )
                                  ],
                                ),
                              ],
                            ),
                            SizedBox(height: 30),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("Comments :",
                                  textScaleFactor: 0.9,
                                  style: GoogleFonts.quicksand(
                                    textStyle: TextStyle(
                                      fontWeight: FontWeight.w500,
                                      color: Colors.grey[800],
                                    ),
                                  ),
                                ),
                                SizedBox(height: 10,),
                                Text((widget.ratingList[index]['comments'].trim() == "" ) ? "NA" : "${widget.ratingList[index]['comments']}",
                                  textScaleFactor: 0.8,
                                  style: GoogleFonts.quicksand(
                                    textStyle: TextStyle(
                                      fontWeight: FontWeight.w400,
                                      color: Colors.grey[800],
                                    ),
                                  ),
                                )
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              );
            }
            else
              return Padding(
                padding: const EdgeInsets.all(10),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.grey[050],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(width: 1, color: Colors.grey[300]!),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 15,
                              backgroundColor: Colors.grey,
                              backgroundImage: (widget.ratingList[index]['imagePath'] == null || widget.ratingList[index]['imagePath'] == 'NA')
                                  ? AssetImage("images/profilepic_male.png")
                                  : NetworkImage(widget.ratingList[index]['imagePath']),
                            ),
                            SizedBox(width: 10,),
                            Expanded(
                              child: Text("${widget.ratingList[index]['passengerName']}",
                                textScaleFactor: 1,
                                style: GoogleFonts.quicksand(
                                  fontWeight: FontWeight.w800,
                                  color: Colors.grey[800],
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 30),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text("Car No : ${widget.ratingList[index]['carNo']}",
                              textScaleFactor: 0.9,
                              style: GoogleFonts.quicksand(
                                textStyle: TextStyle(
                                  fontWeight: FontWeight.w500,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ),
                            Text("Travel Date : ${widget.ratingList[index]['travelDate']}",
                              textScaleFactor: 0.9,
                              style: GoogleFonts.quicksand(
                                textStyle: TextStyle(
                                  fontWeight: FontWeight.w500,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 30),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              children: [
                                Text("Behaviour",
                                  textScaleFactor: 0.9,
                                  style: GoogleFonts.quicksand(
                                    textStyle: TextStyle(
                                      fontWeight: FontWeight.w400,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ),
                                SizedBox(height: 10,),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    SmoothStarRating(
                                      color: Colors.amber,
                                      borderColor: Colors.amber,
                                      size: 15,
                                      spacing: -1,
                                      rating: double.parse(widget.ratingList[index]['staffRating']),
                                    ),
                                    SizedBox(width: 5,),
                                    Text("${widget.ratingList[index]['staffRating']}/5",
                                      textScaleFactor: 0.8,
                                      style: GoogleFonts.quicksand(
                                        textStyle: TextStyle(
                                          fontWeight: FontWeight.w400,
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                    )
                                  ],
                                )
                              ],
                            ),
                            Column(
                              children: [
                                Text("On-Time",
                                  textScaleFactor: 0.9,
                                  style: GoogleFonts.quicksand(
                                    textStyle: TextStyle(
                                      fontWeight: FontWeight.w400,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ),
                                SizedBox(height: 10,),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    SmoothStarRating(
                                      color: Colors.amber,
                                      borderColor: Colors.amber,
                                      size: 15,
                                      spacing: -1,
                                      rating: double.parse(widget.ratingList[index]['punctuality']),
                                    ),
                                    SizedBox(width: 5,),
                                    Text("${widget.ratingList[index]['punctuality']}/5",
                                      textScaleFactor: 0.8,
                                      style: GoogleFonts.quicksand(
                                        textStyle: TextStyle(
                                          fontWeight: FontWeight.w400,
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                    )
                                  ],
                                )
                              ],
                            ),
                            Column(
                              children: [
                                Text("Cleanliness",
                                  textScaleFactor: 0.9,
                                  style: GoogleFonts.quicksand(
                                    textStyle: TextStyle(
                                      fontWeight: FontWeight.w400,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ),
                                SizedBox(height: 10,),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    SmoothStarRating(
                                      color: Colors.amber,
                                      borderColor: Colors.amber,
                                      size: 15,
                                      spacing: -1,
                                      rating: double.parse(widget.ratingList[index]['cleanRating']),
                                    ),
                                    SizedBox(width: 5,),
                                    Text("${widget.ratingList[index]['cleanRating']}/5",
                                      textScaleFactor: 0.8,
                                      style: GoogleFonts.quicksand(
                                        textStyle: TextStyle(
                                          fontWeight: FontWeight.w400,
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                    )
                                  ],
                                )
                              ],
                            ),
                          ],
                        ),
                        SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            Column(
                              children: [
                                Text("Car Condition",
                                  textScaleFactor: 0.9,
                                  style: GoogleFonts.quicksand(
                                    textStyle: TextStyle(
                                      fontWeight: FontWeight.w400,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ),
                                SizedBox(height: 10,),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    SmoothStarRating(
                                      color: Colors.amber,
                                      borderColor: Colors.amber,
                                      size: 15,
                                      spacing: -1,
                                      rating: double.parse(widget.ratingList[index]['condition']),
                                    ),
                                    SizedBox(width: 5,),
                                    Text("${widget.ratingList[index]['condition']}/5",
                                      textScaleFactor: 0.8,
                                      style: GoogleFonts.quicksand(
                                        textStyle: TextStyle(
                                          fontWeight: FontWeight.w400,
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                    )
                                  ],
                                )
                              ],
                            ),
                            Column(
                              children: [
                                Text("Refreshments",
                                  textScaleFactor: 0.9,
                                  style: GoogleFonts.quicksand(
                                    textStyle: TextStyle(
                                      fontWeight: FontWeight.w400,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ),
                                SizedBox(height: 10,),
                                Text("${widget.ratingList[index]['refreshments']}",
                                  textScaleFactor: 0.8,
                                  style: GoogleFonts.quicksand(
                                    textStyle: TextStyle(
                                      fontWeight: FontWeight.w400,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                )
                              ],
                            ),
                          ],
                        ),
                        SizedBox(height: 30),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Comments :",
                              textScaleFactor: 0.9,
                              style: GoogleFonts.quicksand(
                                textStyle: TextStyle(
                                  fontWeight: FontWeight.w500,
                                  color: Colors.grey[800],
                                ),
                              ),
                            ),
                            SizedBox(height: 10,),
                            Text((widget.ratingList[index]['comments'].trim() == "" ) ? "NA" : "${widget.ratingList[index]['comments']}",
                              textScaleFactor: 0.8,
                              style: GoogleFonts.quicksand(
                                textStyle: TextStyle(
                                  fontWeight: FontWeight.w400,
                                  color: Colors.grey[800],
                                ),
                              ),
                            )
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
          },

        ),
      );
    }


  }
}
