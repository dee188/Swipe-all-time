import 'package:appwrite/enums.dart';
import 'package:swipe/modules/authentication/data/state/user_session.dart';

class AppWriteState {
  final bool isLoading;
  final OAuthProvider? currentProvider;
  final UserSession? session;

  const AppWriteState({
    this.isLoading = false,
    this.session,
    this.currentProvider,
  });

  AppWriteState copyWith({
    bool? isLoading,
    UserSession? session,
    OAuthProvider? currentProvider,
  }) {
    return AppWriteState(
      isLoading: isLoading ?? this.isLoading,
      session: session ?? this.session,
      currentProvider: currentProvider ?? this.currentProvider,
    );
  }
}
