class UIHandlerState {
  final bool isLoading;
  final String? loadingTitle;
  final String? loadingMessage;

  const UIHandlerState({
    this.isLoading = false,
    this.loadingTitle,
    this.loadingMessage,
  });

  UIHandlerState copyWith({
    bool? isLoading,
    String? loadingTitle,
    String? loadingMessage,
  }) {
    return UIHandlerState(
      isLoading: isLoading ?? this.isLoading,
      loadingTitle: loadingTitle ?? this.loadingTitle,
      loadingMessage: loadingMessage ?? this.loadingMessage,
    );
  }

  UIHandlerState showLoader(String title, String message) {
    return copyWith(
      isLoading: true,
      loadingTitle: title,
      loadingMessage: message,
    );
  }

  UIHandlerState hideLoader() {
    return copyWith(
      isLoading: false,
      loadingTitle: null,
      loadingMessage: null,
    );
  }
}
