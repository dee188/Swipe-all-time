import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/cores/others/logger_service.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../config/theme/app_theme.dart';

class WebViewScreen extends ConsumerStatefulWidget {
  final String url, title;
  final bool showCloseButton;

  const WebViewScreen({
    super.key,
    required this.url,
    required this.title,
    this.showCloseButton = false,
  });

  @override
  ConsumerState<WebViewScreen> createState() => _WebViewScreenState();
}

class _WebViewScreenState extends ConsumerState<WebViewScreen> {
  WebViewController? _webViewController;

  @override
  void initState() {
    super.initState();
    initWebView();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.backgroundColor,
      appBar: AppBar(
        foregroundColor: context.blackColor,
        backgroundColor: context.whiteColor,
        elevation: 0,
        title: CustomText(
          text: widget.title,
          size: 20.sp,
        ),
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: _webViewController!),
          // if (accountController.onGoingDebit.value == "card" || widget.showCloseButton)
          //   Positioned(top: 20.h, right: 20.w, child: const CustomCloseBox()),
        ],
      ),
    );
  }

  void initWebView() {
    _webViewController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0x00000000))
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (int progress) {
            // Update loading bar.
          },
          onPageStarted: (String url) {
            log.d(":::: from page Started room::: $url");
            if (url.contains("salariopay.com")) {
              log.d(":::::: we are inside the url watcher::::");
            }
          },
          onPageFinished: (String url) {},
          onHttpError: (HttpResponseError error) {},
          onWebResourceError: (WebResourceError error) {},
          onNavigationRequest: (NavigationRequest request) {
            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(
        Uri.parse(
          widget.url.startsWith("https://")
              ? widget.url
              : "https://${widget.url}",
        ),
      );
  }
}
