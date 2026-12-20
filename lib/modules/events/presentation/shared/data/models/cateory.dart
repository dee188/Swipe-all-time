// import 'dart:convert';

// Categories categoriesFromJson(String str) => Categories.fromJson(json.decode(str));

// String categoriesToJson(Categories data) => json.encode(data.toJson());

// class Categories {
//   final List<CategoryItem>? data;

//   Categories({
//     this.data,
//   });

//   Categories copyWith({
//     List<CategoryItem>? data,
//   }) =>
//       Categories(
//         data: data ?? this.data,
//       );

//   factory Categories.fromJson(Map<String, dynamic> json) => Categories(
//         data: json["data"] == null
//             ? []
//             : List<CategoryItem>.from(json["data"]!.map((x) => CategoryItem.fromJson(x))),
//       );

//   Map<String, dynamic> toJson() => {
//         "data": data == null ? [] : List<dynamic>.from(data!.map((x) => x.toJson())),
//       };
// }

// class CategoryItem {
//   final String? name;

//   CategoryItem({
//     this.name,
//   });

//   CategoryItem copyWith({
//     String? name,
//   }) =>
//       CategoryItem(
//         name: name ?? this.name,
//       );

//   factory CategoryItem.fromJson(Map<String, dynamic> json) => CategoryItem(
//         name: json["name"],
//       );

//   Map<String, dynamic> toJson() => {
//         "name": name,
//       };
// }
