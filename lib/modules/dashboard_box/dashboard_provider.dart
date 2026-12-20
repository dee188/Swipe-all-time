import 'package:hooks_riverpod/hooks_riverpod.dart';

final dashboardProvider = StateNotifierProvider<DashboardNotifier, int>((ref) {
  return DashboardNotifier();
});

enum DashboardNav {
  home("Home"),
  matches("Matches"),
  chat("Chat"),
  goVent("GoVent"),
  profile("Profile");

  final String label;
  const DashboardNav(this.label);
}

class DashboardNotifier extends StateNotifier<int> {
  DashboardNotifier() : super(0);

  void navigateTo(DashboardNav nav) {
    state = nav.index;
  }
}
