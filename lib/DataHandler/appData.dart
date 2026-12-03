// import 'package:wizzridedriverapp/Models/history.dart';
// import 'package:flutter/cupertino.dart';
// import 'package:wizzridedriverapp/Models/address.dart';
//
// class AppData extends ChangeNotifier
// {
//   String earnings = "0";
//   int countTrips = 0;
//   List<String> tripHistoryKeys = [];
//   List<History> tripHistoryDataList = [];
//   List<History> todaysHistory = [];
//
//   Address pickUpLocation, dropOffLocation;
//
//   void updatePickUpLocationAddress(Address pickUpAddress) {
//
//     pickUpLocation = pickUpAddress;
//     notifyListeners();
//   }
//
//   void updateDropOffLocationAddress(Address dropOffAddress) {
//
//     dropOffLocation = dropOffAddress;
//     notifyListeners();
//   }
//
//
//   void updateEarnings(String updatedEarnings)
//   {
//     earnings = updatedEarnings;
//     notifyListeners();
//   }
//
//   void updateTripsCounter(int tripCounter)
//   {
//     countTrips = tripCounter;
//     notifyListeners();
//   }
//
//   void updateTripKeys(List<String> newKeys)
//   {
//     tripHistoryKeys = newKeys;
//     notifyListeners();
//   }
//
//   void updateTripHistoryData(History eachHistory)
//   {
//
//     tripHistoryDataList.add(eachHistory);
//     notifyListeners();
//   }
// }