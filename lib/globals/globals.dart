library wizzride_driver_app.globals;


bool isLoggedIn = false;

Map? userProfile;

List? recentLocations;

// Position? lastKnownLocation;

List? PassengerProfile;

List CityList =  [];

List<String>? savedAddressList = [];

var firstTime;

String? TrackMyRideFrom ;

String apiUrl = "https://www.wizzride.com/app/api/getSrcDestPickDrop.php";

