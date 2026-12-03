import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:wizzridedriverapp/WizzShare_Home_Pages/Home_Page_Main.dart';
import 'package:wizzridedriverapp/globals/globals.dart' as globals;
import 'dart:convert';

class MyProfilePage extends StatefulWidget {
  const MyProfilePage({super.key});

  @override
  State<MyProfilePage> createState() => _MyProfilePageState();
}

class _MyProfilePageState extends State<MyProfilePage> {

  bool loading = false;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              children: [
                Row(
                  children: [
                    IconButton(onPressed: () { Navigator.pop(context); }, icon: Icon(Icons.arrow_back_ios, size: 20,)),
                    Expanded(child: Text("My Personal Info", textAlign: TextAlign.center, textScaler: TextScaler.linear(1.2), style: GoogleFonts.quicksand(fontWeight: FontWeight.w700),)),
                    SizedBox(width: 20,),
                  ],
                ),
                SizedBox(height: 30,),
                Padding(
                  padding: const EdgeInsets.symmetric( horizontal: 30),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            width: MediaQuery.of(context).size.width / 7,
                            child: Text("Name",
                              textScaler: TextScaler.linear(1),
                              style: GoogleFonts.quicksand(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          SizedBox(width: 15,),
                          Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.grey[050],
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(width: 1, color: Colors.grey[200]!),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
                                child: Text(globals.userProfile?["name"],
                                  textScaler: TextScaler.linear(1),
                                  style: GoogleFonts.quicksand(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 15,),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            width: MediaQuery.of(context).size.width / 7,
                            child: Text("Address",
                              textScaler: TextScaler.linear(1),
                              style: GoogleFonts.quicksand(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          SizedBox(width: 15,),
                          Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.grey[050],
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(width: 1, color: Colors.grey[200]!),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
                                child: Text(globals.userProfile?["address"],
                                  textScaler: TextScaler.linear(1),
                                  style: GoogleFonts.quicksand(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 15,),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            width: MediaQuery.of(context).size.width / 3,
                            child: Text("License No.",
                              textScaler: TextScaler.linear(1),
                              style: GoogleFonts.quicksand(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          SizedBox(width: 15,),
                          Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.grey[050],
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(width: 1, color: Colors.grey[200]!),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
                                child: Text(globals.userProfile?["dlNo"],
                                  textScaler: TextScaler.linear(1),
                                  style: GoogleFonts.quicksand(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 15,),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            width: MediaQuery.of(context).size.width / 3,
                            child: Text("Blood Group Type",
                              textScaler: TextScaler.linear(1),
                              style: GoogleFonts.quicksand(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          SizedBox(width: 15,),
                          Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.grey[050],
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(width: 1, color: Colors.grey[200]!),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
                                child: Text(globals.userProfile?["bloodGroupType"],
                                  textScaler: TextScaler.linear(1),
                                  style: GoogleFonts.quicksand(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 15,),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            width: MediaQuery.of(context).size.width / 3,
                            child: Text("Primary Contact",
                              textScaler: TextScaler.linear(1),
                              style: GoogleFonts.quicksand(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          SizedBox(width: 15,),
                          Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.grey[050],
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(width: 1, color: Colors.grey[200]!),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
                                child: Text(globals.userProfile?["phone"],
                                  textScaler: TextScaler.linear(1),
                                  style: GoogleFonts.quicksand(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 15,),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            width: MediaQuery.of(context).size.width / 3,
                            child: Text("Alter. Contact",
                              textScaler: TextScaler.linear(1),
                              style: GoogleFonts.quicksand(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          SizedBox(width: 15,),
                          Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.grey[050],
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(width: 1, color: Colors.grey[200]!),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
                                child: Text(globals.userProfile?["alternateNo"],
                                  textScaler: TextScaler.linear(1),
                                  style: GoogleFonts.quicksand(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 15,),
                    ],
                  ),
                ),
                Column(
                  children: [
                    Divider(color: Colors.grey[200], indent: 30, endIndent: 30,),
                    SizedBox(height: 20,),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.grey[050],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(width: 1, color: Colors.grey[200]!),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
                          child: Column(
                            children: [
                              SizedBox(height: 5,),
                              Text("Emergency Contact",
                                textScaler: TextScaler.linear(1),
                                style: GoogleFonts.quicksand(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              SizedBox(height: 30,),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Container(
                                    width: MediaQuery.of(context).size.width / 3,
                                    child: Text("Name",
                                      textScaler: TextScaler.linear(1),
                                      style: GoogleFonts.quicksand(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 15,),
                                  Expanded(
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: Colors.grey[050],
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(width: 1, color: Colors.grey[200]!),
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
                                        child: Text(globals.userProfile?["emergencyName"],
                                          textScaler: TextScaler.linear(1),
                                          style: GoogleFonts.quicksand(
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 15,),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Container(
                                    width: MediaQuery.of(context).size.width / 3,
                                    child: Text("Emergency No.",
                                      textScaler: TextScaler.linear(1),
                                      style: GoogleFonts.quicksand(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 15,),
                                  Expanded(
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: Colors.grey[050],
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(width: 1, color: Colors.grey[200]!),
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
                                        child: Text(globals.userProfile?["emergencyNo"],
                                          textScaler: TextScaler.linear(1),
                                          style: GoogleFonts.quicksand(
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 15,),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Container(
                                    width: MediaQuery.of(context).size.width / 3,
                                    child: Text("Relation",
                                      textScaler: TextScaler.linear(1),
                                      style: GoogleFonts.quicksand(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 15,),
                                  Expanded(
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: Colors.grey[050],
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(width: 1, color: Colors.grey[200]!),
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
                                        child: Text(globals.userProfile?["emergencyRelation"],
                                          textScaler: TextScaler.linear(1),
                                          style: GoogleFonts.quicksand(
                                            fontWeight: FontWeight.w600,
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
                    ),
                  ],
                )
              ],
            ),
          )
      ),
    );
  }
}
