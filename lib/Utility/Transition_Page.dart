import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

class TransitionPage extends StatefulWidget {
  const TransitionPage({super.key});

  @override
  State<TransitionPage> createState() => _TransitionPageState();
}

class _TransitionPageState extends State<TransitionPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text("Loading...",
                  textScaler: TextScaler.linear(1.5),
                  style: GoogleFonts.quicksand(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 20,),
                Text("Do NOT press any button.",
                  textScaler: TextScaler.linear(1.1),
                  style: GoogleFonts.quicksand(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 40,),
                LoadingAnimationWidget.staggeredDotsWave(
                  color: const Color(0xFF1A1A3F),
                  size: 80,
                ),
              ],
            ),
          ),
          Positioned(
            right: 0,
            top: 50,
            child: IconButton(onPressed: () {Navigator.pop(context);}, icon: Icon(Icons.close, color: Colors.grey[900],)),
          ),
        ],
      ),
    );
  }
}
