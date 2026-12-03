// import 'package:carousel_slider/carousel_options.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import 'package:shimmer_animation/shimmer_animation.dart';
import 'package:wizzridedriverapp/WizzShare_Login_Pages/Login_Page_1.dart';


class OnBoardingPage1 extends StatefulWidget {
  @override
  _OnBoardingPage1State createState() => _OnBoardingPage1State();
}

class _OnBoardingPage1State extends State<OnBoardingPage1> {
  int _currentPage = 0;
  final PageController _pageController = PageController();

  int _current = 0;
  bool visible = false;


  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    //Wakelock.enabled;
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
          child: Column(
            children: [
              SizedBox(height: 50,),
              Expanded(child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Image.asset("images/Wizzride_Innova_Share.png",  fit: BoxFit.cover,),
              )),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 30),
                child: Column(
                  children: [
                    SizedBox(height: 50,),
                    Text("Welcome to Wizzride",
                      style: GoogleFonts.quicksand(
                        fontWeight: FontWeight.w800,
                        color: Colors.grey[900],
                        fontSize: 23,
                      ),
                    ),
                    SizedBox(height: 30,),
                    Text("As a Captain, you represent more than a ride — you represent trust, honesty, and excellence. Put customers first, deliver safe and reliable service, and uphold Wizzride’s reputation with pride. Work hard, stay disciplined, and together, we’ll make travel smarter. 🚖✨",
                      textAlign: TextAlign.justify,
                      style: GoogleFonts.quicksand(
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[600],
                        fontSize: 14,
                      ),
                    ),
                    SizedBox(height: 10,),
                  ],
                ),
              ),
              SizedBox(height: 50,),
              MaterialButton(
                onPressed: () {
                  Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => LogInPage1()));
                },
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Shimmer(
                  duration: Duration(seconds: 2),
                  colorOpacity: 0.5,
                  color: Colors.white,
                  child: Text("Continue",
                    textScaler: TextScaler.linear(1),
                    style: GoogleFonts.quicksand(
                        fontWeight: FontWeight.w600,
                        color: Colors.blue[900]
                    ),
                  ),
                ),
              ),
              SizedBox(height: 50,),
            ],
          )
      ),
    );
  }
}
