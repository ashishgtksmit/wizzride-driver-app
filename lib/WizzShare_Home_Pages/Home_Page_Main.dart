import 'dart:async';
import 'dart:math';

//import 'package:background_location/background_location.dart';
import 'package:animated_flip_counter/animated_flip_counter.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/material.dart';

import 'package:lottie/lottie.dart';
// import 'package:move_to_background/move_to_background.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart';
import 'package:smooth_star_rating_null_safety/smooth_star_rating_null_safety.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:wizzridedriverapp/AllScreens/drawer.dart';
import 'package:wizzridedriverapp/AllScreens/registerationScreen.dart';
import 'package:wizzridedriverapp/Notifications/pushNotificationService.dart';
import 'package:wizzridedriverapp/WizzShare_Home_Pages/Alert_Page.dart';
import 'package:wizzridedriverapp/WizzShare_Home_Pages/Calendar_Page.dart';
import 'package:wizzridedriverapp/WizzShare_Home_Pages/My_Profile_Page.dart';
import 'package:wizzridedriverapp/WizzShare_Home_Pages/PolicyPage.dart';
import 'package:wizzridedriverapp/WizzShare_Home_Pages/Raise_Leave_Request_Page.dart';
import 'package:wizzridedriverapp/WizzShare_Home_Pages/Reviews_Sharing.dart';
import 'package:wizzridedriverapp/WizzShare_Home_Pages/SOS_Contact_Page.dart';
import 'package:wizzridedriverapp/WizzShare_Home_Pages/Track_Leave_Request_Page.dart';
import 'package:wizzridedriverapp/WizzShare_Home_Pages/View_Passenger_List.dart';
import 'package:wizzridedriverapp/WizzShare_Home_Pages/Wall_Posts.dart';
import 'package:wizzridedriverapp/WizzShare_Login_Pages/Login_Page_1.dart';
import 'package:wizzridedriverapp/WizzShare_Login_Pages/Permanently_Delete_Account.dart';
import 'package:wizzridedriverapp/main.dart';
import 'package:wizzridedriverapp/globals/globals.dart' as globals;

import '../Models/Wall_post.dart';
import '../configMaps.dart';

extension Precision on double {
  double toPrecision(int fractionDigits) {
    var mod = pow(10, fractionDigits.toDouble()).toDouble();
    return ((this * mod).round().toDouble() / mod);
  }
}


class HomePageMain extends StatefulWidget {
  String? lalaland;


  HomePageMain({Key? key, this.lalaland,})
      : super(key: key);

  @override
  _HomePageMainState createState() => _HomePageMainState();
}

class _HomePageMainState extends State<HomePageMain>  with TickerProviderStateMixin{

  final DateFormat formatter = DateFormat('E, d MMM yyyy');

  DateTime currentTime = DateTime.now();

  String qrCodeResult = "";
  var visible = null;

  var textHolder = "I'm NOT Available.";

  bool switchControl = false;
  String? carNo;
  String? carColor;
  String? carType;
  String? carNumber;
  String? carModel;
  String? carYear;


  Future<void>? _launched;
  String _RSTeamPhone = '9932728911';
  String _CSTeamPhone = '7478493874';


  bool ratingVisible = false;
  List ratingList = [];
  double avgRating = 0.00;

  bool geofireStarted = false;

  int selectedIndex = 1;
  Offset _offset = Offset.zero;

  int _noOfRides = 999;



  fetchReviews() async {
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
    // print('Final :: ${message}');

    if (message != null) {
      ratingList = message;
      int index = 0;
      ratingList.forEach((element) {
        index++;
        double avg = (double.parse(element["staffRating"]) + double.parse(element["punctuality"]) + double.parse(element["cleanRating"]) + double.parse(element["condition"]))/4;
        avgRating = ((avgRating * (index - 1)) + avg) / index ;

      });
    }

    setState(() {
      ratingVisible = true;
    });

  }

  // fetchDriverProfilePic(String phone) async {
  //
  //   var url = Uri.parse('https://www.wizzride.com/app/api/getSrcDestPickDrop.php');
  //   // Store all data with Param Name.
  //   var data = {'page': 'fetchdriverpic', 'driverNo': phone.trim()};
  //
  //   // Starting Web API Call.
  //   var response = await http.post(url, body: json.encode(data));
  //   print('CHECK USER ID PRESENT RESPONSE : ${response.body}');
  //   // Getting Server response into variable.
  //   var message = jsonDecode(response.body);
  //
  //   print("message:: $message");
  //
  //   if (message != null) driverProfilePic = message;
  //   setState(() {
  //   });
  //
  //   fetchReviews();
  //
  // }


