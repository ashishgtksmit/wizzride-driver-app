// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_mapbox_navigation/flutter_mapbox_navigation.dart';
//
//
// class NavigateDriverToRider extends StatefulWidget {
//   @override
//   _NavigateDriverToRiderState createState() => _NavigateDriverToRiderState();
// }
//
// class _NavigateDriverToRiderState extends State<NavigateDriverToRider> {
//   String _platformVersion = 'Unknown';
//   String _instruction = "";
//   final _origin = WayPoint(
//       name: "Way Point 1",
//       latitude: 26.733099,
//       longitude: 88.417617);
//   final _stop1 = WayPoint(
//       name: "Way Point 2",
//       latitude: 26.684241,
//       longitude: 88.323447);
//   final _stop2 = WayPoint(
//       name: "Way Point 3",
//       latitude: 38.91040213277608,
//       longitude: -77.03848242759705);
//   final _stop3 = WayPoint(
//       name: "Way Point 4",
//       latitude: 38.909650771013034,
//       longitude: -77.03850388526917);
//   final _stop4 = WayPoint(
//       name: "Way Point 5",
//       latitude: 38.90894949285854,
//       longitude: -77.03651905059814);
//
//   late MapBoxNavigation _directions;
//   late MapBoxOptions _options;
//
//   bool _isMultipleStop = false;
//   Future<double?>? _distanceRemaining, _durationRemaining;
//   late MapBoxNavigationViewController _controller;
//   bool _routeBuilt = false;
//   bool _isNavigating = false;
//
//   @override
//   void initState() {
//     super.initState();
//     initialize();
//   }
//
//   // Platform messages are asynchronous, so we initialize in an async method.
//   Future<void> initialize() async {
//     // If the widget was removed from the tree while the asynchronous platform
//     // message was in flight, we want to discard the reply rather than calling
//     // setState to update our non-existent appearance.
//     if (!mounted) return;
//
//     _directions = MapBoxNavigation(
//         // onRouteEvent: _onEmbeddedRouteEvent
//     );
//     _options = MapBoxOptions(
//       //initialLatitude: 36.1175275,
//       //initialLongitude: -115.1839524,
//         zoom: 20.0,
//         tilt: 0.0,
//         bearing: 0.0,
//         enableRefresh: false,
//         alternatives: true,
//         voiceInstructionsEnabled: true,
//         bannerInstructionsEnabled: true,
//         allowsUTurnAtWayPoints: true,
//         mode: MapBoxNavigationMode.drivingWithTraffic,
//         units: VoiceUnits.imperial,
//         simulateRoute: false,
//         animateBuildRoute: true,
//         longPressDestinationEnabled: true,
//         language: "en");
//
//     String?  platformVersion;
//     // Platform messages may fail, so we use a try/catch PlatformException.
//     try {
//       platformVersion =  await _directions.getPlatformVersion();
//     } on PlatformException {
//       platformVersion = "Failed to get platform version.";
//     }
//
//     setState(() {
//       _platformVersion = platformVersion!;
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       home: Scaffold(
//         body: Center(
//           child: Column(children: <Widget>[
//             Expanded(
//               child: SingleChildScrollView(
//                 child: Column(
//                   children: [
//                     ElevatedButton(
//                       child: Text("Start A to B"),
//                       onPressed: () async {
//                         var wayPoints = <WayPoint>[];
//                         wayPoints.add(_origin);
//                         wayPoints.add(_stop1);
//
//                         await _directions.startNavigation(
//                             wayPoints: wayPoints,
//                             options: MapBoxOptions(
//                                 mode:
//                                 MapBoxNavigationMode.drivingWithTraffic,
//                                 simulateRoute: true,
//                                 language: "en",
//                                 units: VoiceUnits.metric));
//                       },
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ]),
//         ),
//       ),
//     );
//   }
//
//   Future<void> _onEmbeddedRouteEvent(e) async {
//     _distanceRemaining = _directions.getDistanceRemaining();
//     _durationRemaining =  _directions.getDurationRemaining();
//
//     switch (e.eventType) {
//       case MapBoxEvent.progress_change:
//         var progressEvent = e.data as RouteProgressEvent;
//         if (progressEvent.currentStepInstruction != null)
//           _instruction = progressEvent.currentStepInstruction!;
//         break;
//       case MapBoxEvent.route_building:
//       case MapBoxEvent.route_built:
//         setState(() {
//           _routeBuilt = true;
//         });
//         break;
//       case MapBoxEvent.route_build_failed:
//         setState(() {
//           _routeBuilt = false;
//         });
//         break;
//       case MapBoxEvent.navigation_running:
//         setState(() {
//           _isNavigating = true;
//         });
//         break;
//       case MapBoxEvent.on_arrival:
//         if (!_isMultipleStop) {
//           await Future.delayed(Duration(seconds: 3));
//           await _controller.finishNavigation();
//         } else {}
//         break;
//       case MapBoxEvent.navigation_finished:
//       case MapBoxEvent.navigation_cancelled:
//         setState(() {
//           _routeBuilt = false;
//           _isNavigating = false;
//         });
//         break;
//       default:
//         break;
//     }
//     setState(() {});
//   }
// }
