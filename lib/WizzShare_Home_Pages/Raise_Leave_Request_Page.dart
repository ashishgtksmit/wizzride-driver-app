import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:lottie/lottie.dart';
import 'package:mime/mime.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:wizzridedriverapp/Models/DatePickerPresentAndFutureDates.dart';
import 'package:wizzridedriverapp/WizzShare_Home_Pages/Home_Page_Main.dart';
import 'dart:convert';
import 'package:wizzridedriverapp/globals/globals.dart' as globals;
import 'package:record/record.dart';
import 'package:audioplayers/audioplayers.dart';


class RaiseLeaveRequest extends StatefulWidget {
  const RaiseLeaveRequest({super.key});

  @override
  State<RaiseLeaveRequest> createState() => _RaiseLeaveRequestState();
}

class _RaiseLeaveRequestState extends State<RaiseLeaveRequest> {

  DateTime? selectedStartDate;
  DateTime? selectedEndDate;
  TextEditingController _CommentsTextController = TextEditingController();
  FocusNode _CommentsNode = FocusNode();

  final DateFormat formatter = DateFormat('E, d MMM, yyyy');

  final _record = AudioRecorder();
  String? _filePath;


  late AudioPlayer player = AudioPlayer();


  Future<String> _getFilePath() async {
    final dir = await getApplicationDocumentsDirectory();
    return '${dir.path}/voice_${DateTime.now().millisecondsSinceEpoch}.m4a';
  }

  bool _isRecording = false;

  Future<void> _startRecording(path) async {
    setState(() {
      _isRecording = true;
    });

      print("--------->  Recording Started $path");
      await _record.start(
        const RecordConfig(
          encoder: AudioEncoder.aacLc, // use AAC / WAV
          sampleRate: 16000, // or try 8000 if still empty
          bitRate: 64000, // standard bitrate for voice
        ),
        path: path,
      );

      setState(() => _filePath = path);

  }

  Future<void> _stopRecording() async {
    print("ended");
    await _record.stop();


    // file now saved at _filePath
    _play("end");
    setState(() {
      _isRecording = false;;
    });
  }

  // Future<void> _confirmAndUpload() async {
  //   if (_filePath != null) {
  //     final file = File(_filePath!);
  //
  //     // TODO: Upload to your server (e.g., using Dio / http multipart)
  //     // Example:
  //     final response = await Dio().post("https://yourserver.com/upload", data: FormData.fromMap({
  //       "file": await MultipartFile.fromFile(file.path, filename: "voice.m4a"),
  //     }));
  //
  //     // On success:
  //     if (file.existsSync()) {
  //       await file.delete(); // delete local copy
  //     }
  //
  //     setState(() => _filePath = null);
  //   }
  // }


  final AudioPlayer _audioPlayer = AudioPlayer();
  bool showRecordButton = false;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    checkMicroPhonePermissions();
    // Create the audio player.