  fetchDriverCarDetails() async {

    // Car details
    // if (data['car_details'] != null) {
    //   final values = Map<dynamic, dynamic>.from(data['car_details']);
    //   values.forEach((key, val) {
    //     if (key == "car_color") carColor = val;
    //     if (key == "car_model") carModel = val;
    //     if (key == "car_number") carNumber = val;
    //     if (key == "car_year") carYear = val;
    //     if (key == "type") carType = val;
    //   });
    // }
    //
    // driverPhone = data['phone'];
    // // Car details
    // if (data['car_details'] != null) {
    //   final values = Map<dynamic, dynamic>.from(data['car_details']);
    //   values.forEach((key, val) {
    //     if (key == "car_color") carColor = val;
    //     if (key == "car_model") carModel = val;
    //     if (key == "car_number") carNumber = val;
    //     if (key == "car_year") carYear = val;
    //     if (key == "type") carType = val;
    //   });
    // }
    //
    // driverPhone = data['phone'];





      // // Format full name
      // fullName = driverName!
      //     .split(" ")
      //     .map((e) => e.trim().isNotEmpty
      //     ? e[0].toUpperCase() + e.substring(1).toLowerCase()
      //     : "")
      //     .join(" ");
      //
      //
      //
      // // Push notification service
      // PushNotificationService pushNotificationService = PushNotificationService();
      // pushNotificationService.initialize(context);
      // pushNotificationService.getToken(globals.userProfile?["phone"]);
      //
      // fetchDriverProfilePic(globals.userProfile?["phone"]);

      setState(() {});

  }

  var locationAlwaysStatus ;
  var locationAccessStatus ;
  var cameraAccessStatus ;

  Future<void> checkCameraAccess() async {
    // await BackgroundLocation.startLocationService(
    //     distanceFilter: 20);

    // locationAlwaysStatus = await Permission.locationAlways.status;
    // locationAccessStatus = await Permission.location.status;
    cameraAccessStatus = await Permission.camera.status;

    // print("locationAlwaysStatus :: $locationAlwaysStatus");
    // print("locationAccessStatus :: $locationAccessStatus");
    print("cameraAccessStatus :: $cameraAccessStatus");

    //if (locationAlwaysStatus == PermissionStatus.granted && cameraAccessStatus == PermissionStatus.granted)
    // if (locationAlwaysStatus == PermissionStatus.granted)
    //   {
    //     //Start GeoFire & Log in
    //     startGeoFire();
    //   }
    // else
    //   {
    //     //await Permission.locationAlways.request();
    //     showDialog(
    //         context: context,
    //         barrierDismissible: false,
    //         builder: (BuildContext context) => CupertinoAlertDialog(
    //           title: Text('This App needs Location Access'),
    //           content: Text(
    //             'This app needs location access. Please allow Location Permissions.',
    //             textScaleFactor: 0.9,
    //             style: GoogleFonts.montserrat(
    //               textStyle: TextStyle(
    //                 color: Colors.grey[800],
    //                 fontWeight: FontWeight.w400,
    //               ),
    //             ),
    //           ),
    //           actions: <Widget>[
    //             CupertinoDialogAction(
    //                 child: Text(
    //                     (locationAccessStatus == PermissionStatus.denied)
    //                         ? 'Allow While using the app'
    //                         : (locationAlwaysStatus == PermissionStatus.denied)
    //                         ? 'Allow All the Time'
    //                         : ''
    //                 ),
    //                 onPressed: () async {
    //                    Navigator.pop(context);
    //                   if (locationAccessStatus == PermissionStatus.denied)
    //                   {
    //                     print ("working ::: ");
    //                     await Permission.location.request();
    //                     openAppSettings();
    //                   }
    //                   else if (locationAlwaysStatus == PermissionStatus.denied){
    //                     await Permission.locationAlways.request();
    //                   }
    //                   checkLocationAccess();
    //                 }
    //             ),
    //             CupertinoDialogAction(
    //                 child: Text('Cancel'),
    //                 onPressed: () {
    //                   Navigator.pop(context);
    //                   checkLocationAccess();
    //                 }
    //             ),
    //           ],
    //         ));
    //   }
  }


  String latitude = 'waiting...';
  String longitude = 'waiting...';
  String altitude = 'waiting...';
  String accuracy = 'waiting...';
  String bearing = 'waiting...';
  String speed = 'waiting...';
  String time = 'waiting...';



  Future<void> _startLocator() async {
    print("hhhhhhhhhhhh::::: 0");
    // await BackgroundLocation.setAndroidNotification(
    //   title: 'Welcome to Wizzride',
    //   message: 'Logged In',
    //   icon: '@mipmap/icon_image',
    // );
    // print("hhhhhhhhhhhh::::: 1");
    // await BackgroundLocation.setAndroidConfiguration(100);
    // print("hhhhhhhhhhhh::::: 2");
    // await BackgroundLocation.startLocationService(
    //     distanceFilter: 20);
    // print("hhhhhhhhhhhh::::: 3");
    // await BackgroundLocation.getLocationUpdates((location) {
    //   setState(() {
    //     print("hhhhhhhhhhhh::::: 4");
    //     latitude = location.latitude.toString();
    //     longitude = location.longitude.toString();
    //     accuracy = location.accuracy.toString();
    //     altitude = location.altitude.toString();
    //     bearing = location.bearing.toString();
    //     speed = location.speed.toString();
    //     time = DateTime.fromMillisecondsSinceEpoch(
    //         location.time!.toInt())
    //         .toString();
    //   });
    //   print('''\n
    //                     Latitude:  $latitude
    //                     Longitude: $longitude
    //                     Altitude: $altitude
    //                     Accuracy: $accuracy
    //                     Bearing:  $bearing
    //                     Speed: $speed
    //                     Time: $time
    //                   ''');
    // });
  }




