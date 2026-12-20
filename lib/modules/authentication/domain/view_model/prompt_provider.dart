import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/model/onboarding/prompt_model_response.dart';
import 'package:swipe/modules/authentication/domain/view_model/auth_view_model.dart';

final promptsProvider =
    StateNotifierProvider<PromptsNotifier, PromptModelResponse>(
  (ref) => PromptsNotifier(ref),
);

class PromptsNotifier extends StateNotifier<PromptModelResponse> {
  PromptsNotifier(this.ref) : super(PromptModelResponse()) {
    ref.listen(authViewModelProvider, (prev, next) {
      final data = next.promptModelResponse;
      if (data != null) state = data;
    });
    _fetchPrompts();
  }

  final Ref ref;

  Future<void> _fetchPrompts() async {
    await ref.read(authViewModelProvider.notifier).fetchPrompts();
    final data = ref.watch(authViewModelProvider).promptModelResponse;
    if (data != null) state = data;
  }

  Future<void> refreshPrompts() => _fetchPrompts();

  PromptDocument? getPromptInfo({
    required String question,
    required String section,
  }) {
    final documents = state.documents;
    if (documents == null || documents.isEmpty) return null;
    try {
      return documents.firstWhere(
        (p) => p.promptQuestion == question && p.section == section,
      );
    } catch (_) {
      return null;
    }
  }
}
