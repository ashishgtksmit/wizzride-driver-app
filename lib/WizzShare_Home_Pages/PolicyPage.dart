import 'package:animated_flip_counter/animated_flip_counter.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:wizzridedriverapp/Utility/PDF_View.dart';


class PolicyPage extends StatefulWidget {
   PolicyPage();

  @override
  State<PolicyPage> createState() => _PolicyPageState();

}

class _PolicyPageState extends State<PolicyPage> {


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 50,),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                BackButton(),
                Text("Our Policies",
                  textScaler: TextScaler.linear(1.3),
                  style: GoogleFonts.quicksand(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(width: 40,)
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  Text ( "At Wizzride, we are committed to providing a seamless, reliable, and customer-centric travel experience. Our policies are designed to ensure transparency, fairness, and the highest level of service for all our passengers. From booking and cancellations to safety and customer support, every guideline is carefully structured to protect both passengers and service providers. By enrolling as a Wizzride driver partner, you agree to adhere to these policies, which are regularly updated to enhance your experience and maintain operational efficiency.",
                    textScaler: TextScaler.linear(0.85),
                    textAlign: TextAlign.justify,
                    style: GoogleFonts.quicksand(
                      height: 1.85,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey[900],
                    ),
                  ),
                  const SizedBox(height: 60),
                  SizedBox(
                    height: 40,
                    child: MaterialButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                PDFPageOpen(
                                    type:
                                    'Privacy Policy'),
                          ),
                        );
                      },
                      color: Colors.grey[100],
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          width: 1, color: Colors.grey[300]!,
                        ),
                      ),
                      padding: EdgeInsets.zero,
                      minWidth: MediaQuery.of(context).size.width,
                      child: Text("Privacy Policy",
                        textScaler: TextScaler.linear(1),
                        style: GoogleFonts.quicksand(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 40,
                    child: MaterialButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                PDFPageOpen(
                                    type:
                                    'User Agreement'),
                          ),
                        );
                      },
                      color: Colors.grey[100],
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          width: 1, color: Colors.grey[300]!,
                        ),
                      ),
                      padding: EdgeInsets.zero,
                      minWidth: MediaQuery.of(context).size.width,
                      child: Text("User Agreement",
                        textScaler: TextScaler.linear(1),
                        style: GoogleFonts.quicksand(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 40,
                    child: MaterialButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => PDFPageOpen(
                                type:
                                'Terms & Conditions'),
                          ),
                        );
                      },
                      color: Colors.grey[100],
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          width: 1, color: Colors.grey[300]!,
                        ),
                      ),
                      padding: EdgeInsets.zero,
                      minWidth: MediaQuery.of(context).size.width,
                      child: Text("Terms & Conditions",
                        textScaler: TextScaler.linear(1),
                        style: GoogleFonts.quicksand(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