    // Start the player as soon as the app is displayed.

  }

  checkMicroPhonePermissions() async {
    showRecordButton = false;
    var stat = await Permission.microphone.status;
    if (stat.isDenied) {
      var resp = await Permission.microphone.request();
      checkPermission(resp);
    }
    else if (stat.isPermanentlyDenied) {
      await showDialogBoxWithMessage("Allow Permission for Microphone");
      await openAppSettings();
      var resp = await Permission.microphone.status;
      checkPermission(resp);
    }
    else if (stat.isGranted) {
      checkPermission(stat);
    }
  }

  checkPermission(permission) async {

    switch (permission) {

      case PermissionStatus.granted : {
        var stat = await _record.hasPermission();
        if (stat) {
          setState(() {
            showRecordButton = true;
          });
        }
        else {
          showDialogBoxWithMessage("_record.hasPermission() is false");
        }
      }

      case PermissionStatus.denied : {
        setState(() {
          showRecordButton = false;
        });
      }

      case PermissionStatus.permanentlyDenied : {
        setState(() {
          showRecordButton = false;
        });
      }

    }


  }

  @override
  void dispose() {
    // TODO: implement dispose
    player.dispose();
    _record.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScopeNode currentFocus = FocusScope.of(context);

        if (!currentFocus.hasPrimaryFocus) {
          currentFocus.unfocus();
        }
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: GestureDetector(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  Row(
                    children: [
                      IconButton(onPressed: () { Navigator.pop(context); }, icon: Icon(Icons.arrow_back_ios, size: 20,)),
                      Expanded(child: Text("Raise Leave Request", textAlign: TextAlign.center, textScaler: TextScaler.linear(1.2), style: GoogleFonts.quicksand(fontWeight: FontWeight.w700),)),
                      SizedBox(width: 20,),
                    ],
                  ),
                  SizedBox(height: 30,),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 30),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(left: 10, bottom: 5),
                          child: Text("Leave Start Date", textScaler: TextScaler.linear(0.9), style: GoogleFonts.quicksand(fontWeight: FontWeight.w600),),
                        ),
                        MaterialButton(
                          onPressed: () async {
                            await showModalBottomSheet(
                                context: context,
                                builder: (context) => FutureDatePicker(
                                  type: "Leave Start",
                                  preSelectedDate: selectedStartDate,
                                  initialDate: DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day),
                                  onDateSelected: (date) {
                                    selectedStartDate = date;
                                    if (selectedEndDate != null && selectedStartDate != null)
                                      {
                                        if (selectedEndDate!.isBefore(selectedStartDate!)) {
                                          selectedEndDate = selectedStartDate;
                                        }
                                      }
              
                                  },
                                ));
              
              
                            setState(() {
              
                            });
                          },
                          elevation: 0,
                          padding: EdgeInsets.zero,
                          child: Container(
                            width: MediaQuery.of(context).size.width,
                            decoration: BoxDecoration(color: Colors.grey[050], borderRadius: BorderRadius.circular(12), border: Border.all(width: 0.5, color: Colors.grey[200]!)),
                            child: Padding(
                              padding: EdgeInsets.symmetric(vertical: 13, horizontal: 10),
                              child: Row(
                                children: [
                                  Icon(Icons.calendar_month_outlined, size: 18, color: (selectedStartDate == null)
                                      ? Colors.grey[400] : Colors.grey[800],),
                                  SizedBox(width: 10,),
                                  Text(
                                    (selectedStartDate == null)
                                        ? "Select Leave Start Date"
                                        : formatter.format(selectedStartDate!),
                                    style: GoogleFonts.quicksand(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: (selectedStartDate == null)
                                          ? Colors.grey[400] : Colors.grey[800],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: 30,),
                        Padding(
                          padding: const EdgeInsets.only(left: 10, bottom: 5),
                          child: Text("Leave End Date", textScaler: TextScaler.linear(0.9), style: GoogleFonts.quicksand(fontWeight: FontWeight.w600),),
                        ),
                        MaterialButton(
                          onPressed: () async {
                            await showModalBottomSheet(
                                context: context,
                                builder: (context) => FutureDatePicker(
                                  type: "Leave End",
                                  preSelectedDate: selectedEndDate ?? selectedStartDate,
                                  initialDate: selectedStartDate ?? DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day),
                                  onDateSelected: (date) {
                                    selectedEndDate = date;
                                    if (selectedEndDate != null && selectedStartDate != null)
                                    {
                                      if (selectedEndDate!.isBefore(selectedStartDate!)) {
                                        selectedStartDate = selectedEndDate;
                                      }
                                    }
                                  },
                                ));
              
                            setState(() {
              
                            });
                          },
                          elevation: 0,
                          padding: EdgeInsets.zero,
                          child: Container(
                            width: MediaQuery.of(context).size.width,
                            decoration: BoxDecoration(color: Colors.grey[050], borderRadius: BorderRadius.circular(12), border: Border.all(width: 0.5, color: Colors.grey[200]!)),
                            child: Padding(
                              padding: EdgeInsets.symmetric(vertical: 13, horizontal: 10),
                              child: Row(
                                children: [
                                  Icon(Icons.calendar_month_outlined, size: 18, color: (selectedEndDate == null)
                                      ? Colors.grey[400] : Colors.grey[800],),
                                  SizedBox(width: 10,),
                                  Text(
                                    (selectedEndDate == null)
                                        ? "Select Leave End Date"
                                        : formatter.format(selectedEndDate!),
                                    style: GoogleFonts.quicksand(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: (selectedEndDate == null)
                                          ? Colors.grey[400] : Colors.grey[800],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 30,),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 30),
                    child: TextFormField(
                      controller: _CommentsTextController,
                      textInputAction: TextInputAction.done,
                      focusNode: _CommentsNode,
                      style: GoogleFonts.quicksand(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                      keyboardType: TextInputType.multiline,
                      textCapitalization: TextCapitalization.sentences,
                      autocorrect: false,
                      maxLength: null,
                      maxLines: 5,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.0),
                          borderSide: BorderSide(width: 1, color: Colors.grey[200]!),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.0),
                          borderSide: BorderSide(width: 1, color: Colors.grey[200]!),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.0),
                          borderSide: BorderSide(width: 1, color: Colors.grey[200]!),
                        ),
                        filled: true,
                        fillColor: Colors.grey[050],
                        hintText: 'Enter your comments here.', // Optional hint text
                        contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
                        //labelText: 'Feedback Comments',
                        hintStyle:
                        GoogleFonts.quicksand(
                          textStyle:  TextStyle(fontSize: 15, fontWeight: FontWeight.w400),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 30,),
                  Divider(thickness: 0.5, height: 0.5, color: Colors.grey[300], indent: 40, endIndent: 40,),
                  SizedBox(height: 10,),
                  Text(
                    "Also Send a Voice Note",
                    textScaler: TextScaler.linear(0.9),
                    style: GoogleFonts.quicksand(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[500],
                    ),
                  ),
                  SizedBox(height: 20,),
                  (showRecordButton)
                  ? Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 30),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        GestureDetector(
                          onLongPress: () async {
                            _play("start");
                          },
                          onLongPressUp: () async {
                            _stopRecording();
                          },
                          child: MaterialButton(
                              onPressed: () {},
                              splashColor: Colors.white,
                              focusColor: Colors.white,
                              elevation: 10,
                              color: (_isRecording) ? Colors.blue[500] : Colors.blue[900],
                              height: 70,
                              minWidth: 70,
                              padding: EdgeInsets.zero,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(50),
                              ),
                              child: (_isRecording) ? LoadingAnimationWidget.fourRotatingDots(color: Colors.white, size: 40): Icon(
                                Icons.mic,
                                size: 40, color: Colors.white,
                              )
                          ),
                        ),
                        if (_filePath != null && !_isRecording) ...[
                          SizedBox(height: 20),
                          Container(
                            width: MediaQuery.of(context).size.width,
                            decoration: BoxDecoration(
                              color: Colors.grey[050],
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                width: 2, color: Colors.grey[300]!,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(left: 20),
                                  child: Text("Audio Message Ready",
                                    textScaler: TextScaler.linear(1),
                                    style: GoogleFonts.quicksand(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                IconButton(onPressed: () async {
                                  if (_filePath != null) {
                                    _audioPlayer.play(DeviceFileSource(_filePath!));
                                  }
                                }, icon: Icon(Icons.play_arrow, size: 15, )),
                                IconButton(onPressed: () {
                                  setState(() {
                                    _filePath = null;
                                  });
                                }, icon: Icon(Icons.close, size: 15, ))
                              ],
                            ),
                          ),
                          //Text("Recorded file ready: $_filePath"),
                          // MaterialButton(
                          //   onPressed: _confirmAndUpload,
                          //   color: Colors.green[900],
                          //   child: Text("Send Voice Message",
                          //     textScaler: TextScaler.linear(1.1),
                          //     style: GoogleFonts.quicksand(
                          //       color: Colors.white,
                          //     ),
                          //   ),
                          // ),
                        ]
                        else if (_isRecording) ...[
                          SizedBox(height: 20,),
                          Text("Recording... ",
                            textScaler: TextScaler.linear(1.4),
                            style: GoogleFonts.quicksand(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          LoadingAnimationWidget.staggeredDotsWave(color: Colors.grey[900]!, size: 50),
                          SizedBox(height: 20,),
                        ]
                        else ...[
                          ],
                      ],
                    ),
                  )
                  : Container(),
              

                  SizedBox(height: 30,),
                  // Padding(
                  //   padding: const EdgeInsets.symmetric(horizontal: 30),
                  //   child: MaterialButton(
                  //     onPressed: (selectedStartDate == null || selectedEndDate == null) ? null : () {
                  //       submitDriverLeaveRequest();
                  //     },
                  //     padding: EdgeInsets.symmetric(vertical: 10),
                  //     minWidth: MediaQuery.of(context).size.width,
                  //     shape: RoundedRectangleBorder(
                  //       borderRadius: BorderRadius.circular(12),
                  //     ),
                  //     disabledElevation: 0,
                  //     disabledColor: Colors.grey[400],
                  //     color: Colors.grey[900],
                  //     child: Text("Submit Request",
                  //       textScaler: TextScaler.linear(1.2),
                  //       style: GoogleFonts.quicksand(
                  //         color: Colors.white,
                  //         fontWeight: FontWeight.w600,
                  //       ),
                  //     ),
                  //   ),
                  // ),
                  // SizedBox(height: 10,),
                ],
              ),
            ),
          ),
        ),
        bottomNavigationBar: Padding(
          padding: const EdgeInsets.only(left: 30, right: 30, bottom: 40, top: 10),
          child: MaterialButton(
            onPressed: (selectedStartDate == null || selectedEndDate == null || (_CommentsTextController.text == "" && _filePath == null))
                ? null
                : () {
              submitDriverLeaveRequest();
            },
            padding: const EdgeInsets.symmetric(vertical: 12),
            minWidth: MediaQuery.of(context).size.width,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            disabledElevation: 0,
            disabledColor: Colors.grey[400],
            color: Colors.grey[900],
            child: (submittingRequest) ? LoadingAnimationWidget.horizontalRotatingDots(color: Colors.white, size: 25)
                : Text(
              "Submit Request",
              textScaler: TextScaler.linear(1.2),
              style: GoogleFonts.quicksand(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }


  _play(type) async {
    print("playing2 : $type");
    String path = "";
    if (type == "start") {
      path = await _getFilePath();
    }


    await player.play(
      AssetSource((type == "start") ? 'recording_start.wav' : 'recording_end.wav'),
      volume: 1.0,
    );

    // Wait until this playback finishes
    await player.onPlayerComplete.first;

    print("Playback completed!");

    if (type == "start") {
      _startRecording(path);
    }
  }

  bool submittingRequest = false;

  submitDriverLeaveRequest() async {
    setState(() {
      submittingRequest = true;
    });
    var url = Uri.parse('https://www.wizzride.com/app/api/getSrcDestPickDrop.php');

    String? base64File;

    if (_filePath != null) {
      final file = File(_filePath!);
      //final bytes = await file.readAsBytes();
      base64File = await getBase64FormattedFile(file);


    var data = {
      'page': 'applydriverleave',
      'reason' : _CommentsTextController.text,
      'phone' : globals.userProfile?["phone"],
      'startDate' : selectedStartDate.toString().split(" ")[0],
      'endDate' : selectedEndDate.toString().split(" ")[0],
      'soundFile' : base64File,
    };
    // Store all data with Param Name.

    print('HAHA data : ${data}');
    // Starting Web API Call.
    var response = await http.post(url, headers: {"Content-Type": "application/json"}, body: json.encode(data));

    // Getting Server response into variables.
    var message = jsonDecode(response.body);
    print('HAHA result : ${message}');

    if (message["status"] == "ERROR") {
      showDialogBoxWithMessage(message["message"]);
    }
    else if (message["status"] == "SUCCESS") {
      await showDialogBoxWithMessage(message["message"]);
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => HomePageMain()));
    }

    }
    else {
      var data = {
        'page': 'applydriverleave',
        'reason' : _CommentsTextController.text,
        'phone' : globals.userProfile?["phone"],
        'startDate' : selectedStartDate.toString().split(" ")[0],
        'endDate' : selectedEndDate.toString().split(" ")[0],
        'soundFile' : null,
      };
      // Store all data with Param Name.

      print('HAHA data : ${data}');
      // Starting Web API Call.
      var response = await http.post(url, headers: {"Content-Type": "application/json"}, body: json.encode(data));

      // Getting Server response into variables.
      var message = jsonDecode(response.body);
      print('HAHA result : ${message}');

      if (message["status"] == "ERROR") {
        showDialogBoxWithMessage(message["message"]);
      }
      else if (message["status"] == "SUCCESS") {
        await showDialogBoxWithMessage(message["message"]);
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => HomePageMain()));
      }
    }

    setState(() {
      submittingRequest = false;
    });
  }


  Future<String> getBase64FormattedFile(File file) async {
    String? mimeType = lookupMimeType(file.path);
    if (mimeType == null) {
      mimeType = 'application/octet-stream'; // Fallback for unknown types
    }
    // Check if the file is an image (e.g., image/jpeg, image/png)

      // Handle non-image files (e.g., documents) without compression
      final bytes = await file.readAsBytes(); // Read raw bytes for non-images
      final base64Str = base64Encode(bytes);
      print("23 - $base64Str (no compression for non-image)");
      return 'data:$mimeType;base64,$base64Str';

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
}