  // startGeoFire() async {
  //       geofireStarted = true;
  //       print("GEOFIRE STARTED :::: ");
  //       if (homeTabPageStreamSubscription != null) {
  //         homeTabPageStreamSubscription!.cancel();
  //       }
  //
  //
  //       //Geofire.initialize("sharedAvailableDrivers");
  //       // homeTabPageStreamSubscription =
  //       //     Geolocator.getPositionStream().listen((Position position) async {
  //       //       _startLocator();
  //       //       DateTime lastUpdatedTime = DateTime.now();
  //       //       await FirebaseDatabase.instance
  //       //           .ref()
  //       //           .child("drivers")
  //       //           .child(globals.userProfile?["phone"])
  //       //           .child("locationTimestamp")
  //       //           .set(lastUpdatedTime.toString());
  //       //
  //       //       currentPosition = position;
  //       //       print("The GEO LOCATOR is working but dont know about the GEO FIRE ::: ${position.latitude} ${position.longitude}");
  //       //       // await Geofire.setLocation(
  //       //       //     globals.userProfile?["phone"], currentPosition!.latitude,
  //       //       //     currentPosition!.longitude);
  //       //     });
  //
  //       setState(() {
  //         switchControl = true;
  //         textHolder = "I'm Ready for new bookings.";
  //       });
  //       print("I'm Ready for new bookings.");
  // }



  @override
  void initState() {
    print("Lehsang HomePage Init run");
    // TODO: implement initState
    super.initState();
    _pageController = PageController();


      print("Lehsang HomePage Init run 1");
      initializeNotifications();
      fetchReviews();
      refreshTripsData();
      loadWallData();
  }

  List postList = [];
  int noOfUnreadPosts = 0;

  loadWallData() async {

    // final postsRef = FirebaseDatabase.instance.ref("WallPosts").orderByChild("createdAt");

    await Firebase.initializeApp(); // safe (even if already initialized)

    await FirebaseDatabase.instanceFor(
      app: Firebase.app(),
      databaseURL: "https://wizzdriber-default-rtdb.asia-southeast1.firebasedatabase.app",
    ).ref().child("wallPosts").onValue.listen((value) async {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      print("temp : ${prefs.getStringList("postIdList")}");

      final data = value.snapshot.value;

      postList = [];

      noOfUnreadPosts = 0;

      if (data != null) {
        Map posts = data as Map;
        print(" Length :: ${posts.length}");
        posts.forEach((key, value) {

          print("yes --- ${value["post_id"]}");
          if (prefs.getStringList("postIdList") == null) {
            setState(() {
              noOfUnreadPosts++;
            });
          }
          else if (!prefs.getStringList("postIdList")!.contains(value["post_id"])) {
            print("yes inside --- ${value["post_id"]} -- ${prefs.getStringList("postIdList")}");
            setState(() {
              noOfUnreadPosts++;
            });
          }

          WallPost post = WallPost();
          post.postId = value["post_id"];
          post.authorName = value["author_name"];
          post.authorPic = value["author_pic"];
          post.content = value["content"];
          post.createdAt = value["created_at"];


          if (value["post_pic"] == null) {
            post.postPicsList = [];
          }
          else {
            post.postPicsList = [];
            Map pics = value["post_pic"] as Map;
            pics.forEach((key, value) {
              Pic _pic = Pic();
              _pic.url = value;
              post.postPicsList?.add(_pic);
            });
          }

          if (value["postLikes"] == null) {
            post.likesList = [];
          } else {
            post.likesList = [];
            Map likes = value["postLikes"] as Map;
            likes.forEach((key, value) {
              PostLike _like = PostLike();
              _like.personContact = key;
              post.likesList?.add(_like);
            });
          }

          if (value["postComments"] == null) {
            post.commentsList = [];
          } else {
            post.commentsList = [];

            Map commentList1 = value["postComments"] as Map;

            commentList1.forEach((key, value) {
              print("triggered:: ${value}");

              PostComment postComment = PostComment();
              postComment.authorContact = value["authorId"];

              postComment.authorName = value["authorName"];
              postComment.authorPic = value["authorPic"];
              postComment.commentId = value["commentId"];
              postComment.createdAt = value["createdAt"];
              postComment.text = value["text"];

              post.commentsList?.add(postComment);
            });
          }

          postList.add(post);
        });

        postList.sort((a, b) => b.createdAt.compareTo(a.createdAt));

        print("postList : ${postList}");
        // update UI
      }

      setState(() {
       // loadingWall = false;

      });
    });
  }

