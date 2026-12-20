// import 'package:hooks_riverpod/hooks_riverpod.dart';
// import 'package:swipe/core/api_handler/api_handler_models.dart';
// import 'package:swipe/cores/others/logger_service.dart';
// import 'package:swipe/modules/events/presentation/shared/data/models/country.dart';
// import 'package:swipe/modules/events/presentation/shared/data/services/country_services.dart';

// class CountriesNotifier extends StateNotifier<CountryState> {
//   final Ref ref;
//   CountriesNotifier(this.ref) : super(CountryState());

//   Future<void> fetchCities(String country) async {
//     try {
//       ResponseModel<List<CityItem>?> res =
//           await ref.read(countryServiceProvider).getAllCities(country);

//       if (res.valid) {
//         _storeData(country, res.data!);
//       }
//     } catch (e) {
//       log.d(":::Error from cities fetching  :: $e ");
//     }
//   }

//   void _storeData(String countryName, List<CityItem> categories) {
//     List<String> cities = [];
//     for (var city in categories) {
//       cities.add(city.city!);
//     }
//     state = state.copyWith(currentCities: cities, activeCountry: countryName);
//   }
// }

// final countriesProvider =
//     StateNotifierProvider<CountriesNotifier, CountryState>(
//   (ref) {
//     return CountriesNotifier(ref);
//   },
// );

// class CountryState {
//   final String? activeCountry;
//   final List<String>? currentCities;
//   CountryState({this.activeCountry, this.currentCities});
//   CountryState copyWith({String? activeCountry, List<String>? currentCities}) {
//     return CountryState(
//         activeCountry: activeCountry ?? this.activeCountry,
//         currentCities: currentCities ?? this.currentCities);
//   }
// }
