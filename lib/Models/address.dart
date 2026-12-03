class Address
{
  String? placeFormattedAddress;
  String? placeName;
  String? placeId;
  double? latitude;
  double? longitude;

  Address({this.placeFormattedAddress, this.placeName, this.placeId, this.latitude, this.longitude});
}


class BiddingRequestDetails
{
  String? requestedBy;
  String? destination;
  String? dropPoint;
  String? source;
  String? pickUpPoint;
  String? travelDate;
  String? pickUpTime;
  int? adultPassengers;
  int? infantPassengers;
  String? wagonRBid;
  String? innovaBid;
  String? lockingRequest;

  BiddingRequestDetails({
    this.requestedBy, this.destination, this.dropPoint, this.source, this.pickUpPoint, this.travelDate, this.pickUpTime, this.adultPassengers, this.infantPassengers, this.wagonRBid, this.innovaBid});
}

class BidderDetails
{
  String? bidderName;
  String? bidderPic;
  String? bidderPhone;
  String? bidderRating;
  String? bidderWagonRRate;
  String? bidderInnovaRate;

  BidderDetails({this.bidderName, this.bidderPic, this.bidderPhone, this.bidderRating, this.bidderWagonRRate, this.bidderInnovaRate});
}

class BookingDetails
{
  String? Src;
  String? Dest;
  String? Pick;
  String? Drop;
  String? PickUpTime;
  String? PickUpDate;
  String? Passengers;
  String? Infants;
  String? RequestedBy;
  String? Status;

  BookingDetails({this.Src, this.Dest, this.Pick, this.Drop, this.PickUpTime, this.PickUpDate, this.Passengers, this.Infants, this.RequestedBy, this.Status});
}