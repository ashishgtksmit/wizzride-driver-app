import 'dart:io';

import 'package:async/async.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:google_fonts/google_fonts.dart';


class PDFPageOpen extends StatefulWidget {
  final type;
  PDFPageOpen({@required this.type});

  @override
  _PDFPageOpenState createState() => _PDFPageOpenState();
}

class _PDFPageOpenState extends State<PDFPageOpen> {

  bool _isLoading = true;
  var document;

  @override
  void initState() {
    super.initState();
    loadDocument(widget.type);
  }

  loadDocument(type) async {

    if (type == 'Terms & Conditions') {
      document = "https://www.wizzride.com/terms.pdf";
    } else if (type == 'Privacy Policy') {
      print("inside: $type");
      document = "https://www.wizzride.com/policies/PRIVACY%20POLICY.pdf";
    } else if (type == 'Cancellation Policy') {
      document = "https://www.wizzride.com/policies/cancellation_policy.pdf";
    } else if (type == 'User Agreement') {
      document = "https://www.wizzride.com/policies/AGREEMENT%20BETWEEN%20USER%20AND%20WIZZRIDE.pdf";
    } else if (type == 'Rescheduling Policy') {
      document = "https://www.wizzride.com/policies/AGREEMENT%20BETWEEN%20USER%20AND%20WIZZRIDE.pdf";
    }
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.grey[900],
        leading: IconButton(
          icon: const Icon(
              Icons.arrow_back,
              color: Colors.white,
          ),

          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: Text(
          widget.type,
          textScaleFactor: 0.9,
          style: GoogleFonts.montserrat(
            textStyle: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w400,
            ),
          )
        ),
        centerTitle: true, systemOverlayStyle: SystemUiOverlayStyle.light,
      ),
      body: Center(
        child: _isLoading
            ? SfPdfViewer.network(document)
            // : PDFViewer(
            //     document: document,
            //     zoomSteps: 1,
            //     //uncomment below line to preload all pages
            //     lazyLoad: false,
            //     // uncomment below line to scroll vertically
            //     scrollDirection: Axis.vertical,
            //   ),
        :SfPdfViewer.network(document),
      ),
    );
  }
}