  refreshTripsData() async {
    var url = Uri.parse('https://www.wizzride.com/app/api/getSrcDestPickDrop.php');
    // Store all data with Param Name.
    var data = {
      'page': 'getdriverdetailsbyphonenumber',
      'phone': globals.userProfile?["phone"],
    };

    // Starting Web API Call.
    print("data : ${data}");
    var response = await http.post(url, body: json.encode(data));

    //Getting Server response into variable.
    var message = jsonDecode(response.body);
    // print("message : ${message[0]}");

    globals.userProfile?["trips"] = message[0]["TRIPS"].toString();
    globals.userProfile?["carType"] = message[0]["CARTYPE"].toString();
    globals.userProfile?["carNo"] = message[0]["CARNUMBER"].toString();
    globals.userProfile?["joiningDate"] = message[0]["JOININGDATE"].toString();

    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setString('trips', globals.userProfile?["trips"]);
    prefs.setString('carType', globals.userProfile?["carType"]);
    prefs.setString('carNo', globals.userProfile?["carNo"]);
    prefs.setString('joiningDate', globals.userProfile?["joiningDate"]);

    _noOfRides = int.parse(globals.userProfile!["trips"].toString());
    setState(() {

    });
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

  Future<void> checkCameraPermission() async {
    var cameraStatus = await Permission.camera.status;

    if (cameraStatus.isDenied) {
      // This will trigger the iOS system popup for the first time
      print("asking permission");
      Permission.camera.request();
    }

    // if (cameraStatus.isPermanentlyDenied) {
    //   // User previously denied with "Don't ask again"
    //   // Now you can send them to Settings
    //   print("asking permission NONO");
    //   openAppSettings();
    // }

    if (cameraStatus.isGranted) {
      print("✅ Camera permission granted");
    } else {
      print("❌ Camera permission not granted");
    }
  }

  Future selectNotification(NotificationResponse? message) async {
    //Looks like this only executes when the notification is tapped in FOREGROUND as well as BACKGROUND MODE.
    print('notification payload:::3 ${message?.payload}'); //ssssss

    String? payload = message?.payload;
    if (payload != null) {
      if (payload.toLowerCase().contains("http")) {

        if (payload.toString().substring(0,2) == '["')
        {
          payload = payload.toString().substring(2);
        }
        if (payload.endsWith('"]') )
        {
          payload = payload.toString().substring(0, payload.toString().length - 2 );
        }
        payload = payload.toString().replaceAll(r'\', "");

        print('notification payload:::4 $payload');
        _launchURL(payload);
      }
      else if (payload.toLowerCase().contains("/instantbooking"))
      {
        // Store it somewhere (SharedPreferences or similar) because
        // in background you might not have context yet
        print('inside selectNotification 211::: $payload');

          selectedIndex = 2;
          heading = "My List";
          await showDialogBoxWithMessage("New Booking. Check List.");
          changePageController();
        // This is executing when the notification is opening while the app is in foreground.

      }
      else if (payload.toLowerCase().contains("/driveralert_"))
      {

        print('inside selectNotification 234::: $payload');

        List breakList = payload.toString().split("_");
        String _TID = breakList[1];
        String _Message = breakList[2];
        var res = await fetchDriverAlertStatus(_TID);
        //Navigator.push(context, MaterialPageRoute(builder: (context) => IncomingAlertPage(message: _Message, tid: _TID,)));
        if (res != "ACCEPTED") {
          Navigator.push(context, MaterialPageRoute(builder: (context) => IncomingAlertPage(message: _Message, tid: _TID,)));
        }
      }
    }
  }

  Future<String> fetchDriverAlertStatus(_TID) async {
    var url = Uri.parse('https://www.wizzride.com/app/api/getSrcDestPickDrop.php');

    var data = {
      'page': 'getdriveralertstatusbytid',
      'tid': _TID
    };

    var response = await http.post(url, body: json.encode(data));

    var message = jsonDecode(response.body);
    print('CHECK DRIVER ALERT STATUS : ${message}');
    return message.toString();
  }


  Future<void> initializeNotifications() async {

    const AndroidInitializationSettings initializationSettingsAndroid = AndroidInitializationSettings('@drawable/app_icon');
    final DarwinInitializationSettings initializationSettingsIOS = DarwinInitializationSettings();


    final InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );
    await flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: selectNotification, //sssss
      //onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
    );

    // 🔑 Handle case when app was launched by tapping a notification (cold start)
    final NotificationAppLaunchDetails? notificationAppLaunchDetails =
    await flutterLocalNotificationsPlugin.getNotificationAppLaunchDetails();

    if (notificationAppLaunchDetails?.didNotificationLaunchApp ?? false) {
      final NotificationResponse? response =
          notificationAppLaunchDetails!.notificationResponse;

      if (response != null) {
        //handleNotificationTappedInKilledState(response);
        selectNotification(response); // same function is called for Tap on Notification pop up. both for Fore & Background.
      }
    }



    var status = await Permission.notification.status;
    if (status.isDenied) {
      await Permission.notification.request();
    }



    // final NotificationAppLaunchDetails? notificationAppLaunchDetails = await flutterLocalNotificationsPlugin.getNotificationAppLaunchDetails();
    // widget.lalaland = 'App relaunch Has ${notificationAppLaunchDetails?.didNotificationLaunchApp}';
    // if (notificationAppLaunchDetails?.didNotificationLaunchApp ?? false) {
    //   selectedNotificationPayload =
    //       notificationAppLaunchDetails!.notificationResponse?.payload;
    //   //set some variable which is read in the homepage and if url is there is directed to that page.
    //   widget.lalaland = 'App relaunch Has Executed 11';
    //   setState(() {
    //
    //   });
    //
    //   //change here Lehsang
    //   String payload = notificationAppLaunchDetails.notificationResponse!.payload!;
    //
    //   if (payload.toLowerCase().contains("http")) {
    //
    //     if (payload.toString().substring(0,2) == '["')
    //     {
    //       payload = payload.toString().substring(2);
    //     }
    //     if (payload.endsWith('"]') )
    //     {
    //       payload = payload.toString().substring(0, payload.toString().length - 2 );
    //     }
    //     payload = payload.toString().replaceAll(r'\', "");
    //
    //     print('notification payload:::4 $payload');
    //     _launchURL(payload);
    //   }
    //   else if (payload.toLowerCase().contains("/instantbooking"))
    //   {
    //     // Store it somewhere (SharedPreferences or similar) because
    //     // in background you might not have context yet
    //     print('inside selectNotification 802::: $payload');
    //
    //     setState(() {
    //       selectedIndex = 2;
    //       heading = "My List";
    //     });
    //     changePageController();
    //
    //     // This is executing when the notification is opening while the app is in foreground.
    //
    //   }
    //
    //   else if (payload.toLowerCase().contains("/driveralert_"))
    //   {
    //     // Store it somewhere (SharedPreferences or similar) because
    //     // in background you might not have context yet
    //     print('inside selectNotification 3332::: $payload');
    //
    //     List breakList = payload.toString().split("_");
    //     String _TID = breakList[1];
    //     String _Message = breakList[2];
    //
    //     Navigator.push(context, MaterialPageRoute(builder: (context) => IncomingAlertPage(message: _Message, tid: _TID,)));
    //
    //     // This is executing when the notification is opening while the app is in foreground.
    //
    //   }
    // }
    // else {
    //   print("THIS iS NOT A RELAUNCH");
    //   widget.lalaland = 'App relaunch Has ${notificationAppLaunchDetails?.didNotificationLaunchApp}';
    //   setState(() {
    //
    //   });
    // }
    //
    //
    // selectNotificationStream.stream.listen((String? payload) async {
    //   _launchURL(payload!);
    // });


    checkCameraPermission();

    PushNotificationService pushNotificationService = PushNotificationService();

    pushNotificationService.initialize(context);
    pushNotificationService.getToken(globals.userProfile?["phone"]);

  }


