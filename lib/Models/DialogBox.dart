import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';


class DialogBox extends StatefulWidget {
  String message;


  DialogBox({
              required this.message,
  });




  @override
  State<DialogBox> createState() => _DialogBoxState();
}

class _DialogBoxState extends State<DialogBox> {
  @override
  Widget build(BuildContext context) {

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 10,
      //insetAnimationDuration: Duration(seconds: 2),
      //insetAnimationCurve: Curves.bounceIn,
      //clipBehavior: Clip.hardEdge,
      insetPadding: EdgeInsets.zero,
      child: Container(
        color: Colors.transparent,
        child: Stack(
          alignment: Alignment.topCenter,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 30),
              child: Container(
                height: MediaQuery.of(context).size.height / 4,
                width: MediaQuery.of(context).size.width - 50,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.all(Radius.circular(10)),

                ),
                child: Padding(
                  padding: const EdgeInsets.all(5),
                  child: Container(
                      // height: MediaQuery.of(context).size.height / 4 - 10 ,
                      // width: MediaQuery.of(context).size.width - 50 - 10,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(
                          color: Colors.grey,
                          width: 0.6,
                        ),
                        borderRadius: const BorderRadius.all(Radius.circular(10)),
                      ),
                    child: Padding(
                      padding: const EdgeInsets.only( bottom: 15),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const SizedBox(height: 30,),
                          Padding(
                            padding: const EdgeInsets.only(left: 10, right: 10),
                            child: Text(widget.message,
                            textAlign: TextAlign.center,
                            textScaler: const TextScaler.linear(0.9),
                            style: GoogleFonts.montserrat(
                              textStyle: const TextStyle(
                                fontWeight: FontWeight.w400,
                              )
                            ),
                            ),
                          ),
                          GestureDetector(
                            onTap: (){
                              Navigator.pop(context);
                            },
                            child: Card(
                              elevation: 2,
                              shape: RoundedRectangleBorder(
                                side: const BorderSide(
                                  color: Colors.cyan,
                                ),
                                borderRadius: BorderRadius.circular(15),
                              ),
                              color: Colors.cyan[200],
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 5,),
                                child: Text("OK",
                                  textScaler: const TextScaler.linear(0.9),
                                  style: GoogleFonts.montserrat(
                                      textStyle: TextStyle(
                                        color: Colors.grey[900],
                                        fontWeight: FontWeight.w400,
                                      )
                                  ),
                                ),
                              ),
                            ),
                          )
                        ],
                      ),
                    ),
                  ),
                ),

              ),
            ),
            const Positioned(
              child: CircleAvatar(
                radius: 30,
                backgroundColor: Colors.black,
                child: CircleAvatar(
                  radius: 28,
                  backgroundColor: Colors.white,
                  child: CircleAvatar(
                    radius: 26,
                    backgroundColor: Colors.black,
                    backgroundImage: AssetImage("images/logo_Wizzride.png"),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}