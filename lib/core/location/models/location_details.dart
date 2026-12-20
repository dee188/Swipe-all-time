class LocationDetails {
  final String address;
  final List<double> geoLocation;
  final String city;
  final dynamic postalCode;
  final String country;

  LocationDetails({
    required this.address,
    required this.geoLocation,
    required this.city,
    required this.postalCode,
    required this.country,
  });

  factory LocationDetails.fromJson(Map<String, dynamic> json) {
    // Convert the geo_location list items to double
    final geoLocationList = (json['geo_location'] as List)
        .map((item) => item is double ? item : (item as num).toDouble())
        .toList();

    return LocationDetails(
      address: json['address'] as String,
      geoLocation: geoLocationList,
      city: json['city'] as String,
      postalCode: json['postal_code'],
      country: json['country'] as String,
    );
  }
}
