// import 'dart:convert';

// Cities citiesFromJson(String str) => Cities.fromJson(json.decode(str));

// String citiesToJson(Cities data) => json.encode(data.toJson());

// class Cities {
//   final List<CityItem>? data;

//   Cities({
//     this.data,
//   });

//   Cities copyWith({
//     List<CityItem>? data,
//   }) =>
//       Cities(
//         data: data ?? this.data,
//       );

//   factory Cities.fromJson(Map<String, dynamic> json) => Cities(
//         data: json["data"] == null
//             ? []
//             : List<CityItem>.from(json["data"]!.map((x) => CityItem.fromJson(x))),
//       );

//   Map<String, dynamic> toJson() => {
//         "data": data == null ? [] : List<dynamic>.from(data!.map((x) => x.toJson())),
//       };
// }

// class CityItem {
//   final String? city;

//   CityItem({
//     this.city,
//   });

//   CityItem copyWith({
//     String? city,
//   }) =>
//       CityItem(
//         city: city ?? this.city,
//       );

//   factory CityItem.fromJson(Map<String, dynamic> json) => CityItem(
//         city: json["city"],
//       );

//   Map<String, dynamic> toJson() => {
//         "city": city,
//       };
// }
