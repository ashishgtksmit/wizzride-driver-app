import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:wizzridedriverapp/Models/EnterPasswordDialogBox.dart';
import 'package:wizzridedriverapp/globals/globals.dart' as globals;


class PermanentlyDeleteAccountPage extends StatefulWidget {
  const PermanentlyDeleteAccountPage({super.key});

  @override
  State<PermanentlyDeleteAccountPage> createState() => _PermanentlyDeleteAccountPageState();
}

class _PermanentlyDeleteAccountPageState extends State<PermanentlyDeleteAccountPage> {



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                        padding: const EdgeInsets.all(12),
                        child: Icon(
                            Icons.arrow_back,
                          color: Colors.white,
                        ),
                      ),
                    )
                ),
                Expanded(
                  child: Text("Permanently Delete Account",
                    textScaler: TextScaler.linear(1.3),
                    textAlign: TextAlign.center,
                    style: GoogleFonts.quicksand(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                SizedBox(width: 20,),
              ],
            ),
            SizedBox(height: 20,),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Important Information Before You Delete Your Wizzride Driver Account.",
                        textScaler: TextScaler.linear(0.9),
                        style: GoogleFonts.quicksand(
                          fontWeight: FontWeight.w700,
                          color: Colors.grey[800],
                        ),
                      ),
                      SizedBox(height: 10,),
                      Text("We’re sorry to see you go! Before you proceed with permanently deleting your Wizzride Driver account, please read the following important information:",
                        textScaler: TextScaler.linear(0.85),
                        style: GoogleFonts.quicksand(
                          fontWeight: FontWeight.w500,
                          color: Colors.grey[800],
                        ),
                      ),
                      SizedBox(height: 30,),
                      _buildSectionTitle("What Happens When You Delete Your Account?"),
                      _buildBulletPoint("Your account and all associated data will be permanently erased. This action cannot be undone."),
                      _buildBulletPoint("Any saved rides, bookings, or trip history will be lost forever."),
                      _buildBulletPoint("You will no longer have access to any promotions, offers, or rewards linked to your account."),
                      _buildBulletPoint("If you have any pending bookings or refunds, they will be canceled and may not be refundable."),
                      _buildBulletPoint("Your personal details will be removed from our system, except for data we are legally required to retain."),
                      SizedBox(height: 15),
                      _buildSectionTitle("Before You Delete Your Account:"),
                      _buildCheckPoint("Ensure that all your completed rides and transactions have been settled."),
                      _buildCheckPoint("Download any important invoices or trip records if needed."),
                      _buildCheckPoint("If you are experiencing issues with Wizzride Driver, consider reaching out to our support team for assistance before deleting your account."),
                      _buildCheckPoint("If you wish to take a break instead of permanently deleting your account, you may consider deactivating it instead."),
                      SizedBox(height: 15),
                      _buildSectionTitle("Need Help?"),
                      Text(
                        "If you have any concerns or need assistance, please contact Wizzride Driver Customer Support at customersupport@wizzride.com before taking this step.",
                        textScaler: TextScaler.linear(0.85),
                        style: GoogleFonts.quicksand(
                          fontWeight: FontWeight.w500,
                          color: Colors.grey[800],
                        ),
                      ),
                      SizedBox(height: 15),
                      Text(
                        "⚠ Warning: This action is irreversible. If you are unsure, please reconsider or contact our support team for further guidance.",
                        textScaler: TextScaler.linear(0.9),
                        style: GoogleFonts.quicksand(
                          fontWeight: FontWeight.w900,
                          color: Colors.red,
                        ),
                      ),
                      SizedBox(height: 20),
                      _buildSectionTitle("Do you still wish to Permanently Delete your Account?"),
                      SizedBox(height: 10,),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          MaterialButton(
                            onPressed: () {
                            Navigator.pop(context);
                          },
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side: BorderSide(width: 1, color: Colors.grey[300]!)
                            ),
                            child: Text("No, Go Back.",
                              textScaler: TextScaler.linear(0.9),
                              style: GoogleFonts.quicksand(
                                fontWeight: FontWeight.w600,
                                color: Colors.green[700],
                              ),
                            ),
                          ),
                          SizedBox(width: 10,),
                          MaterialButton(onPressed: () {
                              //deletePermanentlyUser();
                            showModalBottomSheet(
                                context: context,
                                isScrollControlled: true, // <-- important!
                                builder: (context) => Padding(
                                  padding: EdgeInsets.only(
                                    bottom: MediaQuery.of(context).viewInsets.bottom, // pushes it above keyboard
                                  ),
                                  child: EnterPasswordDialogBox(),
                                ));
                            },
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: BorderSide(width: 1, color: Colors.grey[300]!)
                            ),
                            child: Text("Yes, Delete my Account.",
                              textScaler: TextScaler.linear(0.9),
                              style: GoogleFonts.quicksand(
                                fontWeight: FontWeight.w600,
                                color: Colors.red[700],
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 15),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Text(
        title,
        textScaler: TextScaler.linear(0.9),
        style: GoogleFonts.quicksand(
          fontWeight: FontWeight.w700,
          color: Colors.grey[800],
        ),
      ),
    );
  }

  Widget _buildBulletPoint(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 10, bottom: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("• ", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          Expanded(child: Text(text, textScaler: TextScaler.linear(0.85),
            style: GoogleFonts.quicksand(
              fontWeight: FontWeight.w500,
              color: Colors.grey[800],
            ),), ),
        ],
      ),
    );
  }

  Widget _buildCheckPoint(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 10, bottom: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("✔ ", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.green)),
          Expanded(child: Text(text, textScaler: TextScaler.linear(0.85),
            style: GoogleFonts.quicksand(
              fontWeight: FontWeight.w500,
              color: Colors.grey[800],
            ),)),
        ],
      ),
    );
  }

  Widget _buildNumberedStep(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 10, bottom: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("${_getStepNumber()}. ", textScaler: TextScaler.linear(0.85),
            style: GoogleFonts.quicksand(
              fontWeight: FontWeight.w700,
              color: Colors.grey[800],
            ),),
          Expanded(child: Text(text, textScaler: TextScaler.linear(0.85),
            style: GoogleFonts.quicksand(
              fontWeight: FontWeight.w500,
              color: Colors.grey[800],
            ),)),
        ],
      ),
    );
  }

  int _stepCounter = 0;
  int _getStepNumber() => ++_stepCounter;
}