  handleNotificationTappedInKilledState(NotificationResponse response) async {  //ssssss
    String? payload = response.payload;

    if (payload.toString().toLowerCase().contains("http")) {

      if (payload.toString().substring(0,2) == '["')
      {
        payload = payload.toString().substring(2);
      }
      if (payload.toString().endsWith('"]') )
      {
        payload = payload.toString().substring(0, payload.toString().length - 2 );
      }
      payload = payload.toString().replaceAll(r'\', "");

      print('notification payload:::4 $payload');
      _launchURL(payload);
    }
    else if (payload.toString().toLowerCase().contains("/instantbooking"))
    {
      // Store it somewhere (SharedPreferences or similar) because
      // in background you might not have context yet
      print('inside selectNotification 2123::: $payload');

      //Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => HomePageMain(preSelectedIndex: 2)));
      selectedIndex = 2;
      heading = "My List";
      await showDialogBoxWithMessage("New Booking. Check List.");
      changePageController();

      // This is executing when the notification is opening while the app is in foreground.

    }

    else if (payload.toString().toLowerCase().contains("/driveralert_"))
    {
      // Store it somewhere (SharedPreferences or similar) because
      // in background you might not have context yet
      print('inside selectNotification 234::: $payload');

      List breakList = payload.toString().split("_");
      String _TID = breakList[1];
      String _Message = breakList[2];

      Navigator.push(context, MaterialPageRoute(builder: (context) => IncomingAlertPage(message: _Message, tid: _TID,)));

      // This is executing when the notification is opening while the app is in foreground.

    }
  }

  Future<void> _launchURL(String url) async {
    final Uri toLaunch = Uri(scheme: 'https', host: url.toString().replaceAll("https://", "").replaceAll("http://", ""), path: 'headers/');
    if (!await launchUrl(toLaunch, mode: LaunchMode.inAppBrowserView)) {
      throw Exception('Could not launch $url');
    }
  }

  late PageController _pageController;

  bool loggingOff = false;

  logout(phone) async {
    setState(() {
      loggingOff = true;
    });


    // SERVER API URL
    var url = Uri.parse('https://www.wizzride.com/app/api/getSrcDestPickDrop.php');

    // Store all data with Param Name.
    var data = {'page': 'driverlogout', 'phone': phone};
    print('Json SEDING DATA - Logout  $data');
    // Starting Web API Call.
    var response = await http.post(url, body: json.encode(data));
    print('CHECK RESPONSE : ${response.body}');
    // Getting Server response into variable.
    var message = jsonDecode(response.body);
    print('CHECK RESPONSE : ${message}');
    // If the Response Message is Matched.
    if (message[0] == 'LOGOUT_SUCCESS') {
      print('Json - Logout Success $message');

      SharedPreferences prefs = await SharedPreferences.getInstance();
      prefs.remove('phone');
      prefs.remove('name');
      prefs.remove('profilePic');
      prefs.remove('carNo');
      prefs.remove('carType');

      prefs.remove('trips');
      prefs.remove('bloodGroupType');
      prefs.remove('joiningDate');
      prefs.remove('alternateNo');
      prefs.remove('address');
      prefs.remove('dlNo');

      prefs.remove('emergencyName');
      prefs.remove('emergencyRelation');
      prefs.remove('emergencyNo');

      loggingOff = false;

      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (context) => LogInPage1()));
    }
    else {

      setState(() {
        loggingOff = true;
      });
      // Showing Alert Dialog with Response JSON Message.
      showDialogBoxWithMessage('Error while Logging out');
    }
  }

  String heading = "Home";

  @override
  Widget build(BuildContext context) {
    setState(() {
      _offset = Offset(selectedIndex - 1 ,0);
    });

    return Scaffold(
      backgroundColor: Colors.white,
      body: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) async {
          // MoveToBackground.moveTaskToBack();
        },
        child: Column(
          children: [
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    blurRadius: 3,
                    color: Colors.grey[300]!,
                    offset: Offset(0, 3),
                  ),
                ]
              ),
              child: Column(
                children: [
                  SizedBox(height: 50,),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(heading,
                        textScaler: TextScaler.linear(1.5),
                        style: GoogleFonts.quicksand(
                          fontWeight: FontWeight.w600,
                          color: Colors.grey[900],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 10,),
                ],
              ),
            ),
            SizedBox(height: 5,),
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: NeverScrollableScrollPhysics(), // 🚫 disables swipe
                children: [
                  LayoutBuilder(builder: (context, constraints) {
                    return SingleChildScrollView(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minHeight: constraints.maxHeight),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 30),
                          child: IntrinsicHeight(
                            child: Column(
                              children: [
                                SizedBox(height: 30,),
                                Text("${globals.userProfile?["name"]}",
                                  textScaler: TextScaler.linear(2),
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.quicksand(
                                    color: Colors.grey[800],
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                SizedBox(height: 20,),
                                Container(
                                  width: 250,
                                  height: 250,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    image: DecorationImage(
                                      image: (globals.userProfile?["picture"]["data"]["url"].toString() != "null") ?NetworkImage(globals.userProfile?["picture"]["data"]["url"]) : AssetImage("images/profilepic_male.png"),
                                      fit: BoxFit.cover, // makes it fill
                                      alignment: Alignment.topCenter, // 👈 keeps head visible
                                    ),
                                  ),
                                ),
                                SizedBox(height: 30,),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Container(
                                        decoration: BoxDecoration(
                                            color: Colors.grey[100],
                                            borderRadius: BorderRadius.circular(12),
                                            border: Border.all(width: 1, color: Colors.grey[300]!)
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                                          child: Column(
                                            children: [
                                              AnimatedFlipCounter(
                                                value: double.parse(_noOfRides.toString()),
                                                duration: Duration(milliseconds: 500),
                                                textStyle: GoogleFonts.oswald(
                                                  fontWeight: FontWeight.w900,
                                                  fontSize: 40,
                                                  letterSpacing: 0,
                                                  color: Colors.black,
                                                  shadows: [
                                                    BoxShadow(
                                                      color: Colors.grey[100]!,
                                                      offset: Offset(1, 2),
                                                      blurRadius: 2,
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Text("Trips Done",
                                                textAlign: TextAlign.center,
                                                textScaler: TextScaler.linear(1.2),
                                                style: GoogleFonts.quicksand(
                                                  fontWeight: FontWeight.w900,
                                                ),
                                              ),
                                              SizedBox(height: 10,)
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 20,),
                                    Expanded(
                                      child: Container(
                                        decoration: BoxDecoration(
                                            color: Colors.grey[050],
                                            borderRadius: BorderRadius.circular(12),
                                            border: Border.all(width: 1, color: Colors.grey[300]!)
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                                          child: Column(
                                            children: [
                                              Row(
                                                mainAxisAlignment: MainAxisAlignment.center,
                                                children: [
                                                  AnimatedFlipCounter(
                                                    value: double.parse(avgRating.toString()),
                                                    duration: Duration(milliseconds: 500),
                                                    fractionDigits: 1,
                                                    textStyle: GoogleFonts.oswald(
                                                      fontWeight: FontWeight.w900,
                                                      fontSize: 40,
                                                      letterSpacing: -2.0,
                                                      color: Colors.black,
                                                      shadows: [
                                                        BoxShadow(
                                                          color: Colors.grey[100]!,
                                                          offset: Offset(1, 2),
                                                          blurRadius: 2,
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  Icon(FontAwesomeIcons.solidStar)
                                                ],
                                              ),
                                              Text("My Rating",
                                                textAlign: TextAlign.center,
                                                textScaler: TextScaler.linear(1.2),
                                                style: GoogleFonts.quicksand(
                                                  fontWeight: FontWeight.w900,
                                                ),
                                              ),
                                              SizedBox(height: 10,)
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 20,),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Container(
                                          decoration: BoxDecoration(
                                            color: Colors.grey[050],
                                            borderRadius: BorderRadius.circular(12),
                                            border: Border.all(width: 2, color: Colors.grey[200]!),
                                          ),
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(vertical: 8),
                                            child: Column(
                                              children: [
                                                Icon(Icons.airport_shuttle_outlined, size: 40),
                                                SizedBox(height: 5,),
                                                Text(globals.userProfile?["carNo"],
                                                  textScaleFactor: 1.3,
                                                  style: GoogleFonts.quicksand(
                                                    color: Colors.grey[800],
                                                    fontWeight: FontWeight.w900,
                                                  ),
                                                ),
                                                Text(globals.userProfile?["carType"],
                                                  textScaler: TextScaler.linear(0.9),
                                                  style: GoogleFonts.quicksand(
                                                      color: Colors.grey[800],
                                                      fontWeight: FontWeight.w900,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          )
                                      ),
                                    ),
                                    SizedBox(width: 20,),
                                    Expanded(
                                      child: Container(
                                          decoration: BoxDecoration(
                                            color: Colors.grey[050],
                                            borderRadius: BorderRadius.circular(12),
                                            border: Border.all(width: 2, color: Colors.grey[200]!),
                                          ),
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                                            child: Column(
                                              children: [
                                                Icon(Icons.person_outline, size: 40),
                                                SizedBox(height: 5,),
                                                Text(
                                                    globals.userProfile?["joiningDate"] ?? timeAgoFromPastDate(DateTime.parse(globals.userProfile?["joiningDate"])),
                                                //Text(timeAgoFromPastDate(DateTime.parse("2025-08-01")),
                                                  textScaler: TextScaler.linear(1.3),
                                                  style: GoogleFonts.quicksand(
                                                    color: Colors.grey[800],
                                                    fontWeight: FontWeight.w900,
                                                  ),
                                                ),
                                                Text("Experience",
                                                  textScaler: TextScaler.linear(0.9),
                                                  style: GoogleFonts.quicksand(
                                                    letterSpacing: 1.25,
                                                    textStyle: TextStyle(
                                                      color: Colors.grey[800],
                                                      fontWeight: FontWeight.w900,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          )
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                  selectedIndex == 2 ? ViewPassengerList() : Container(),
                  SharingReviewsPage(avgRating: avgRating, ratingList: ratingList,),
                  SosContactPage(),
                  buildWallWidget(
                  //    postList: postList
                    postListStream: FirebaseDatabase.instanceFor(
                      app: Firebase.app(),
                      databaseURL: "https://wizzdriber-default-rtdb.asia-southeast1.firebasedatabase.app",
                    ).ref().child("wallPosts").onValue,
                  ),
                  ListView(
                    padding: EdgeInsets.symmetric(
                      horizontal: 20,
                    ),
                    shrinkWrap: true,
                    children: [
                      buildMenuListItems("My Profile", "My Person Details", MyProfilePage(), null),
                      buildMenuListItems("Apply for Leave", "Raise a Request for Leave of absence", RaiseLeaveRequest(), null),
                      buildMenuListItems("View Leave Status", "Track your Leave Application Status", TrackLeaveRequest(), null),
                      buildMenuListItems("Calendar", "Plan work through your Calendar", CalendarPage(), null),
                      buildMenuListItems("Our Policies", "Read about our Company Policies", PolicyPage(), null),
                      buildMenuListItems("Delete Account", "Delete Wizzride Driver Account Permanently", PermanentlyDeleteAccountPage(), null),
                      buildMenuListItems("LogOut", "Log Out from Wizzride Driver App", LogInPage1(), () => logout(globals.userProfile?["phone"]) ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              blurRadius: 3,
              color: Colors.grey[300]!,
              offset: Offset(0, -1),
            ),
          ],
        ),
        child: Container(
          color: Colors.white,
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  color: Colors.white,
                  child: Row(
                    children: [
                      AnimatedSlide(
                        offset: _offset,
                        duration: const Duration(milliseconds: 500),
                        curve: Curves.easeOut,
                        child: Container(
                          height: 3,
                          width: (MediaQuery.of(context).size.width) /6 ,
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ),
                ),
                Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: IconButton(
                        splashColor: Colors.transparent,
                        highlightColor: Colors.transparent,
                        onPressed: (){
                          setState(() {
                            selectedIndex = 1;
                            heading = "Home";
                          });
                          changePageController();
                        },
                        icon: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(FontAwesomeIcons.house, color: Colors.grey[700], size: 18,),
                            SizedBox(height: 5,),
                            Text("Home",
                              textScaler: TextScaler.linear(0.7),
                              style: GoogleFonts.quicksand(
                                fontWeight: FontWeight.w600,
                                color: Colors.grey[700],
                              ),
                            ),
                          ],
                        )
                    ),
                  ),
                  Expanded(
                    child: IconButton(
                        splashColor: Colors.transparent,
                        highlightColor: Colors.transparent,
                        onPressed: (){
                          setState(() {
                            selectedIndex = 2;
                            heading = "My List";
                          });
                          changePageController();
                        },
                        icon: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(FontAwesomeIcons.list, color: Colors.grey[700], size: 18,),
                            SizedBox(height: 5,),
                            Text("My List",
                              textScaler: TextScaler.linear(0.7),
                              style: GoogleFonts.quicksand(
                                fontWeight: FontWeight.w600,
                                color: Colors.grey[700],
                              ),
                            ),
                          ],
                        )
                    ),
                  ),
                  Expanded(
                    child: IconButton(
                        splashColor: Colors.transparent,
                        highlightColor: Colors.transparent,
                        onPressed: (){
                          setState(() {
                            selectedIndex = 3;
                            heading = "My Rating";
                          });
                          changePageController();
                        },
                        icon: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(FontAwesomeIcons.solidStar, color: Colors.grey[700], size: 18,),
                            SizedBox(height: 5,),
                            Text("Rating",
                              textScaler: TextScaler.linear(0.7),
                              style: GoogleFonts.quicksand(
                                fontWeight: FontWeight.w600,
                                color: Colors.grey[700],
                              ),
                            ),
                          ],
                        )
                    ),
                  ),
                  Expanded(
                    child: IconButton(
                        splashColor: Colors.transparent,
                        highlightColor: Colors.transparent,
                        onPressed: (){
                          setState(() {
                            selectedIndex = 4;
                            heading = "SOS Contact";
                            //_launched = _makePhoneCall('tel:$_RSTeamPhone');
                          });
                          changePageController();
                        },
                        icon: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(FontAwesomeIcons.phone, color: Colors.grey[700], size: 18,),
                            SizedBox(height: 5,),
                            Text("SOS",
                              textScaler: TextScaler.linear(0.7),
                              style: GoogleFonts.quicksand(
                                fontWeight: FontWeight.w600,
                                color: Colors.grey[700],
                              ),
                            ),
                          ],
                        )
                    ),
                  ),
                  Expanded(
                    child: Stack(
                      alignment: Alignment.topRight,
                      children: [
                        Center(
                          child: IconButton(
                              splashColor: Colors.transparent,
                              highlightColor: Colors.transparent,
                              onPressed: (){
                                setState(() {
                                  noOfUnreadPosts = 0;
                                  selectedIndex = 5;
                                  heading = "Wall";
                                });
                                changePageController();
                              },
                              icon: Column(
                                mainAxisSize: MainAxisSize.max,
                                children: [
                                  Container(
                                    width: 25,
                                    height: 25,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(Icons.message),
                                  ),
                                  Text("Wall",
                                    textScaler: TextScaler.linear(0.7),
                                    style: GoogleFonts.quicksand(
                                      fontWeight: FontWeight.w600,
                                      color: Colors.grey[700],
                                    ),
                                  ),
                                ],
                              )
                          ),
                        ),
                        (noOfUnreadPosts > 0)
                        ? Padding(
                          padding: const EdgeInsets.only(top: 3, right: 15),
                          child: Container(
                              height: 15,
                              width: 15,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(30),
                                color: Colors.red[900],
                              ),
                              alignment: Alignment.center,
                              child: Text(noOfUnreadPosts.toString(),
                                textScaler: TextScaler.linear(0.6),
                                style: GoogleFonts.quicksand(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                ),
                              )),
                        )
                        : SizedBox.shrink(),
                      ],
                    ),
                  ),
                  Expanded(
                    child: IconButton(
                        splashColor: Colors.transparent,
                        highlightColor: Colors.transparent,
                        onPressed: (){
                          setState(() {
                            selectedIndex = 6;
                            heading = "Menu Options";
                          });
                          changePageController();
                        },
                        icon: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 25,
                              height: 25,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                image: DecorationImage(
                                  image: (globals.userProfile?["picture"]["data"]["url"] != "null") ?NetworkImage(globals.userProfile?["picture"]["data"]["url"]) : AssetImage("images/profilepic_male.png"),
                                  fit: BoxFit.cover, // makes it fill
                                  alignment: Alignment.topCenter, // 👈 keeps head visible
                                ),
                              ),
                            ),
                            Text("Menu",
                              textScaler: TextScaler.linear(0.7),
                              style: GoogleFonts.quicksand(
                                fontWeight: FontWeight.w600,
                                color: Colors.grey[700],
                              ),
                            ),
                          ],
                        )
                    ),
                  ),
                ],
              ),
              ]
            ),
          ),
        ),
      ),
    );
  }


  changePageController() {
     print("sadds : $selectedIndex");
     _pageController.animateToPage(
     selectedIndex - 1,
     duration: Duration(milliseconds: 300),
     curve: Curves.ease,
     );
     setState(() {}); // This is important.. dont delete
  }

  Widget buildMenuListItems (title, subtitle, page,Future<dynamic> Function()? action,) {
    return Column(
      children: [
        MaterialButton(
          onPressed: () async {
            if (action != null) await action();
            if (page == LogInPage1()) {
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => page));
            }
            else {
              Navigator.push(context, MaterialPageRoute(builder: (context) => page));
            }
          },
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(6),
          ),
          padding: EdgeInsets.zero,
          child: ListTile(
            title: Text(title,
              textScaler: TextScaler.linear(1),
              style: GoogleFonts.quicksand(
                fontWeight: FontWeight.w700,
                color: Colors.grey[800],
              ),
            ),
            subtitle: Text(subtitle,
              textScaler: TextScaler.linear(0.9),
              style: GoogleFonts.quicksand(
                fontWeight: FontWeight.w500,
                color: Colors.grey[800],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Divider(thickness: 1, height: 1, color: Colors.grey[100],),
        ),
      ],
    );
  }

  String timeAgoFromPastDate(DateTime pastDate) {
    final now = DateTime.now();
    if (pastDate.isAfter(now)) {
      return "${pastDate} Invalid date (in the future)";
    }

    final difference = now.difference(pastDate);
    final years = (difference.inDays / 365).floor();
    final months = (difference.inDays / 30).floor();

    if (years >= 1) {
      return years == 1 ? "1+ year" : "$years+ years";
    } else {
      return months <= 1 ? "1 month" : "$months months";
    }
  }

}




