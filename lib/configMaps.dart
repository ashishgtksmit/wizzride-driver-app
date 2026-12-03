import 'dart:async';

//import 'package:assets_audio_player/assets_audio_player.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
//import 'package:audioplayer/audioplayer.dart';
import 'package:wizzridedriverapp/Models/drivers.dart';
import 'package:wizzridedriverapp/Models/allUsers.dart';

import 'package:wizzridedriverapp/Models/rideDetails.dart';

String mapKey = "AIzaSyCp79bfG5KLcrHrbsXDWHnSNbDI9uo52fs";



Users? userCurrentInfo;
String? riderToken;
bool? unreadNotification;


// StreamSubscription<Position>? homeTabPageStreamSubscription;

// StreamSubscription<Position>? rideStreamSubscription;

//final assetsAudioPlayer = AssetsAudioPlayer();

//AudioPlayer audioPlugin = AudioPlayer();

String? adminApproved;

// Position? currentPosition;

Drivers? driversInformation;

int? ridesTillDate;

double? earningsTillDate;

String? driverType;

String title="";
double starCounter=0.0;

String rideType="";

String? profilePic ;

// RideDetails? currentOnGoingRideAccepted = RideDetails();

String serverToken = "key=AAAAlbLX2AU:APA91bF5OJWH4Xl77LjysiTFeZimCQjFFvy5mvNbaEvmsdkTdJ3BmuS8Vx4dh6kSlB6uJhgbdClLOOPmsyRao1_ZTU9dtiGrLxoghNQmqOU5gLVsBVGSrBWKwMlNJiWMzKDb_S7QV866";


RemoteMessage? messageNotification;

String? vendorTokenID;