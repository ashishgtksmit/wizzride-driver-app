import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:smooth_star_rating_null_safety/smooth_star_rating_null_safety.dart';

import '../configMaps.dart';


class RatingScreen extends StatefulWidget
{
  final String passengerId;
  final String passengerName;
  final String passengerPic;

  RatingScreen({required this.passengerId, required this.passengerName, required this.passengerPic});

  @override
  _RatingScreenState createState() => _RatingScreenState();

}


class _RatingScreenState extends State<RatingScreen> {


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black.withOpacity(0.8),
      body: Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.0),
        ),
        backgroundColor: Colors.transparent,
        child: Container(
          margin: EdgeInsets.all(5.0),
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(5.0),
          ),
          child: Padding(
            padding: const EdgeInsets.all(18.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(height: 10.0,),

                Text(
                  "Rate the passenger",
                  style: TextStyle(fontSize: 16.0, fontWeight: FontWeight.w700, fontFamily: "Montserrat", color: Colors.black54),
                ),

                SizedBox(height: 22.0,),

                Divider(height: 2.0, thickness: 2.0, color: Colors.black87,),

                SizedBox(height: 16.0,),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    (widget.passengerPic
                        .substring(0, 7) ==
                        'images/')
                        ? CircleAvatar(
                        backgroundImage: AssetImage(
                          widget.passengerPic,
                        ))
                        : CircleAvatar(
                        backgroundImage: NetworkImage(
                          widget.passengerPic,
                        )),
                    SizedBox(width: 10,),
                    Text(widget.passengerName,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                        fontFamily: 'Montserrat',
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 16.0,),


                SmoothStarRating(
                  rating: starCounter,
                  color: Colors.amberAccent,
                  allowHalfRating: false,
                  starCount: 5,
                  size: 45,
                  onRatingChanged: (value)
                  {
                    starCounter = value;

                    if(starCounter == 0)
                    {
                      setState(() {
                        title = "Minimum 1 Star";
                      });
                    }
                    if(starCounter == 1)
                    {
                      setState(() {
                        title = "Very Poor";
                      });
                    }
                    if(starCounter == 2)
                    {
                      setState(() {
                        title = "Bad";
                      });
                    }
                    if(starCounter == 3)
                    {
                      setState(() {
                        title = "OK";
                      });
                    }
                    if(starCounter == 4)
                    {
                      setState(() {
                        title = "Good";
                      });
                    }
                    if(starCounter == 5)
                    {
                      setState(() {
                        title = "Excellent";
                      });
                    }
                  },
                ),

                SizedBox(height: 14.0,),

                Text(title, style: TextStyle(
                    fontSize: 25.0, fontFamily: "Montserrat", fontWeight: FontWeight.w700, color: Colors.black87),),

                SizedBox(height: 16.0,),

                (starCounter > 0) ? Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.0),
                  child: ElevatedButton(
                    // shape: new RoundedRectangleBorder(
                    //   borderRadius: new BorderRadius.circular(24.0),
                    // ),
                    onPressed: () async
                    {
                      DatabaseReference passengerRatingRef = FirebaseDatabase.instance.ref()
                          .child("users")
                          .child(widget.passengerId)
                          .child("ratings");

                      passengerRatingRef.once().then((DatabaseEvent event) {
                        if(event.snapshot.value != null)
                        {
                          double oldRatings = double.parse(event.snapshot.value.toString());
                          double addRatings = oldRatings + starCounter;
                          double averageRatings = addRatings/2;
                          passengerRatingRef.set(averageRatings.toStringAsFixed(1));
                        }
                        else
                        {
                          passengerRatingRef.set(starCounter.toString());
                        }
                      });

                      Navigator.pop(context);
                    },
                    //color: Colors.black,
                    child: Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Text("Submit", style: TextStyle(fontSize: 16.0, fontWeight: FontWeight.bold, color: Colors.white),),
                        ],
                      ),
                    ),
                  ),
                ) : Container(),

                SizedBox(height: 20.0,),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
